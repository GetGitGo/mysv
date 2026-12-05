# SystemVerilog 风格约定

适用目录：`singlecircle001`（及后续同类单周期 CPU 模块）。

## 1. 命名

| 对象 | 规则 | 例 |
|---|---|---|
| module / 文件名 | PascalCase，文件名与模块名一致 | `RegisterFile.sv`、`module RegisterFile` |
| module 端口 | 保持教材原写法，不改 | `CLK`、`WE3`、`A1`、`WD3`、`PCNext`、`ALUControl` |
| 信号 / 变量 | 小写 snake_case | `pc`、`pc_next`、`instruction`、`imm_ext`、`alu_result` |
| parameter / localparam | 全大写 | `DEPTH`、`AW` |
| 宏 | 全大写 | `` `define NUM_TESTS 10 `` |
| 实例名 | camelCase，等于模块名首字母小写 | `programCounter`、`instructionMemory`、`alu` |
| 时钟（tb 内信号） | `clk` | `.CLK(clk)` |
| tb 文件 | 模块名 + `_tb` | `ALU_tb.sv` |
| tb 向量数据 | 模块名 + `_tb_data.txt` | `ALU_tb_data.txt` |
| 预装内存数据 | 模块名 + `_mem.txt` | `DataMemory_mem.txt` |

规则要点：

- 端口名属于模块接口，不改；连接到端口的外部信号一律小写 snake_case。
- 教材里的信号名用作模块端口。集成到上层时，wire 用对应的小写 snake_case。不要把教材名留在 wire 上，再给端口另起名字。
- 端口连接写 `.端口名(信号名)`，例：`.WE3(we3)`、`.PCNext(pc_next)`、`.ALUOp(alu_op)`。教材名本身已是小写时，端口和 wire 可以同名，如 `.func3(func3)`。
- 期望值信号加 `_expected` 后缀：`rd_expected`、`alu_result_expected`。
- `endmodule` 带标签：`endmodule : RegisterFile`，标签与模块名一致。

## 2. 模块结构

- 文件开头用块注释写图号或章节，例：`/* 图 7.1 ... */`。
- 紧接 `` `timescale 1ns / 1ps ``，同一设计内所有模块必须一致，否则 slang 报错。
- 组合逻辑：单表达式用 `assign`，多分支用 `always_comb` + `case`（带 `default`）。
- 时序逻辑：用 `always_ff @(posedge CLK)` + 非阻塞赋值 `<=`。
- 由 tb 预装的内存（如 `mem`）：写入块用 `always @(posedge CLK)`，不能用 `always_ff`，否则 slang 报多驱动。

## 3. testbench 结构

固定骨架（所有 `_tb.sv` 一致）：

```systemverilog
`define NUM_TESTS 10

logic [4:0] vector_num, errors;
// {字段1, 字段2, ...}
//  位宽   位宽        => N bits
logic [N-1:0] test_vectors[0:`NUM_TESTS-1];
```

- 向量数组：`test_vectors`；计数：`vector_num`、`errors`。
- 向量位宽 = 各字段位宽之和，位宽注释写在 `{...}` 注释下一行。
- `vector_num` 位宽要能数到 `NUM_TESTS`：32 条以上用 6 位。
- 初始化块：设初值 → `$readmemh` → `$dumpfile` / `$dumpvars(0, dut)`。
- 时序模块：上升沿后 `#1` 施加激励，下降沿检查并 `vector_num++`，到 `NUM_TESTS` 打印汇总并 `$finish`。
- 组合模块：`while` 循环，赋值 → `#1` → 比较。
- 汇总格式：`$display("%d tests completed with %d errors", ...)`。
- 出错信息用信号名：`Error: alu_control=%b, a=%h ...`。

## 4. 数据文件（`_tb_data.txt`）

- 第一行是字段注释，字段名与 tb 中信号名一致：`// {alu_control}_{a}_{b}_{alu_result_expected}   3 / 32 / 32 / 32`。
- 每行一条向量，十六进制，字段之间用 `_` 分隔。
- 字段位宽不是 4 的倍数时，该字段占整数个十六进制位，高位补 0：`WE`（1 位）写成 `0`/`1`，`ALUControl`（3 位）写成 `0`–`7`。
- 行尾注释：`// 序号 说明`，如 `// 3 read word2, write committed`。
- 取指和访存地址必须字对齐（低 2 位为 0）。
- 期望值不要手算，用脚本生成。

## 5. 预装数据

- 预装由 tb 做，RTL 不含 `$readmemh` 和文件参数。
- 写法：`$readmemh("X_mem.txt", dut.mem, 0, N-1);`，显式给出范围，避免 iverilog 的 "Not enough words" 警告。
- 读是组合逻辑、写是同步逻辑的模块：写向量的 `*_expected` 是旧值，下一条向量才读到新值。

## 6. 检查流程

每个模块改动后至少运行：

```
slang X.sv X_tb.sv
iverilog -g2012 -o X.vvp X.sv X_tb.sv && vvp X.vvp
```

Git Bash 下需先去掉 PATH 里的 `/mingw64/bin`，直接运行目录里的 `iv-vpp.sh`。
