// This file is the simulation source entry point. Compile it with the
// testbench; the design modules below are included using their on-disk names.
`include "Alu_controller.v"
`include "MEM_ASYNC.v"
`include "Controller.v"
`include "MEM_SYNC.v"
`include "IF_ID_reg.v"
`include "ID_EX_reg.v"
`include "Ex_mem_reg.v"
`include "mem_wb_reg.v"
`include "pc_reg.v"
`include "PC_adder.v"
`include "shiftleft2.v"
`include "regfile.v"
`include "mux2.v"
`include "signext16.v"
`include "ALU.v"
`include "multiplier.v"
`include "Seven_Seg_Decoder.v"
`include "Hazard_unit.v"

module MIPS (
    input            clk,
    input            rst,
    output     [7:0] pc_debug,
    output     [6:0] segment0,
    output     [6:0] segment1,
    output     [6:0] segment2,
    output     [6:0] segment3,
    output     [6:0] segment4,
    output     [6:0] segment5
);

    // Fetch stage
    wire [7:0] pcF;
    wire [7:0] pcplus4F;
    wire [7:0] pcnextF;
    wire [31:0] instrF;

    // IF/ID pipeline register and decode stage
    wire [31:0] instrD;
    wire [31:0] pcplus4D;
    wire [31:0] signimmD;
    wire [31:0] signimmshD;
    wire [31:0] srcaD;
    wire [31:0] writedataD;
    wire [31:0] srcaDfwd;
    wire [31:0] writedataDfwd;
    wire [31:0] branchTargetD;
    wire [31:0] jumpTargetD;
    wire [31:0] srcbD;
    wire [1:0] aluopD;
    wire [2:0] alucontrolD;
    wire regwriteD, memtoregD, memwriteD, branchD;
    wire alusrcD, regdstD, jumpD;
    wire equalD;
    wire branchTakenD;
    wire redirectD;
    wire [4:0] writeregD;

    // ID/EX pipeline register and execute stage
    wire regwriteE, memtoregE, memwriteE;
    wire [2:0] alucontrolE;
    wire alusrcE, regdstE;
    wire [31:0] srcaE, writedataE, signimmE, instrE;
    wire [4:0] rtE, rdE, rsE;
    wire [31:0] srcbE, aluoutE;
    wire [31:0] srcaEfwd, writedataEfwd;
    wire [4:0] writeregE;
    wire [1:0] forwardAE, forwardBE;
    wire stallF, stallD, flushE;
    wire forwardAD, forwardBD;

    // EX/MEM pipeline register and memory stage
    wire regwriteM, memtoregM, memwriteM;
    wire [31:0] aluoutM, writedataM, instrM;
    wire [4:0] writeregM;
    wire [31:0] readdataM;

    // MEM/WB pipeline register and writeback stage
    wire regwriteW, memtoregW;
    wire [31:0] aluoutW, readdataW, instrW;
    wire [4:0] writeregW;
    wire [31:0] resultW;

    assign pc_debug = pcF;
    assign pcplus4F = pcF + 8'd4;

    pc_reg pc_register (
        .clk(clk), .rst(rst), .stallf(stallF), .d(pcnextF), .q(pcF)
    );

    MEM_ASYNC instruction_memory (
        .clk(clk), .addr({2'b00, pcF[7:2]}), .instructions(instrF)
    );

    IF_ID_reg if_id_register (
        .pcsrd(rst | redirectD), .clk(clk), .stalld(stallD),
        .instr(instrF), .pcplus4({24'b0, pcplus4F}),
        .instrD(instrD), .pcplus4d(pcplus4D)
    );

    controller main_controller (
        .opcode(instrD[31:26]), .memtoreg(memtoregD),
        .memwrite(memwriteD), .branch(branchD), .alusrc(alusrcD),
        .regdst(regdstD), .regwrite(regwriteD), .jump(jumpD),
        .aluop(aluopD)
    );

    regfile registers (
        .clk(clk), .reg_write(regwriteW & ~rst),
        .read_reg1(instrD[25:21]), .read_reg2(instrD[20:16]),
        .write_reg(writeregW), .write_data(resultW),
        .read_data1(srcaD), .read_data2(writedataD),
        .segment0(segment0), .segment1(segment1), .segment2(segment2),
        .segment3(segment3), .segment4(segment4), .segment5(segment5)
    );

    signext16 sign_extend (
        .in(instrD[15:0]), .out(signimmD)
    );

    shiftleft2 branch_shift (
        .in(signimmD), .out(signimmshD)
    );

    assign branchTargetD = pcplus4D + signimmshD;
    assign jumpTargetD = {pcplus4D[31:28], instrD[25:0], 2'b00};
    assign srcaDfwd = forwardAD ? aluoutM : srcaD;
    assign writedataDfwd = forwardBD ? aluoutM : writedataD;
    assign equalD = (srcaDfwd == writedataDfwd);
    assign branchTakenD = branchD & equalD & ~stallD;
    assign redirectD = (branchTakenD | jumpD) & ~stallD;
    assign pcnextF = jumpD ? jumpTargetD[7:0] :
                     branchTakenD ? branchTargetD[7:0] : pcplus4F;

    hazard_unit hazards (
        .rst(rst), .branchD(branchD), .memtoregE(memtoregE),
        .memtoregM(memtoregM), .opcodeD(instrD[31:26]),
        .rsD(instrD[25:21]), .rtD(instrD[20:16]),
        .regwriteE(regwriteE), .regwriteM(regwriteM),
        .regwriteW(regwriteW), .rsE(rsE), .rtE(rtE),
        .writeregE(writeregE), .writeregM(writeregM),
        .writeregW(writeregW), .forwardAE(forwardAE),
        .forwardBE(forwardBE), .stallF(stallF), .stallD(stallD),
        .flushE(flushE), .forwardAD(forwardAD), .forwardBD(forwardBD)
    );

    M_ID_EX_REG id_ex_register (
        .flushE(rst | flushE), .clk(clk), .rsD(instrD[25:21]), .instrD(instrD),
        .regwrite(regwriteD), .memtoreg(memtoregD), .memwrite(memwriteD),
        .alucontrol(alucontrolD), .alusrc(alusrcD), .regdst(regdstD),
        .srca(srcaD), .writedata(writedataD), .rtD(instrD[20:16]),
        .rdD(instrD[15:11]), .signimmD(signimmD),
        .regwriteE(regwriteE), .memtoregE(memtoregE), .memwriteE(memwriteE),
        .alucontrolE(alucontrolE), .alusrcE(alusrcE), .regdstE(regdstE),
        .srcaMUX(srcaE), .writedataMUX(writedataE), .rtE(rtE), .rdE(rdE),
        .signimmE(signimmE), .instrE(instrE), .rsE(rsE)
    );

    alu_controller alu_decode (
        .funct(instrD[5:0]), .aluop(aluopD), .alucontrol(alucontrolD)
    );

    assign srcaEfwd = (forwardAE == 2'b10) ? aluoutM :
                      (forwardAE == 2'b01) ? resultW : srcaE;
    assign writedataEfwd = (forwardBE == 2'b10) ? aluoutM :
                           (forwardBE == 2'b01) ? resultW : writedataE;

    mux2 #(.WIDTH(32)) alu_operand_mux (
        .d0(writedataEfwd), .d1(signimmE), .sel(alusrcE), .y(srcbE)
    );

    ALU execute_alu (
        .a(srcaEfwd), .b(srcbE), .alucontrol(alucontrolE), .result(aluoutE)
    );

    mux2 #(.WIDTH(5)) destination_mux (
        .d0(rtE), .d1(rdE), .sel(regdstE), .y(writeregE)
    );

    Ex_mem_reg ex_mem_register (
        .clk(clk), .instrE(instrE), .regwriteE(regwriteE),
        .memtoregE(memtoregE), .memwriteE(memwriteE), .aluout(aluoutE),
        .writedataE(writedataEfwd), .writeregE(writeregE),
        .regwriteM(regwriteM), .memtoregM(memtoregM),
        .memwriteM(memwriteM), .aluoutM(aluoutM),
        .writedataM(writedataM), .writeregM(writeregM), .instrM(instrM)
    );

    MEM_SYNC data_memory (
        .clk(clk), .mem_write(memwriteM & ~rst), .addr(aluoutM),
        .writedata(writedataM), .readdata(readdataM)
    );

    mem_wb_reg mem_wb_register (
        .clk(clk), .instrM(instrM), .regwriteM(regwriteM),
        .memtoregM(memtoregM), .aluoutM(aluoutM), .readdata(readdataM),
        .writeregM(writeregM), .regwriteW(regwriteW), .memtoregW(memtoregW),
        .aluoutW(aluoutW), .readdataW(readdataW), .writeregW(writeregW),
        .instrW(instrW)
    );

    mux2 #(.WIDTH(32)) writeback_mux (
        .d0(aluoutW), .d1(readdataW), .sel(memtoregW), .y(resultW)
    );

endmodule

// Preserve the module name and reset port used by the existing top testbench.
module M_MIPS_CPU (
    input clk,
    input res
);
    wire [7:0] pc_unused;
    wire [6:0] seg0_unused, seg1_unused, seg2_unused;
    wire [6:0] seg3_unused, seg4_unused, seg5_unused;

    MIPS processor (
        .clk(clk), .rst(res), .pc_debug(pc_unused),
        .segment0(seg0_unused), .segment1(seg1_unused),
        .segment2(seg2_unused), .segment3(seg3_unused),
        .segment4(seg4_unused), .segment5(seg5_unused)
    );
endmodule
