## bin 和 output 内容 

官方 compliance 比对的是程序跑完后写下的结果区，不是整份 bin。以 `I-ADD-01` 为例。

**bin**（`tests/riscv-compliance/build_generated/rv32i/I-ADD-01.elf.bin`）是 ELF 用 `objcopy -O binary` 拉平后的存储器映像，从地址 0 开始，由 `BinToMem_CLI.py` 转成 `inst.data` 再灌进仿真 ROM。里面两段：

- 低地址 `.text.init`：测试指令。`I-ADD-01.S` 里一串 `TEST_RR_OP(add, ...)`，每条做一次加法，并把结果 `sw` 到结果区。
- `0x2000` 的 `.data`：`begin_signature` 到 `end_signature`（`0x2090`）。源码里是 `.fill 5, 4, -1`，所以 bin 里这块初始全是 `0xFFFFFFFF`，专门留给测试去覆盖。

**output** 有两份，格式相同：每行一个 32 位十六进制数，无 `0x`，从 `begin_signature` 到 `end_signature`，每次加 4 字节。`I-ADD-01` 共 36 行，对应 36 个结果字。

- `*.reference_output`：官方黄金结果，仓库里现成的，表示指令正确时这块内存应有的值。
- `signature.output`：仿真自己写的。程序结束时把 `1` 写到 `0x10000010`，testbench 等到后，按程序事先写入 `0x10000008` / `0x1000000c` 的起止地址，从 ROM 把这段倒出来。

`I-ADD-01` 的前几行就是源码里前几条 `add` 的预期结果：

```text
00000000    # 0 + (-1) 的目标寄存器是 x0，结果恒为 0
fffff802    # 1 + (-0x7ff)
ffffffff    # 0 + (-1)
fffff5cb    # 0x7ff + (-0x1234)
80000000    # 0 + 0x80000000
```

`compliance_test.py` 只比较这两个文本文件的大小和逐行内容。bin 不参与比较。

## 跑 compliance test

D:\mysv\tinyriscv\sim\compliance_test> python compliance_test.py ..\..\tests\riscv-compliance\build_generated\rv32i\I-ADD-01.elf.bin inst.data

## signature.output 和 run.log

`signature.output` 是 `tinyriscv_soc_tb.v` 在仿真结束时写的。`run.log` 不是，它是 `compliance_test.py` 把 `vvp` 的标准输出和标准错误重定向出来的。

