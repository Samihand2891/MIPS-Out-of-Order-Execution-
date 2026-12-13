# Single-Issue OoO MIPS: Implementation TODO

Work through these stages in order. Keep the core arithmetic-only until register renaming, wakeup, out-of-order issue, and ordered retirement make sense and are verified. Read `Design.md` alongside each stage.

## Progress toward the first arithmetic core

**Current stage:** 4, physical registers and renaming. **Next module:** the physical register free list.

| Stages | Status |
| --- | --- |
| 0–1 | Baseline and ISA reviewed. Finish cycle rules and state definitions. |
| 2–3 | Reference model, decoder, ALU, ROB, and architectural register file checked. |
| 4 | Standalone RAT and PRF checked. Free list and rename integration remain. |
| 5–8 | Build the reservation station and scheduler, connect execution and wakeup, integrate fetch and dispatch, then verify the core against the reference model. |
| 9–10 | Later ISA extensions, measurement, and FPGA work. |

Stages 0–8 have **17 checked items and 32 remaining**. These counts track checklist items of different sizes. The current tests establish module behavior and ordered retirement. The first core milestone requires an instruction trace that demonstrates out-of-order issue and matches the reference model at retirement.

## 0. Understand and pin down the baseline

The baseline RTL and encodings have been reviewed. The program-end convention and the full dispatch, issue, wakeup, and retirement trace are still open.

- [ ] Read `Design.md` once end to end; be able to explain the roles of the RAT, physical register file, free list, reservation station, result broadcast, and ROB.
- [x] Inspect the existing MIPS pipeline's decoder and register-file interfaces. Record the exact supported instruction encodings and register-zero behavior before adapting any module.
- [ ] Write down the first core's cycle rules: one dispatch, one issue, one result broadcast, one retirement maximum per cycle; when wakeup takes effect; what happens when a structure is full.
- [ ] Choose a clear program-end convention for simulation (for example, a dedicated halt instruction in the testbench wrapper or a bounded instruction image). Keep it outside the architectural ISA unless deliberately documented.
- [ ] Draw the cycle-by-cycle trace from `Design.md` and confirm that `I2` can issue while `I1` waits, but retirement remains `I0`, `I1`, `I2`.

**Checkpoint:** explain why the core is OoO, why commit is still ordered, and why renaming removes WAR/WAW but not RAW.

## 1. Define the instruction and state model

The ISA and decoder contract are in [docs/isa.md](docs/isa.md). Finalize the reservation station fields, free list representation, and the signal that gates atomic dispatch.

- [x] Freeze the first supported subset: `add`, `sub`, `and`, `or`, `slt`, and `addi` (or a smaller explicitly documented subset).
- [x] Define instruction fields, operation control values, source-use flags, destination-write flags, and immediate extension rules.
- [x] Define architectural state and reset values, including hardwired register zero.
- [ ] Define ROB entry fields, RS entry fields, physical-register ready/value fields, RAT mapping, and free-list representation.
- [x] Define queue invariants: valid entries, head/tail/count, allocation, retirement, wraparound, and reset.
- [ ] Decide and document how dispatch is made atomic when multiple required structures need capacity.

**Checkpoint:** a handwritten table maps each supported instruction into its used sources, destination, and operation without relying on accidental instruction bits.

## 2. Build an in-order reference and small module checks

The decoder and ALU testbenches pass, and [Model/reference.py](Model/reference.py) produces the expected register values. Temporary decoder checks also passed for a destination of `r0`, reserved shift bits, and both signed immediate boundaries.

- [x] Create a simple software-style sequential reference model for the frozen arithmetic subset.
- [x] Check ALU operations, sign extension, destination selection, and register-zero handling independently.
- [x] Specify a short directed instruction program with independent operations, RAW chains, destination reuse, and writes to register zero.
- [x] Define expected committed architectural register values for that program from the reference model.

**Checkpoint:** the reference model produces a known expected state before any OoO scheduling logic is added.

## 3. Implement state and ordered retirement first

The ROB testbench passes ordering, simultaneous allocation and retirement, full stalls, wraparound, and reset. Temporary readback checks also confirmed that the architectural register file changes only on retirement, resets to zero, and reads `r0` as zero. A full ROB offers the freed slot on the cycle after retirement.

- [x] Implement reset-safe architectural registers and the hardwired zero register.
- [x] Implement the small circular ROB storage and empty/full/allocation/retirement control.
- [x] Implement a temporary in-order driver or controlled inputs so ROB allocation and in-order retirement can be checked before adding the RS scheduler.
- [x] Ensure only a completed head entry can update architectural state.
- [x] Define what happens when allocation and retirement target the same cycle, or conservatively disallow reuse until the next cycle.

**Checkpoint:** ROB ordering, wraparound, full/empty behavior, and reset are understandable from a waveform and pass directed checks.

## 4. Add physical registers and renaming

This is the current stage. The RAT and PRF pass standalone tests. The integrated dispatch path still needs to capture source tags and save the old destination tag in the ROB so retirement can return it to the free list. Start with the free list.

