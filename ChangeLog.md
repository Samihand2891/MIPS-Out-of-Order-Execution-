# Change Log

## 2026-11-21

- Repaired `Alu_controller.v`: restored a valid `alu_controller` module, ports, function cases, and `endmodule`.
- Repaired `Controller.v`: declared outputs individually, preserved the existing 9-bit control encodings, and made unsupported opcodes produce inactive controls.
- Repaired `pc_reg.v`: added the missing module name and made `stallf` hold the current PC while an unstalled cycle loads `d`.
- Replaced the duplicate ID/EX implementation accidentally stored in `IF_ID_reg.v` with an IF/ID register supporting flush priority and stall hold.
- Corrected the ID/EX debug check to inspect the incoming 32-bit instruction.
- Replaced the incomplete `MIPS.v` stub with a five-stage in-order datapath and retained an `M_MIPS_CPU(clk, res)` compatibility wrapper.
- Wired sequential PC flow, branch/jump redirects, register-file access, ALU control, data memory, and writeback.
- Replaced the incorrect hazard equations with source-aware load-use detection, EX and branch forwarding, branch dependency stalls, and reset-safe inactive outputs.
- Connected hazard controls to PC/IF-ID stalls, ID/EX bubbles, ALU operand forwarding, store-data forwarding, and branch comparison forwarding.
- Updated `MIPSpipeline.qsf` to select the `MIPS` top and include `MIPS_Pipeline/MIPS.v` with its include search path.
- Expanded `Testbenches/TB_MIPS.v` to check dependent arithmetic, store/load, load-use, taken-branch, jump, memory, and `$zero` behavior.
- Quartus 18.1 Analysis & Elaboration and full Analysis & Synthesis succeeded with 0 errors. Synthesis reported memory initialization warnings and dual-clock register-file read/write behavior warnings.
- The integration testbench has not been run because no Verilog simulator was found on PATH or in the installed Quartus Lite directory.

- Quartus synthesis completed with 17 warnings; no fitter or timing run was performed, and the testbench was not simulated.

## 2026-12-08

- Added the repository README describing the single-cycle, multicycle, five-stage pipeline, and OoO work-in-progress stages.
- Copied the five user-supplied architecture reference images into `docs/images/` and added source captions in the README.
- Recorded that Quartus pipeline synthesis passed with warnings while behavioral simulation and OoO RTL/GDSII results remain pending.

## 2026-12-09

- Added a shortened single-issue OoO definition and described the current planned RAT, free list, PRF/ready table, reservation station/scheduler, ALU, result broadcast, ROB, and in-order retirement focus in the README.
- Added the user-supplied OoO system block diagram to `docs/images/single-issue-ooo-current-focus.png` and labeled it as a target architecture, not verified RTL.
