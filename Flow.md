# Processor Flow

## Current five-stage intent

1. **Fetch:** `pc_reg` supplies the current 8-bit PC. The PC adder forms the next address, instruction memory returns an instruction, and the IF/ID register captures the instruction and `PC + 4`.
2. **Decode:** `controller` decodes the instruction opcode into register, memory, branch, jump, ALU-source, and ALU-operation controls. The register file reads source operands; sign extension prepares the immediate.
3. **Execute:** `alu_controller` combines `aluop` and the instruction function field to select an ALU operation. The ALU computes arithmetic/logical results; the hazard unit selects forwarded operands and inserts stalls or bubbles when dependencies require them.
4. **Memory:** EX/MEM carries the ALU result, store data, destination register, and control signals to data memory.
5. **Writeback:** MEM/WB carries either the ALU result or memory result to the register file.

## Modules repaired in this pass

- `pc_reg`: asynchronous active-high reset; when `stallf` is high, retain `q`; otherwise load `d` at the rising edge.
- `IF_ID_reg`: at each rising edge, clear instruction and `PC + 4` when `pcsrd` is high; otherwise capture inputs unless `stalld` is high.
- `controller`: opcode to the existing packed control encoding. Unknown opcodes select inactive controls.
- `alu_controller`: `aluop` selects add or subtract directly for address and branch work; R-type function codes select AND, OR, ADD, SUB, MUL, or SLT.

## Integration status

The `MIPS` top connects the five pipeline stages and has a compatibility `M_MIPS_CPU(clk, res)` wrapper. It resolves branch and jump redirects in Decode, forwards operands in EX and for branch comparisons, and stalls for load-use and branch dependencies. Quartus 18.1 Analysis & Elaboration and Analysis & Synthesis passed with zero errors. Synthesis warned about memory initialization and register-file dual-clock inference. No fitter, timing analysis, or functional simulation has been run.

## Integration testbench

`Testbenches/TB_MIPS.v` loads a short program covering EX forwarding, store-data forwarding, a load-use stall, a taken branch, a jump, memory, and `$zero`. It checks resulting registers and data memory, and dumps `MIPS_DUT.vcd`. The bench has not been run because no Verilog simulator was found.
## Hazard control flow

- `hazard_unit` compares Decode and Execute source registers against producer destinations in Execute, Memory, and Writeback.
- For an Execute operand, a matching non-load result in MEM wins; otherwise a matching WB result is selected. Store data follows the same forwarded B source.
- For a branch comparison, matching non-load results from MEM can feed the comparator. A branch waits while a matching producer is in EX and while a matching load is in MEM.
- A load-use match holds PC and IF/ID, then asserts `flushE` to insert a bubble. Once the load reaches WB, the consumer receives the WB value through EX forwarding.
## README navigation

The root `README.md` introduces the architecture progression in this order: single-cycle, multicycle, five-stage pipeline, then out-of-order work in progress. Each section describes the design organization and current verification state. Reference diagrams are stored in `docs/images/` and are embedded beside their matching architecture discussion with source credits.

## Planned OoO flow

Fetch/decode and dispatch allocate a ROB entry and rename destination registers through the RAT/free list. Source tags and readiness state enter the reservation station. The scheduler selects a ready instruction for the integer ALU. A completed value broadcasts to update the physical register file and wake dependents. The ROB retires completed instructions in program order to the architectural register file. The accompanying diagram is the current architecture target; it does not depict implemented RTL yet.
