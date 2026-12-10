# Single-Issue OoO MIPS: Implementation TODO

Work through these stages in order. Keep the core arithmetic-only until register renaming, wakeup, out-of-order issue, and ordered retirement make sense and are verified. Read `Design.md` alongside each stage.

## 0. Understand and pin down the baseline

- [ ] Read `Design.md` once end to end; be able to explain the roles of the RAT, physical register file, free list, reservation station, result broadcast, and ROB.
- [ ] Inspect the existing MIPS pipeline's decoder and register-file interfaces. Record the exact supported instruction encodings and register-zero behavior before adapting any module.
- [ ] Write down the first core's cycle rules: one dispatch, one issue, one result broadcast, one retirement maximum per cycle; when wakeup takes effect; what happens when a structure is full.
- [ ] Choose a clear program-end convention for simulation (for example, a dedicated halt instruction in the testbench wrapper or a bounded instruction image). Keep it outside the architectural ISA unless deliberately documented.
- [ ] Draw the cycle-by-cycle trace from `Design.md` and confirm that `I2` can issue while `I1` waits, but retirement remains `I0`, `I1`, `I2`.

**Checkpoint:** explain why the core is OoO, why commit is still ordered, and why renaming removes WAR/WAW but not RAW.

## 1. Define the instruction and state model

- [ ] Freeze the first supported subset: `add`, `sub`, `and`, `or`, `slt`, and `addi` (or a smaller explicitly documented subset).
- [ ] Define instruction fields, operation control values, source-use flags, destination-write flags, and immediate extension rules.
- [ ] Define architectural state and reset values, including hardwired register zero.
- [ ] Define ROB entry fields, RS entry fields, physical-register ready/value fields, RAT mapping, and free-list representation.
- [ ] Define queue invariants: valid entries, head/tail/count, allocation, retirement, wraparound, and reset.
- [ ] Decide and document how dispatch is made atomic when multiple required structures need capacity.

**Checkpoint:** a handwritten table maps each supported instruction into its used sources, destination, and operation without relying on accidental instruction bits.

## 2. Build an in-order reference and small module checks

- [ ] Create a simple software-style sequential reference model for the frozen arithmetic subset.
- [ ] Check ALU operations, sign extension, destination selection, and register-zero handling independently.
- [ ] Specify a short directed instruction program with independent operations, RAW chains, destination reuse, and writes to register zero.
- [ ] Define expected committed architectural register values for that program from the reference model.

**Checkpoint:** the reference model produces a known expected state before any OoO scheduling logic is added.

## 3. Implement state and ordered retirement first

- [ ] Implement reset-safe architectural registers and the hardwired zero register.
- [ ] Implement the small circular ROB storage and empty/full/allocation/retirement control.
- [ ] Implement a temporary in-order driver or controlled inputs so ROB allocation and in-order retirement can be checked before adding the RS scheduler.
- [ ] Ensure only a completed head entry can update architectural state.
- [ ] Define what happens when allocation and retirement target the same cycle, or conservatively disallow reuse until the next cycle.

**Checkpoint:** ROB ordering, wraparound, full/empty behavior, and reset are understandable from a waveform and pass directed checks.

## 4. Add physical registers and renaming

- [ ] Initialize the RAT to the initial physical mappings and mark those physical values ready.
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
- [ ] Define the cycle boundary for wakeup; initially let newly broadcast values become issue-ready on the following cycle.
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

