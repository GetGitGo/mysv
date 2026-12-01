官方 compliance 分成两段：`make` 只编译出 bin，仿真和比对要另跑 `compliance_test.py`。`make` 里真正执行仿真的那一行被注释掉了。

仓库里事先就有的输入：

- 测试源码 `tests/riscv-compliance/riscv-test-suite/<套件>/src/*.S`
- 黄金结果 `.../references/*.reference_output`
- 链接脚本 `riscv-test-env/p/link.ld`、头文件 `riscv-target/tinyriscv/compliance_test.h`
- 软核 RTL

套件是 `rv32i`、`rv32im`、`rv32Zicsr`、`rv32Zifencei`。

## 1. 编译测试程序

在 `tests/riscv-compliance` 下执行 `make`。工具链是 `riscv-none-embed-gcc`。每个 `.S` 做三件事：编译链接、反汇编、导出 bin。

|      |                                                 |
| ---- | ----------------------------------------------- |
| 输入 | `src/I-ADD-01.S`，加上头文件和 `link.ld`        |
| 输出 | `build_generated/rv32i/I-ADD-01.elf`            |
|      | `I-ADD-01.elf.objdump`（反汇编，给人看）        |
|      | `I-ADD-01.elf.bin`（从地址 0 拉平的存储器映像） |

`link.ld` 把代码放在 0，`.data` 按 4KB 对齐。`I-ADD-01` 的结果区因此在 `0x2000`–`0x2090`，bin 里这块初始是 `0xFFFFFFFF`。

## 2. bin 转成仿真能加载的文本

在 `sim/compliance_test` 下执行：

```text
python compliance_test.py ..\..\tests\riscv-compliance\build_generated\rv32i\I-ADD-01.elf.bin inst.data
```

脚本内部第一步调用 `tools/BinToMem_CLI.py`。

|      |                                 |
| ---- | ------------------------------- |
| 输入 | `I-ADD-01.elf.bin`              |
| 输出 | `sim/compliance_test/inst.data` |

bin 是按字节的小端机器码。`inst.data` 把每 4 字节拼成一行 8 位十六进制，供 `$readmemh` 按字读入。

## 3. 编译 RTL 和 testbench

同一条 Python 命令接着调用 `compile_rtl.py ../..`。参数不是 `..`，所以用的是 `tb/compliance_test/tinyriscv_soc_tb.v`，并定义 `` `OUTPUT `` 为 `signature.output`。

|      |                                                       |
| ---- | ----------------------------------------------------- |
| 输入 | `rtl/**/*.v`，`tb/compliance_test/tinyriscv_soc_tb.v` |
| 输出 | `sim/compliance_test/out.vvp`                         |

## 4. 跑仿真

`vvp out.vvp`。testbench 复位后从 ROM 取指执行。

|      |                                                      |
| ---- | ---------------------------------------------------- |
| 输入 | `out.vvp`，以及启动时 `$readmemh` 读入的 `inst.data` |
| 输出 | `signature.output`（要比对的结果）                   |
|      | `run.log`（仿真打印）                                |
|      | `tinyriscv_soc_tb.vcd`（波形）                       |

程序做的事：执行测试，把每条指令的结果 `sw` 进 `begin_signature` 到 `end_signature`；结束时把这两个地址写到 RAM 的 `0x10000008` 和 `0x1000000c`，再把 `1` 写到 `0x10000010`。testbench 等到这个 `1`，按这两个地址从 ROM 把每个字打成一行，写入 `signature.output`。

## 5. 和官方结果比对

还是 `compliance_test.py` 的最后一步。它用 bin 文件名的前缀去 `riscv-test-suite/<套件>/references/` 里找同名参考文件。

|      |                                                              |
| ---- | ------------------------------------------------------------ |
| 输入 | `signature.output`                                           |
|      | `references/I-ADD-01.reference_output`                       |
| 输出 | 终端上一行：`### PASS ###`，或 `!!! FAIL, size != !!!`，或 `!!! FAIL, content != !!!` |

两份文件都是「一行一个 32 位结果」。参考文件是官方事先算好的，这条流程不会重新生成它。