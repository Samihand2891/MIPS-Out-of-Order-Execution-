| Instruction | Opcode | `funct` | Register sources | Destination | Operation |
|---|---|---|---|---|---|
| `add rd, rs, rt` | `0x00` | `0x20` | `rs`, `rt` | `rd` | Addition |
| `sub rd, rs, rt` | `0x00` | `0x22` | `rs`, `rt` | `rd` | Subtraction |
| `and rd, rs, rt` | `0x00` | `0x24` | `rs`, `rt` | `rd` | Bitwise AND |
| `or rd, rs, rt` | `0x00` | `0x25` | `rs`, `rt` | `rd` | Bitwise OR |
| `slt rd, rs, rt` | `0x00` | `0x2A` | `rs`, `rt` | `rd` | Signed less-than |
| `addi rt, rs, imm` | `0x08` | — | `rs` only | `rt` | Add sign-extended immediate |



ex: addi r5, r2, -3

operation       = ADD Immediate
source A        = r2, used
source B        = unused as a register
immediate       = 0xFFFFFFFD
destination     = r5
writes register = yes
use imm = YES


ex: add  r6, r5, r2
operation       = ADD
source A        = r5, used
source B        = r2 , used
immediate       = unused
destination     = r6
writes register = yes


addi r5, r5, 1
operation       = ADD
source A        = r5, used
source B        = unused as a register
immediate       = 0x00000001
destination     = r5
writes register = yes
use imm = YES


Decode logic
| Signal | Width | Meaning |
|---|---:|---|
| `instr` | 32 | Input instruction |
| `supported` | 1 | Encoding belongs to our supported subset |
| `alu_op` | 3 | Selected ALU operation |
| `src1_arch`, `src2_arch` | 5 each | Architectural source register numbers |
| `src1_used`, `src2_used` | 1 each | Whether each register source is needed |
| `dst_arch` | 5 | Selected architectural destination |
| `writes_dst` | 1 | Effective register write; false for destination `r0` |
| `use_imm` | 1 | Select immediate for ALU operand B |
| `imm_ext` | 32 | Sign-extended immediate |


