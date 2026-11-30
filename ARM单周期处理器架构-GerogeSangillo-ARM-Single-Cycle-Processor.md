# ARM 单周期处理器架构

来源：`E:\mysv\GerogeSangillo-ARM-Single-Cycle-Processor`。

这是 Harris《Digital Design and Computer Architecture: ARM Edition》的单周期 ARM 实验，学生在教材子集上加了 RSB 和 STRB。一条指令在一个时钟周期内取指、译码、执行、访存、写回。时钟沿只更新 PC、寄存器堆、条件标志，以及数据存储器的写。

能执行的指令：ADD、SUB、RSB、AND、ORR、LDR、STR、STRB、B。条件执行沿用 ARM 的 Cond 字段。

## 层次

```text
top                         Testbench.sv
├── arm                     Single-Cycle_Processor.sv
│   ├── controller
│   │   ├── decode          主译码、ALU 译码、PC 逻辑写在同一个模块里
│   │   └── condlogic
│   │       └── condcheck
│   └── datapath
│       ├── regfile、extend、adder、mux2、flopr    Generic_Building_Blocks.sv
│       └── alu                                    ALU.sv
├── imem                    64 字指令存储器
└── dmem                    64 字数据存储器
```

`testbench` 产生时钟和复位，并在时钟下降沿检查写总线。

## 一个时钟周期里发生的事

```text
        +4          +4
PC ---->+----------> PC+8 (读 R15)
 |      |
 |      +---------------------------+
 v                                  v
指令存储器 --> decode / condlogic   寄存器堆 A1 --+
                    |                            | Reverse 时与 A2 对调
                    +---- 立即数扩展 ---- ALU ---+--> 结果多路器 --> 写回 / 下一 PC
                    |                    ^
                    +---- 寄存器堆 A2 ---+
                              |
                              +--> WriteData（STR / STRB 的写入数据）
```

下一 PC：

- `PCSrc = 0`：`PC + 4`。
- `PCSrc = 1`：ALU 的结果。分支是 `PC+8 + 偏移`；Rd 为 R15 时，ALU 结果直接成为下一 PC。

读 R15 得到 \(A+8\)，其中 \(A\) 是当前指令地址。

## 数据通路

| 模块 | 作用 |
|---|---|
| `flopr` | PC。异步高有效复位清 0，上升沿装入 `PCNext` |
| `adder` | `PC+4`，再加 4 得到 `PC+8` |
| `regfile` | R0–R14。读地址为 15 时输出 `PC+8`。写在时钟上升沿，没有复位 |
| `extend` | 按 `ImmSrc` 扩展立即数 |
| `alu` | 加、减、与、或，输出 `{N, Z, C, V}` |
| `mux2` | PC、两个读地址、写回数据，以及 RSB 用的两级操作数交换 |

读寄存器号：

- `RegSrc[0] = 0`：A1 是 Rn（`Instr[19:16]`）。为 1 时 A1 是 R15，分支用。
- `RegSrc[1] = 0`：A2 是 Rm（`Instr[3:0]`）。为 1 时 A2 是 Rd（`Instr[15:12]`），STR 要写出去的数。

写寄存器号固定是 Rd。`MemtoReg = 0` 写 ALU 结果，为 1 写数据存储器读出的数。

立即数：

| ImmSrc | 用途 | 结果 |
|---|---|---|
| `00` | 数据处理 | 8 位零扩展 |
| `01` | LDR / STR / STRB | 12 位零扩展 |
| `10` | 分支 | 24 位符号扩展后左移 2 位 |

ALU 控制：

| ALUControl | 运算 |
|---|---|
| `00` | 加 |
| `01` | 减 |
| `10` | 按位与 |
| `11` | 按位或 |

加减用同一套行波加法器。减法是

$$
a - b = a + \sim b + 1
$$

进位 `cout` 是这个加法器的进位。减法时 `cout = 1` 表示没有借位，和 ARM 的 C 标志一致。

## RSB：把两个操作数对调

RSB 的机器码操作数是 `0011`，ALU 仍做减法，多出一个 `Reverse`。

```text
Reverse = 0     SrcA = A1，WriteData = A2
Reverse = 1     SrcA = A2，WriteData = A1
SrcB     = ALUSrc ? 立即数 : WriteData
```

寄存器型 `RSB Rd, Rn, Rm` 因此得到

$$
Rd = Rm - Rn
$$

`RSBS R8, R4, R3` 就是 `R8 = R3 - R4`。`Reverse` 只在数据处理且操作码被认出来时赋值。LDR、STR、B 没有给它赋值。

## 控制器

`controller` 直接取 `Instr[31:12]`。

| 字段 | 指令位 | 含义 |
|---|---|---|
| Cond | `[31:28]` | 执行条件 |
| Op | `[27:26]` | `00` 数据处理，`01` 访存，`10` 分支 |
| Funct | `[25:20]` | I、操作码、S；访存时最低位是 L，`[22]` 是 B |
| Rd | `[15:12]` | 目的寄存器 |

主译码把 11 位控制字一次赋出：

```text
{RegSrc, ImmSrc, ALUSrc, MemtoReg, RegW, MemW, Branch, ALUOp, MemByte}
```

