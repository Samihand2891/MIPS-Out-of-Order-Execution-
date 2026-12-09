# Design Decisions

## 2026-11-21

- Kept the current 3-bit ALU-control encoding, 2-bit `aluop`, 8-bit PC register, and existing controller opcode encodings to avoid changing the project's stated interfaces and design choices.
- Named the ALU decoder module `alu_controller` because the prior `alu-controller` name is not a legal Verilog identifier. The file name remains `Alu_controller.v`.
- Kept the existing `pc_reg` port names and widths. A high `stallf` now holds the PC; reset remains asynchronous and active high, matching the existing reset style.
- Used the interface already referenced by `Testbenches/tb_IF_ID_reg.v` for `IF_ID_reg`. `pcsrd` clears the IF/ID outputs, and `stalld` holds them; flush takes priority.
- Made unsupported main-controller opcodes produce all-zero controls so an unknown instruction cannot accidentally write a register or memory.
- The first pass repaired foundational modules. Hazard behavior is now implemented, but still needs functional simulation; memory initialization remains for review.

## Five-stage integration

- `MIPS` is the datapath top with the existing 8-bit byte-addressed PC, converting to a word index for instruction fetch. The existing `M_MIPS_CPU(clk, res)` name remains as a wrapper so the supplied top-level testbench can keep its interface.
- Branch and jump redirects are resolved in Decode and clear stale IF/ID contents. Decode-stage forwarding supports branch comparisons after the required stalls.
- The core now has EX forwarding, store-data forwarding, branch forwarding, load-use stalls, and branch stalls. These paths are connected but remain behaviorally unverified.
## Integration check

- The integration testbench injects a small program with dependent arithmetic, store/load, load-use, taken-branch, and jump cases so the hazard paths can be checked.
- A simulator was not available on PATH during this pass, so the bench remains unrun.
## Quartus project setup

- Updated the Quartus top-level assignment from the stale `MIPSpipeline` name to `MIPS`, added `MIPS_Pipeline/MIPS.v` as the source entry, and added its directory to the include search path. This makes the existing QPF/QSF project analyze the actual RTL.
- Quartus 18.1 analysis/elaboration passed with zero errors. Its memory initialization warnings reflect the 14-word instruction image and empty `memdata.dat`; simulation is still needed to check behavior.
## Hazard handling

- EX forwarding selects the newest matching ALU result from MEM, then WB. MEM-stage loads are excluded from the ALU-result path; load-use detection and WB forwarding cover those cases.
- Store data uses the same forwarded B operand as the EX-stage source register, even when the ALU B input selects the immediate.
- Branch operands can forward from a non-load MEM result. A branch stalls behind a matching EX writer and while a matching load is in MEM.
- Load-use detection checks which source fields are used for the supported R-type, SPECIAL2 multiply, lw, sw, beq, and addi opcodes.
- All new hazard paths require simulation before being treated as correct.
## Synthesis status

- Quartus 18.1 Analysis & Elaboration and Analysis & Synthesis both completed with zero errors. Synthesis emitted warnings for the short/empty memory images and inferred dual-clock register-file behavior because the design writes on the negative edge and reads asynchronously.
- No fitter, timing analysis, or behavioral simulation has been run. The register-file memory inference warning and memory initialization behavior need review before treating the FPGA implementation as ready.
## 2026-12-08 README and reference assets

- Organized the README in the requested single-cycle, multicycle, pipeline, OoO order and based instruction subsets on the project decoders.
- Kept validation claims bounded: pipeline Quartus Analysis & Synthesis is recorded as passing with warnings; simulations for the architecture projects and OoO physical-design results remain pending.
- Copied the supplied figures unchanged into `docs/images/`, gave each a descriptive filename, and added bibliographic attribution and source links so the figures are clearly identified as references rather than project-generated schematics.

## 2026-12-09 OoO README update

- Defined single-issue as at most one issued instruction per cycle and described out-of-order execution with in-order commit to distinguish execution scheduling from architectural retirement.
- Used the supplied system diagram as the current design target, while stating clearly that the OoO RTL is not implemented or verified yet.
- Copied the attached image unchanged into `docs/images/` and embedded it beside the OoO work-in-progress scope.
