module hazard_unit (
    input            rst,
    input            branchD,
    input            memtoregE,
    input            memtoregM,
    input      [5:0] opcodeD,
    input      [4:0] rsD,
    input      [4:0] rtD,
    input            regwriteE,
    input            regwriteM,
    input            regwriteW,
    input      [4:0] rsE,
    input      [4:0] rtE,
    input      [4:0] writeregE,
    input      [4:0] writeregM,
    input      [4:0] writeregW,
    output reg [1:0] forwardAE,
    output reg [1:0] forwardBE,
    output reg       stallF,
    output reg       stallD,
    output reg       flushE,
    output reg       forwardAD,
    output reg       forwardBD
);

    reg usesRsD;
    reg usesRtD;
    reg lwstall;
    reg branchstall;

    always @(*) begin
        forwardAE = 2'b00;
        forwardBE = 2'b00;
        forwardAD = 1'b0;
        forwardBD = 1'b0;
        lwstall = 1'b0;
        branchstall = 1'b0;
        stallF = 1'b0;
        stallD = 1'b0;
        flushE = 1'b0;

        usesRsD = 1'b0;
        usesRtD = 1'b0;

        case (opcodeD)
            6'b000000, // R-type
            6'b011100, // SPECIAL2 multiply
            6'b100011, // lw base register
            6'b101011, // sw base register
            6'b000100, // beq
            6'b001000: usesRsD = 1'b1; // addi source register
            default:   usesRsD = 1'b0;
        endcase

        case (opcodeD)
            6'b000000, // R-type
            6'b011100, // SPECIAL2 multiply
            6'b101011, // sw store-data register
            6'b000100: usesRtD = 1'b1; // beq comparison register
            default:   usesRtD = 1'b0;
        endcase

        if (!rst) begin
            // EX-stage forwarding: prioritize the newest available result.
            if ((rsE != 5'd0) && (rsE == writeregM) && regwriteM && !memtoregM)
                forwardAE = 2'b10;
            else if ((rsE != 5'd0) && (rsE == writeregW) && regwriteW)
                forwardAE = 2'b01;

            if ((rtE != 5'd0) && (rtE == writeregM) && regwriteM && !memtoregM)
                forwardBE = 2'b10;
            else if ((rtE != 5'd0) && (rtE == writeregW) && regwriteW)
                forwardBE = 2'b01;

            // Decode-stage forwarding is used for branch comparisons.
            forwardAD = (rsD != 5'd0) && (rsD == writeregM) &&
                        regwriteM && !memtoregM;
            forwardBD = (rtD != 5'd0) && (rtD == writeregM) &&
                        regwriteM && !memtoregM;

            // A load result cannot be consumed in the immediately following EX cycle.
            lwstall = memtoregE && (writeregE != 5'd0) &&
                      ((usesRsD && (rsD == writeregE)) ||
                       (usesRtD && (rtD == writeregE)));

            // A branch waits for an EX result or for a load to reach WB.
            branchstall = branchD &&
                          ((regwriteE && (writeregE != 5'd0) &&
                            ((writeregE == rsD) || (writeregE == rtD))) ||
                           (memtoregM && (writeregM != 5'd0) &&
                            ((writeregM == rsD) || (writeregM == rtD))));

            stallF = lwstall || branchstall;
            stallD = lwstall || branchstall;
            flushE = lwstall || branchstall;
        end
    end

endmodule