- [x] Initialize the RAT to the initial physical mappings and mark those physical values ready.
- [x] Verify the standalone PRF and RAT. The PRF clears readiness on tag reuse. The RAT test for `addi r5, r5, 1` captures `p5` on the rename edge, then a younger read sees `p32`.
- [ ] Implement free-list allocation for destination-writing instructions.
- [ ] On dispatch, capture source physical tags before changing the destination mapping.
- [ ] Save the previous destination mapping in the ROB so it is freed only when the replacing instruction retires.
- [ ] Keep `r0` mapped to a constant-zero source and prevent it from allocating a destination physical register.
- [ ] Handle physical-register exhaustion by stalling dispatch without changing the RAT, ROB, or free list.

**Checkpoint:** directed RAW, WAR, and WAW cases produce sequentially correct committed state; WAR/WAW tests demonstrate that younger independent work need not wait on the old architectural name.

## 5. Add the reservation station and scheduler

- [ ] Allocate one RS entry per dispatched arithmetic instruction.
- [ ] Store ready source values or the physical tags being awaited, plus operation, destination physical register, and ROB index.
- [ ] Select the oldest ready RS entry each cycle; allow a younger ready entry to bypass an older unready entry.
- [ ] Remove an RS entry when it issues and prevent it from issuing twice.
- [ ] Stall dispatch cleanly when the RS is full.

**Checkpoint:** the `I0/I1/I2` trace shows `I2` issuing while `I1` is waiting for `I0`, with final architectural state matching the sequential reference.

## 6. Add execution and result wakeup

- [ ] Connect one integer ALU to one issued operation per cycle.
- [ ] Carry a valid result, physical destination tag, result value, and ROB identity through the result path.
- [ ] On result broadcast, mark the physical register ready, complete the correct ROB entry, and wake every matching RS operand.
- [x] Define the cycle boundary for wakeup; initially let newly broadcast values become issue-ready on the following cycle.
- [ ] Handle operations with no destination without allocating a physical register or waking a destination tag.

**Checkpoint:** chained operations wake from the correct producer, younger independent work can complete first, and no result reaches the wrong ROB or physical-register entry.

## 7. Integrate fetch, decode, and dispatch

- [ ] Add PC and instruction-memory behavior for a short initialized program.
- [ ] Connect decode to the agreed instruction control representation.
- [ ] Make rename/dispatch atomic across ROB, RS, and physical free-list capacity.
- [ ] Hold the fetched instruction and PC stable during a dispatch stall.
- [ ] Add debug-visible sequence numbers or PC fields for waveform inspection.

**Checkpoint:** the integrated arithmetic program retires every instruction exactly once and matches the reference model.

## 8. Verify corner cases and document the first core

- [ ] Check reset while structures are empty and after reset is asserted from a non-empty state.
- [ ] Check ROB and RS full stalls, free-list exhaustion, wraparound, and subsequent recovery.
- [ ] Check no partial rename occurs when dispatch cannot allocate all needed resources.
- [ ] Check a younger completed result cannot commit ahead of an incomplete older ROB head.
- [ ] Check register zero, immediate sign extension, unsupported opcodes, and no-destination operations.
- [ ] Save a waveform showing a younger instruction issuing/completing before an older dependent instruction, followed by ordered retirement.
- [ ] Record simulator, commands, results, and remaining limitations in the OoO project documentation.

**Checkpoint:** every claimed behavior has an observed directed check; no synthesis or board result is claimed before it is actually run.

## 9. Extend the ISA conservatively

- [ ] Add branch/jump instructions with the serialize-and-drain policy from `Design.md`; stop dispatch behind control flow, resolve in order, then redirect the PC.
- [ ] Add a simple data memory and serialize loads/stores by draining older operations and blocking younger dispatch.
- [ ] Apply stores only at retirement; verify load-after-store and store-after-store ordering.
- [ ] Add a load/store queue only after the serialized memory path is correct.
- [ ] Add multiply or additional functional units only after single-ALU wakeup and retirement are stable.
- [ ] Consider branch prediction, speculative dispatch, and recovery only after conservative branch handling is understood and verified.

**Checkpoint:** each new instruction class passes directed checks and sequential-reference comparison before the next class is added.

## 10. Later work, outside the first design

- [ ] Parameterize queue and physical-register sizes after the fixed small configuration works.
- [ ] Measure issue stalls, ROB occupancy, and useful OoO overlap on a few small programs.
- [ ] Revisit FPGA inference, timing, resource use, and a board demonstration after the microarchitecture and simulation are stable.
- [ ] Compare the small core's queueing and retirement behavior with the R10000 and four-way ARMv7 references; do not infer equivalent performance from a shared block name.

## Reference material in this folder

- `Yeager.1996.Micro.pdf` — MIPS R10000 organization and scaling reference.
- `ee13m005.pdf` — four-way ARMv7 OoO design report; useful for studying design complexity and implementation tradeoffs.
- `../docs/images/ooo-general-reference.png` — general OoO organization diagram.
- `../docs/images/mips-r10000-reference.png` — MIPS R10000 microarchitecture diagram.