仿真跑到 `ex_end_flag == 1` 后，testbench 打开 `` `OUTPUT ``，把结果区每个字写进去。文件名不是写死在 Verilog 里的，`compile_rtl.py` 编译时用 `-D OUTPUT="signature.output"` 定下来。

```90:94:tinyriscv/tb/compliance_test/tinyriscv_soc_tb.v
        fd = $fopen(`OUTPUT);   // OUTPUT的值在命令行里定义
        for (r = begin_signature; r < end_signature; r = r + 4) begin
            $fdisplay(fd, "%x", tinyriscv_soc_top_0.u_rom._rom[r[31:2]]);
        end
        $fclose(fd);
```

`run.log` 由 Python 创建。里面的 `test running...`、`$readmemh` 警告、`$finish` 是 testbench 的 `$display` 和仿真器打印，经标准输出被收进这个文件。

```62:67:tinyriscv/sim/compliance_test/compliance_test.py
    logfile = open('run.log', 'w')
    vvp_cmd = [r'vvp']
    vvp_cmd.append(r'out.vvp')
    process = subprocess.Popen(vvp_cmd, stdout=logfile, stderr=logfile)
    process.wait(timeout=5)
    logfile.close()
```

## 是否要先 make

跑现成的 compliance 不用 `make`。`build_generated` 里已经有编好的 63 个 `.elf.bin`，直接仿真即可：

```bash
cd /d/mysv/tinyriscv/sim/compliance_test
python compliance_test.py ../../tests/riscv-compliance/build_generated/rv32i/I-ADD-01.elf.bin inst.data
```

Git Bash 不带 `make`。这条 `Makefile` 还写死了工具链路径 `tools/gnu-mcu-eclipse-riscv-none-gcc-8.2.0-.../bin/riscv-none-embed-gcc`，仓库里没有这个编译器。只装 `make` 再执行，编译仍会失败。要重新生成 bin，需要同时装 GNU make 和这份 RISC-V GCC，并把 `RISCV_PREFIX` 指到它的 `bin` 目录。

## 编译 rtl 有错

报错有两层：

1. **Icarus Verilog 14** 不允许先使用后声明。`full_handshake_tx.v` 里的 `ack` 和 `full_handshake_rx.v` 里的 `req` 原先写在组合逻辑后面，已挪到使用之前。编译因此中断，没有生成 `signature.output`，脚本接着就报找不到文件。
2. 编译通过后，仿真结果和官方参考逐字相同。Windows 下 `$fdisplay` 写出 `\r\n`，参考文件是 `\n`，按文件字节数比较会误报 `size !=`。`compliance_test.py` 已改成按行内容比较。

`run.log` 里 `$readmemh` 的 “Not enough words” 是 ROM 深度 4096、程序更短，剩余单元保持默认值，不影响这次结果。

## I-ADD-01.S 做了什么

`I-ADD-01.S` 是 RV32I 官方 compliance 里专门测 `add` 的用例。它自己不算对错，只把每次运算的目标寄存器写进 `.data` 的签名区，仿真结束后和 `I-ADD-01.reference_output` 比对。

文件分成四段。

**入口。** `RV_COMPLIANCE_RV32M` 声明这是机器模式测试。`RV_COMPLIANCE_CODE_BEGIN` 展开成 `.text.init` 里的 `_start`：设 `mtvec`、清 `mstatus`，再 `mret` 进测试代码。

**32 条用例，分成 7 组。** 每组先 `la` 一个结果区基址，再连着几条 `TEST_RR_OP`。以第 52 行为例：

```text
TEST_RR_OP(add, x0, x31, x16, 0x0, -0x1, 0x0, x5, 0, x6)
```

参数依次是指令、目标寄存器、两个源寄存器、预期值、源 1、源 2、结果区基址、字节偏移、临时寄存器。展开后实际执行的是：

```text
li  x31, -1
li  x16, 0
add x0, x31, x16
sw  x0, 0(x5)
```

预期值 `0x0` 在这个移植里不参与比较。`RVTEST_IO_ASSERT_GPR_EQ` 在 `compliance_io.h` 里是空宏，`RVTEST_IO_WRITE_STR` 同样是空的，那些 `"Test Begin"` 字符串不会打印。

用例故意轮换寄存器和边界值：目标寄存器从 `x0` 走到 `x31`；源寄存器也在轮换，并包含目标和源重叠的情况，例如第 70 行 `add x8, x23, x8`。数值覆盖 `0`、`-1`、`0x80000000`、`0x7fffffff` 以及回绕。第 0 条把结果写进 `x0`，`x0` 必须保持为 0，所以签名第一行是 `00000000`，而不是 `-1`。

**收尾。** `RV_COMPLIANCE_HALT` 把 `begin_signature`、`end_signature` 的地址写到 `0x10000008` 和 `0x1000000c`，再把 `1` 写到 `0x10000010`。testbench 看到这个 `1` 就倒出签名。后面的 `RV_COMPLIANCE_CODE_END` 只放一条 `unimp`。

**数据。** `0x2000` 起是 `.data`。`test_1_res` 到 `test_7_res` 各 `.fill 5, 4, -1`，初始全是 `0xFFFFFFFF`。前 6 组每组 5 条，第 7 组只有 2 条，剩下 3 个字保持 `0xFFFFFFFF`。`end_signature` 按 16 字节对齐，多出来的那个字是 0，所以参考文件最后一行是 `00000000`。

## ram 和 rom

两块是分开的。`0x0` 和 `0x10000000` 只是 CPU 地址空间里的两个窗口，各自接到自己的存储数组。

| CPU 地址高 4 位          | 模块  | 数组           | 容量          |
| ------------------------ | ----- | -------------- | ------------- |
| `0x0`                    | `rom` | `_rom[0:4095]` | 4096 字，16KB |
| `0x1`（即 `0x10000000`） | `ram` | `_ram[0:4095]` | 4096 字，16KB |

写 `0x2000` 改的是 `_rom`，写 `0x10000008` 改的是 `_ram`。两边都是片上的 `reg` 数组，综合后通常都变成 FPGA 的块存储器，但不是同一块，数据也不互通。这个 `rom` 端口带写使能，`.data` 的结果才能写进 `_rom`；名字叫 ROM，容量和 RAM 一样大。

是两块独立的存储区。这个 `rom` 模块带写端口，CPU 对 `0x0` 窗口的 `sw` 会写进 `_rom`。

```35:39:tinyriscv/rtl/perips/rom.v
    always @ (posedge clk) begin
        if (we_i == `WriteEnable) begin
            _rom[addr_i[31:2]] <= data_i;
        end
    end
```

`tinyriscv_soc_top` 把总线的 `s0_we_o` 接到这个 `we_i`。名字叫 ROM，是因为它放程序、基址是 `0x0`；实现上和 `ram` 一样是可写数组。compliance 的 `.data` 被链接到 `0x2000`，所以 `add` 的结果能写进这块区域。

代码段也在这片 `rom` 里，和 `.data` 是同一块 `_rom`。`link.ld` 把 `.text.init` 放在地址 `0`。CPU 复位入口 `CpuResetAddr` 也是 `0`，取指地址高 4 位为 0，总线送到 `rom`。仿真开始时 `$readmemh` 把整个 `inst.data` 灌进 `_rom`，里面前面是指令，`0x2000` 之后是 `.data`。
