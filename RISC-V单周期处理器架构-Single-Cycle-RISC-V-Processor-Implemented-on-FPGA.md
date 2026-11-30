# RISC-V 单周期处理器架构

来源：`E:\mysv\Single-Cycle-RISC-V-Processor-Implemented-on-FPGA`。

这是在 Nexys A7 上实现的 32 位 RISC-V 单周期 CPU，作者 Awais Asghar。一条指令在一个时钟周期内完成取指、译码、执行、访存、写回。时钟沿只更新 PC、寄存器堆和数据存储器的写。没有条件标志寄存器，分支在本周期直接比较两个寄存器。

README 写的是完整 RV32I。数据通路覆盖 R、I、S、B、U、J，但 `SLLI`、`FENCE`、`ECALL` / `EBREAK` 和 CSR 没有实现，`LUI` 的运算也不对。

## 层次

```text
top
├── program_counter
├── inst_mem                 256 字，1 KB
├── reg_file                 x0–x31
├── imm_gen
├── alu_logic
├── data_mem                 256 字，1 KB
├── branch_comp
└── control_unit
```

`top` 把 ALU 结果、写使能、寄存器写使能和数据存储器读出值引到外面。测试平台跑 100 个时钟，再把寄存器堆和数据存储器写成 `reg_out.mem`、`data_out.mem`。

## 一个时钟周期里发生的事

```text
PC ----+---->+4 ----+-----------------------> 写回（JAL / JALR 的链接值）
       |     |      |
       |     |      +--> 下一 PC（pc_src = 00）
       v     |
  指令存储器  |
       |     +------------------+
       v                        v
  译码 / 控制单元          ASel=1 时 ALU 的第一操作数
       |                        ^
       +--> 寄存器堆 rs1 -------+
       |         |
       |         +--> 寄存器堆 rs2 --> ALU 第二操作数 / 存储器写数据
       |
       +--> 立即数发生器 ------+--> ALU 第二操作数（BSel）
                              +--> 分支 / JAL 偏移
                              +--> JALR 目标：(rs1 + imm) 的最低位清 0

ALU 结果 --> 数据存储器地址，或写回寄存器
数据存储器读出 --> 写回（Load）
```

下一 PC：

| `pc_src` | 下一 PC | 谁使用 |
|---|---|---|
| `00` | `PC + 4` | 普通指令，以及条件不成立的分支 |
| `01` | `PC + imm` | 成立的分支，以及 JAL |
| `10` | `(rs1 + imm) & ~1` | JALR |

JALR 的目标在 ALU 外面单独相加，再把最低位清 0。这是 RISC-V 要求的对齐。

写回数据：

$$
write\_data =
\begin{cases}
mem\_to\_reg\;?\;dataR : ALU & pc\_src = 00 \\
PC + 4 & pc\_src \ne 00
\end{cases}
$$

JAL、JALR 的 `pc_src` 不是 `00`，所以写入 `rd` 的是 `PC+4`，不是 ALU 结果。分支即使把 `pc_src` 设成 `01`，`reg_write_en` 仍是 0，不会改寄存器。

## 指令字段

所有指令共用这一套切分，再按 opcode 解释：

| 字段 | 位 |
|---|---|
| opcode | `[6:0]` |
| rd | `[11:7]` |
| funct3 | `[14:12]` |
| rs1 | `[19:15]` |
| rs2 | `[24:20]` |
| funct7 | `[31:25]` |

U 型没有 rs1。译码仍把 `[19:15]` 当成 rs1，这会影响 `LUI`。

## 立即数

`imm_gen` 按 opcode 拼 32 位立即数，高位按符号扩展。B 型和 J 型的最低位固定为 0，因为跳转目标按半字对齐，偏移以字节计。

| 类型 | opcode | 拼法 |
|---|---|---|
| I | `0010011`、`0000011`、`1100111` | `imm[11:0] = inst[31:20]`，符号扩展 |
| S | `0100011` | `imm[11:5] = inst[31:25]`，`imm[4:0] = inst[11:7]` |
| B | `1100011` | `imm[12]=inst[31]`，`imm[11]=inst[7]`，`imm[10:5]=inst[30:25]`，`imm[4:1]=inst[11:8]` |
| U | `0110111`、`0010111` | `{inst[31:12], 12'b0}` |
| J | `1101111` | `imm[20]=inst[31]`，`imm[19:12]=inst[19:12]`，`imm[11]=inst[20]`，`imm[10:1]=inst[30:21]` |

R 型没有立即数，发生器输出 0，而且 ALU 第二操作数不选它。

## 控制信号

每个 opcode 先套一组默认值：ALU 做加法，两个操作数都来自寄存器，不写寄存器，不写存储器，下一 PC 是 `PC+4`，比较按有符号。

| 信号 | 含义 |
|---|---|
| `alu_src` | 0：ALU 第二操作数是 rs2；1：是立即数 |
| `a_sel` | 0：第一操作数是 rs1；1：是 PC |
| `alu_op[3:0]` | 见下表 |
| `reg_write_en` | 允许写 rd |
| `mem_write` | 端口名叫 `MemRW`，实际只是写使能。读始终是组合逻辑 |
| `mem_to_reg` | 写回选数据存储器 |
| `pc_src` | 下一 PC 的三选一 |
| `branch_unsigned` | 1 时按无符号比较，用于 `bltu` / `bgeu` |

