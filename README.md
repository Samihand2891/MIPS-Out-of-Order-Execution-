# MIPS Processor Architectures

This repository follows a processor-design progression from single-cycle and multicycle MIPS implementations to a five-stage pipeline, with an out-of-order (OoO) processor planned as the next major extension.

The RTL is organized as separate architecture projects so each design can be studied and validated on its own. The OoO section describes the intended design; it is work in progress and is not yet a completed processor implementation.

## Architecture progression

| Architecture | Project directory | Main idea | Current status |
|---|---|---|---|
| Single-cycle | `MIPS Processor/` | Complete instruction in one clock cycle | RTL and Vivado project included; functional verification status is pending |
| Multicycle | `MIPS_Multicycle/` | Reuse datapath hardware across multiple cycles, controlled by an FSM | RTL and Vivado project included; functional verification status is pending |
| Five-stage pipeline | `MIPS pipeline/MIPS_Pipeline/` | Overlap Fetch, Decode, Execute, Memory, and Writeback | RTL includes forwarding and hazard handling; Quartus Analysis & Synthesis completed, simulation is pending |
| Out of order | Planned | Execute ready instructions dynamically, then commit in program order | Work in progress; implementation and results will be added in later updates |

### 1. Single-cycle MIPS

The single-cycle design uses a datapath where instruction fetch, decode, execution, memory access, and writeback occur within one clock cycle. It provides a straightforward baseline for following instruction flow and control signals. Its supported instruction subset is defined by the project decoders:

- R-type: `add`, `sub`, `and`, `or`, `slt`
- `lw`, `sw`, `beq`, `addi`, and `j`

![Reference diagram of a single-cycle MIPS processor](docs/images/single-cycle-mips-reference.png)

*Reference: Figure 7.11, “Complete single-cycle MIPS processor,” in [Digital Design and Computer Architecture, 2nd edition](https://shop.elsevier.com/books/digital-design-and-computer-architecture/harris/978-0-12-394424-5), by David Money Harris and Sarah L. Harris.*

### 2. Multicycle MIPS

The multicycle design divides instruction execution across several cycles. Its controller is a finite-state machine, and the datapath reuses the ALU and memory interface for different steps. This reduces the amount of work required in any one cycle compared with the single-cycle organization.

The current decoder covers `lw`, `sw`, R-type arithmetic/logical instructions, `beq`, `addi`, and `j`. The source and Vivado project are included; functional verification remains to be documented.

![Reference diagram of a multicycle MIPS processor](docs/images/multicycle-mips-reference.png)

*Reference: Figure 7.27, “Complete multicycle MIPS processor,” in [Digital Design and Computer Architecture, 2nd edition](https://shop.elsevier.com/books/digital-design-and-computer-architecture/harris/978-0-12-394424-5), by David Money Harris and Sarah L. Harris.*

### 3. Five-stage pipelined MIPS

The pipeline divides instruction processing into five stages:

1. **IF — Instruction Fetch**
2. **ID — Instruction Decode and Register Read**
3. **EX — Execute or Address Calculation**
4. **MEM — Data Memory Access**
5. **WB — Register Writeback**

The implementation includes forwarding paths, load-use stalling, branch dependency handling, and branch/jump flushing. Its controller supports R-type operations, `mul`, `lw`, `sw`, `beq`, `addi`, and `j`. The current prototype uses an 8-bit PC for its initial instruction-memory integration.

Quartus 18.1 Analysis & Synthesis completed with zero errors and 17 warnings. The warnings include memory initialization and register-file inference details. The top-level behavioral testbench has not yet been run, so functional correctness is not claimed here.

![Reference diagram of a five-stage pipelined MIPS processor with control](docs/images/pipeline-mips-reference.png)

*Reference: Figure 7.47, “Pipelined processor with control,” in [Digital Design and Computer Architecture, 2nd edition](https://shop.elsevier.com/books/digital-design-and-computer-architecture/harris/978-0-12-394424-5), by David Money Harris and Sarah L. Harris.*

### 4. Out-of-order MIPS — work in progress

**In brief:** A single-issue OoO processor can issue at most one instruction per cycle, while allowing ready instructions to execute before older instructions that are waiting. Register renaming removes false WAR/WAW dependencies; reservation stations track true RAW dependencies and wait for operands. Completed results are broadcast to wake dependent instructions, while the reorder buffer commits architectural state in program order.

The planned implementation will grow from the verified in-order pipeline in stages:

1. Define the supported instruction subset and an instruction-level reference model.
2. Add physical-register renaming and a rename map.
3. Add reservation stations or issue queues to track operand readiness.
4. Add a reorder buffer (ROB) for in-order commit and precise architectural state.
5. Add result broadcast/wakeup logic, such as a common data bus (CDB).
6. Add out-of-order issue and execution, then branch recovery and a load/store queue.
7. Verify correctness and measure performance before considering synthesis or physical implementation.

#### Current implementation focus

The first OoO milestone is a single integer issue path with register alias table (RAT) renaming, a free list, physical register file and ready table, reservation station and scheduler, integer ALU, result broadcast, and a reorder buffer that retires to the architectural register file in order. Branch recovery and a load/store queue are later milestones. This diagram is the current target architecture; it does not represent completed or verified RTL.

![Current focus: planned single-issue out-of-order MIPS architecture](docs/images/single-issue-ooo-current-focus.png)

*Current project focus diagram supplied by the project author. It illustrates the planned blocks and signal flow; it is not a verified RTL schematic.*

No OoO RTL is included yet. Simulation results, synthesis reports, and any GDSII implementation will be added as those milestones are completed. GDSII is a future stretch goal, not a current result.

![General organization of an out-of-order processor](docs/images/ooo-general-reference.png)

*Reference: James E. Smith and Gurindar S. Sohi, “The Microarchitecture of Superscalar Processors,” Proceedings of the IEEE, vol. 83, no. 12, pp. 1609–1624, Dec. 1995 ([paper](https://jes.ece.wisc.edu/papers/superscalar.pdf)).*

![MIPS R10000 superscalar microarchitecture reference](docs/images/mips-r10000-reference.png)

*Reference: Kenneth C. Yeager, “The MIPS R10000 Superscalar Microprocessor,” IEEE Micro, vol. 16, no. 2, pp. 28–41, Apr. 1996 ([DOI](https://doi.org/10.1109/40.491460)).*

## Validation status

Test results, waveforms, and synthesis reports will be added here as each architecture is validated. At present, only the pipelined RTL has a recorded Quartus Analysis & Synthesis result; simulation and physical-design results are still pending.

## Repository layout

```text
MIPS Processor/       Single-cycle project (Vivado)
MIPS_Multicycle/      Multicycle project (Vivado)
MIPS pipeline/        Five-stage pipeline project (Quartus)
docs/images/          Architecture reference diagrams used in this README
```

## References and image credits

The first three diagrams are reference figures from Harris and Harris. The two OoO diagrams come from the cited Smith–Sohi and Yeager references. They are included as background illustrations and are not original project schematics. The RTL implementations in this repository are maintained separately from these reference diagrams.