| 指令 | 控制字 | 要点 |
|---|---|---|
| 数据处理，寄存器 | `11'b00000010010` | ALU 第二操作数来自寄存器，`ALUOp = 1` |
| 数据处理，立即数 | `11'b00001010010` | 第二操作数改为 8 位立即数 |
| LDR | `11'b00011110000` | 地址是 Rn 加 12 位偏移，写回来自存储器 |
| STR | `11'b10011101000` | A2 改为 Rd，`MemByte = 0` |
| STRB | `11'b10011101001` | 与 STR 相同，`MemByte = 1` |
| B | `11'b01101000100` | A1 改为 R15，立即数按分支扩展 |

`ALUOp = 0` 时 ALU 固定做加法，用来算地址或分支目标。`ALUOp = 1` 时再看 `Funct[24:21]`：

| 操作码 | 指令 | ALU | Reverse | S=1 时 |
|---|---|---|---|---|
| `0100` | ADD | 加 | 0 | NZ、CV 都可写 |
| `0010` | SUB | 减 | 0 | NZ、CV 都可写 |
| `0011` | RSB | 减 | 1 | NZ、CV 都可写 |
| `0000` | AND | 与 | 0 | 只写 NZ |
| `1100` | ORR | 或 | 0 | 只写 NZ |

S 位是 `Funct[0]`。

$$
FlagW[1] = S
$$

$$
FlagW[0] = S \land (ALUControl \in \{加, 减\})
$$

逻辑运算不更新 C、V。

下一 PC 在条件判断之前是

$$
PCS = ((Rd = 15) \land RegW) \lor Branch
$$

## 条件执行

N、Z 和 C、V 分开放在两个带使能的寄存器 `flopenr` 里。条件判断读的是上一拍留下的标志。

条件成立时：

$$
FlagWrite = FlagW,\quad RegWrite = RegW,\quad MemWrite = MemW,\quad PCSrc = PCS
$$

不成立时这四项都是 0。没有单独的 CMP；比较靠 `SUBS` / `RSBS` 更新标志且结果仍会写入 Rd。

条件码与 ARM 一致：EQ、NE、CS、CC、MI、PL、VS、VC、HI、LS、GE、LT、GT、LE、AL。GE 是 \(N = V\)，LT 是 \(N \ne V\)。

## 存储器

指令存储器、数据存储器都是 64 字。地址取 `[31:2]`，按字寻址。指令存储器在仿真开始时执行

```systemverilog
$readmemh("memfile2.dat", RAM);
```

数据存储器读是组合逻辑。写在时钟上升沿、`MemWrite` 为 1 时发生：

- `MemByte = 0`：只把 `WriteData[7:0]` 零扩展成 32 位写入。
- `MemByte = 1`：写入整个 32 位字。

译码器给 STR 的 `MemByte` 是 0，给 STRB 的是 1。因此按现在的存储器，字存储 STR 反而只写低 8 位，STRB 反而写整字，和指令名相反。

## 测试程序最后为什么是 254

`memfile2.dat` 对应 README 里的 `memfile2.asm`。和教材原程序相比，中间换成了 `RSBS`、`RSB`，结尾换成 `STRB`。

按寄存器值往下走：

| 指令 | 结果 |
|---|---|
| `SUB R0, R15, R15` | R0 = 0 |
| `ADD R2, R0, #5` | R2 = 5 |
| `ADD R3, R0, #12` | R3 = 12 |
| `SUB R7, R3, #9` | R7 = 3 |
| `ORR R4, R7, R2` | R4 = 7 |
| `AND` 再 `ADD` | R5 = 11 |
| `SUBS R8, R5, R7` | R8 = 8，Z = 0 |
| `BEQ END` | 不跳 |
| `RSBS R8, R4, R3` | R8 = 12 − 7 = 5，N = V，后面的 `BGE` 跳过下一条 |
| `RSB R8, R2, R7` | R8 = 3 − 5 = −2，这条没有 S，标志仍是上一条的 |
| `ADDLT` | N = V，不执行，R7 仍是 3 |
| `SUB R7, R7, R2` | R7 = −2，即 `32'hFFFF_FFFE` |
| `STR R7, [R3, #84]` | 地址 96 |

若 STR 按上面的 `MemByte` 只留下低 8 位，存储器里是 `8'hFE`，也就是 254。随后 `LDR` 把 254 读进 R2，`ADD R15, R15, R0` 和 `B END` 跳到结尾。最后

```text
STRB R2, [R0, #100]
```

写总线上的地址是 100，数据是 254。测试平台在时钟下降沿看到这两项就打印 `Simulation succeeded`。地址不是 96 的其它写操作会被判失败，所以中间那次 STR 到 96 被明确放过。

## 和教材实现的差别

- 教材没有 RSB 和 STRB。这里用 `Reverse` 交换减数，用 `MemByte` 区分字节和整字。
- `MemByte` 和数据存储器的判断接反了：STR 写字节，STRB 写整字。测试平台期待的 254 正是 STR 把 `32'hFFFF_FFFE` 截成低字节之后的结果。
- ALU 的 `always_comb` 里面写了 `assign`。这不是过程赋值，按 SystemVerilog 不能放在 `always` 里。
- 零标志写成 `ALUFlags[2] = ~Result`。`Result` 是 32 位，赋给 1 位时只留下最低位的反相，不是“结果为 0”。`SUBS` 得到 8 时最低位是 0，Z 会被错当成 1，`BEQ` 就会误跳。
- 非数据处理指令没有给 `Reverse` 赋值，LDR、STR、B 的操作数交换端会停在旧值。
- 寄存器堆没有复位。R0 靠第一条 `SUB R0, R15, R15` 写成 0。写 R15 时地址是 15，数组只有 0 到 14；结果已经从 PC 多路器进入 PC，但寄存器写会越界。