`alu_op`：

| 编码 | 运算 | 指令 |
|---|---|---|
| `0000` | 加 | ADD、ADDI、地址计算、AUIPC |
| `0001` | 减 | SUB |
| `0010` | 逻辑左移，移位数取低 5 位 | SLL |
| `0011` | 有符号小于则写 1 | SLT、SLTI |
| `0100` | 无符号小于则写 1 | SLTU、SLTIU |
| `0101` | 异或 | XOR、XORI |
| `0110` | 逻辑右移 | SRL、SRLI |
| `0111` | 算术右移 | SRA、SRAI |
| `1000` | 或 | OR、ORI |
| `1001` | 与 | AND、ANDI |
| `1111` | 结果为 0 | 未实现的操作码 |

R 型看 `{funct7, funct3}`。I 型算术看 `funct3`；`funct3 = 101` 时再用 `funct7 == 0100000` 区分 SRAI 和 SRLI。

## 各类指令怎么走

R 型（`0110011`）：`rd = rs1 op rs2`。覆盖 ADD、SUB、SLL、SLT、SLTU、XOR、SRL、SRA、OR、AND。

I 型算术（`0010011`）：第二操作数换成立即数。有 ADDI、SLTI、SLTIU、XORI、ORI、ANDI、SRLI、SRAI。`funct3 = 001` 的 SLLI 落到默认，ALU 操作码变成 `1111`，结果写成 0。

Load（`0000011`）：地址是 `rs1 + imm`，`rd` 写入按 `funct3` 截取并扩展后的存储器数据。

Store（`0100011`）：地址同样是 `rs1 + imm`，写入 rs2。不写寄存器。

分支（`1100011`）：比较 rs1 和 rs2，不经过 ALU。成立时 `pc_src = 01`，目标是 `PC + imm`。

| funct3 | 指令 | 成立条件 |
|---|---|---|
| `000` | BEQ | 相等 |
| `001` | BNE | 不相等 |
| `100` | BLT | 有符号小于 |
| `101` | BGE | 有符号大于等于，也就是“不小于” |
| `110` | BLTU | 无符号小于 |
| `111` | BGEU | 无符号大于等于 |

JAL（`1101111`）：下一 PC 是 `PC + imm`，`rd` 写入 `PC+4`。

JALR（`1100111`）：下一 PC 是 `(rs1 + imm)` 且最低位为 0，`rd` 同样写入 `PC+4`。

AUIPC（`0010111`）：`rd = PC + {imm[31:12], 12'b0}`。第一操作数选 PC，第二操作数选立即数，ALU 做加法。

LUI（`0110111`）：本意是 `rd = {imm[31:12], 12'b0}`。控制只把立即数送进 ALU 的第二操作数，第一操作数仍是 rs1，ALU 做的是加法。U 型没有 rs1，`[19:15]` 其实是立即数的一部分，于是会去读一个无关寄存器再加到立即数上。

## 寄存器堆和 PC

32 个寄存器。x0 读出恒为 0，写入被忽略。其余寄存器在 `write_en` 为 1 时于时钟上升沿写入。仿真开始时用 `reg_init.mem` 初始化，结束时测试平台把内容写到 `reg_out.mem`。

PC 是同步复位：只在时钟上升沿看 `reset`，为 1 时清 0，否则装入 `next_pc`。复位要盖住一个上升沿才生效。测试平台先把 `reset` 拉高 10 ns，时钟周期也是 10 ns。

## 存储器

指令存储器 256 字，组合读，`$readmemh("instructions.mem")`。地址是字节地址，索引用 `addr[31:2]`。`instructions.mem` 开头是：

```text
addi x1, x0, 5
addi x2, x0, 10
addi x3, x0, 15
addi x4, x0, 255
lui  x5, 0x12345
```

数据存储器也是 256 字，用 `data_mem.mem` 初始化。读是组合逻辑，写在时钟上升沿。`funct3` 决定宽度：

| funct3 | 读 | 写 |
|---|---|---|
| `000` | LB，按 `addr[1:0]` 取一字节再符号扩展 | SB，把 rs2 的低 8 位写入对应字节 |
| `001` | LH，按 `addr[1]` 取半字再符号扩展 | SH |
| `010` | LW | SW |
| `100` | LBU | |
| `101` | LHU | |

半字只看 `addr[1]`，所以地址必须已经半字对齐。字节可以落在一个字里的任意字节通道。

## 和 RV32I 的差别

- 没有 `FENCE`、`ECALL`、`EBREAK` 和 CSR。这些 opcode 落入默认，不写寄存器，PC 加 4。
- I 型译码没有 SLLI。R 型 SLL 是有的，ALU 也能左移。
- LUI 做成了“某个寄存器加立即数”，不是把立即数本身写入 rd。
- 分支不产生条件码，本周期用 `branch_comp` 比较。这是 RISC-V 的做法，和前面两份 ARM 设计不同。
- `MemRW` 这个名字像读写控制，接线上只表示写使能。
