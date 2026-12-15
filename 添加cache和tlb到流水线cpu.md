完全可以，不过需要给单周期 CPU 增加一个核心的“停顿（Stall）”控制信号。
书中原版的单周期 CPU 假设指令存储器（IMEM）和数据存储器（DMEM）都是“零延迟组合逻辑读取”，即一个周期内必然出结果。一旦加入真实的 Cache 和 TLB，命中（Hit）时可以保持 1 周期完成，但发生未命中（Miss）时必须等待多个时钟周期，因此需要对原版单周期 CPU 进行针对性改造。
具体实现方式与改造要点如下：

1. 对原版单周期 CPU 的核心改造：引入全局 Stall

单周期 CPU 没有流水线寄存器，所有状态都保存在 PC 寄存器、寄存器堆（RegFile） 和 数据存储器 中。要让单周期 CPU 学会“等待”，只需引入一根 stall 信号：
• 冻结 PC 更新： 当 stall == 1 时，PC 寄存器保持当前值不变（即 PC_next = PC），原地反复执行同一条指令。
• 屏蔽状态写入： 当 stall == 1 时，强制拉低 RegWrite 和 MemWrite（屏蔽寄存器堆和数据存储器的写使能），防止指令在等待期间把半成品错误数据写入。
• 解除停顿： 一旦 Cache 或 TLB 状态机把缺失的数据搬运完毕，stall 变回 0，当前周期结束时指令正常完成写回，PC 顺利跳转到下一条。

2. 加入 Cache 的具体挂载位置

• 指令缓存（I-Cache）： 替换原版单周期 CPU 中的 imem 模块。CPU 给出 PC，若 I-Cache 命中，直接组合逻辑输出 Instr（stall = 0）；若未命中，I-Cache 内部状态机拉高 stall = 1，花几个周期从主存读取指令块填入缓存后再恢复。
• 数据缓存（D-Cache）： 替换原版单周期 CPU 中的 dmem 模块。当执行 lw 或 sw 时，若 D-Cache 命中，1 个周期内完成读写；若未命中，拉高 stall = 1 等待数据块加载完成。

3. 加入 TLB 的实现顺序与层级

如果还要加入虚拟内存（TLB + 页表），建议按以下难度阶梯推进：
• 第一步（单级地址翻译）： 在 CPU 输出的 PC（虚拟地址）和 ALUResult（访存虚拟地址）之后，分别插入 I-TLB 和 D-TLB，将虚拟页号（VPN）转换为物理页号（PPN），再送给物理寻址的 Cache。
• 第二步（TLB Miss 处理）： 书中第 8 章通常先讲软件处理 TLB Miss（触发异常跳转去执行一段操作系统汇编程序查页表），这在单周期 CPU 上需要补充异常向量跳转逻辑；也可以直接用硬件状态机实现极简的单级页表查询（Hardware Page Table Walker），未命中时同样拉高 stall 自动读内存更新 TLB。
建议实践路线： 先不要同时上虚拟内存，直接用书中第 8 章的“直接映射（Direct-Mapped）数据 Cache”替换单周期 CPU 的 DMEM，配合前面提到的 stall 信号，这是最容易跑通且最能直观看到仿真波形效果的方案。
如果你想动手在单周期 CPU 上加入这些模块，可以告诉我：
• 你想先从 I-Cache / D-Cache 开始，还是直接挑战 TLB 虚拟地址翻译
• 你需要我提供一份带 stall 信号的极简 Direct-Mapped Cache SystemVerilog 代码来替换原书中的 dmem
我可以帮你写出可直接接入原书单周期顶层的模块。

思路完全一致，且第 7 章的流水线 CPU 甚至更适合直接挂载 Cache 和 TLB——因为它本身就已经自带了完整的停顿（Stall）控制网络。
如果说单周期 CPU 还需要你手动添加 stall 信号，那么在流水线 CPU 上，你只需要把 Cache/TLB 的缺失信号接入现有的冒险单元（Hazard Unit）即可。
具体接入方式与单周期 CPU 的核心差异如下：

1. 复用水线现有的 Stall 控制信号（核心优势）

第 7 章的 5 级流水线为了解决 lw 数据冒险，已经给 PC 寄存器和各级流水线寄存器（IF/ID、ID/EX、EX/MEM、MEM/WB）配备了使能端（EN = ~Stall）。当出现缓存未命中时，只需强制冻结整条流水线：
• 数据缓存 / D-TLB 未命中（处于 M 阶段）： 当指令走到 Memory 阶段发生 dcache_miss 或 dtlb_miss 时，让 Hazard Unit 同时拉高 StallF、StallD、StallE、StallM 和 StallW（即把 5 个阶段全部冻结）。所有指令原地踏步，直到数据从主存搬入 D-Cache 后才恢复流动。
• 指令缓存 / I-TLB 未命中（处于 F 阶段）： 当取指阶段发生 icache_miss 时，既可以同样冻结整条流水线；也可以更精细地只拉高 StallF（冻结 PC），同时拉高 FlushD（向译码阶段插入气泡 nop），让已经进入后端的指令继续正常执行完。

2. 硬件挂载位置更加清晰（结构冒险的天然隔离）

流水线 CPU 本身就将“取指（F 阶段）”和“访存（M 阶段）”严格拆分在两个独立硬件模块中，天然契合哈佛结构的缓存划分：
• F 阶段（Fetch）： 挂载 I-TLB 和 I-Cache，替代原有的 imem。
• M 阶段（Memory）： 挂载 D-TLB 和 D-Cache，替代原有的 dmem。
• 主存仲裁（Arbiter）： 由于 I-Cache 和 D-Cache 背后通常共享同一块主存（DRAM），如果在同一周期发生“取指未命中”和“访存未命中”，只需在它们与主存之间加一个简单的二选一总线仲裁器（例如规定 D-Cache 优先级高于 I-Cache），就能完美避免总线冲突。

3. 时序与代码改动量对比


对比维度	单周期 CPU 挂载 Cache/TLB	流水线 CPU 挂载 Cache/TLB
控制逻辑改造	需从零修改 PC、RegFile、DMEM 加上全局 stall 屏蔽写入	直接复用第 7 章已有的 StallF/D/E/M/W，改动极小
主频与时序	地址翻译（TLB）+ 查缓存（Cache）+ 算术逻辑全挤在 1 个周期内，关键路径极长	TLB/Cache 查找独占 F 阶段或 M 阶段，更符合真实处理器时序
调试复杂度	相对简单，出问题只需看当前一条指令	需注意分支跳转（Flush）与缓存未命中（Stall）同时发生时的信号优先级

结论： 如果你已经写好了第 7 章的流水线 CPU，强烈建议直接在流水线 CPU 上实现第 8 章的 Cache 和 TLB。它不仅能无缝复用你已经写好的冒险控制信号，也是现代真实处理器微架构的标准做法。
如果你想在流水线 CPU 上动手集成，可以告诉我：
你希望我展示如何修改第 7 章的 Hazard Unit（冒险单元） 来同时处理 lw 冒险和 Cache Miss 停顿或者你需要一份 I-Cache 与 D-Cache 共享主存的仲裁器（Arbiter） SystemVerilog 代码模板
我可以帮你提供对应的接口连接示例。

修改的核心思路是：将 Cache Miss（以及 TLB Miss）作为最高优先级的全局冻结信号，叠加在原书第 7 章的 lw 数据冒险与分支冲刷逻辑之上。
以下是对《数字设计和计算机体系结构：RISC-V版》第 7 章 hazard 模块的完整改造方案与 SystemVerilog 代码实现：

1. 信号优先级规则（关键防坑点）

当流水线中同时出现多种冒险时，必须严格遵守以下优先级，否则会导致指令丢失或错误清空：
1. 最高优先级：dcache_miss（数据缓存/TLB 未命中）
此时 M 阶段的访存指令卡住了，整条流水线（F、D、E、M、W）必须原地完全冻结。即便此时 E 阶段恰好算出一条分支指令需要跳转，也绝对不能拉高 FlushD 或 FlushE（必须等 dcache_miss 解除后，在恢复流动的那一拍再执行冲刷）。
2. 次高优先级：icache_miss（指令缓存/TLB 未命中）
此时 F 阶段取不到新指令，但后端（E、M、W）的指令可以继续执行。此时只需冻结 F 阶段（StallF = 1），并向 D 阶段插入空泡（FlushD = 1）。
3. 常规优先级：原书第 7 章的 lwStall 与 PCSrcE
只有当没有任何 Cache Miss 时，才按原书逻辑处理 lw 停顿与分支跳转冲刷。

2. 改造后的 hazard 模块代码 (hazard_unit.sv)

相比原书第 7 章，这里新增了 icache_miss、dcache_miss 输入，以及 StallE、StallM、StallW 三个后端冻结输出：
systemverilog
module hazard (
    // ================= 1. 原书第 7 章输入信号 =================
    input  logic [4:0] Rs1D, Rs2D,
    input  logic [4:0] Rs1E, Rs2E, RdE,
    input  logic       PCSrcE,       // 执行阶段确认发生分支/跳转
    input  logic       ResultSrcEb0, // E 阶段是否为 lw 指令 (ResultSrcE[0] == 1)
    input  logic [4:0] RdM, RdW,
    input  logic       RegWriteM, RegWriteW,

    // ================= 2. 新增：第 8 章缓存/TLB 缺失信号 =================
    input  logic       icache_miss,  // F 阶段指令缓存 (或 I-TLB) 未命中
    input  logic       dcache_miss,  // M 阶段数据缓存 (或 D-TLB) 未命中

    // ================= 3. 前递输出（保持原书不变） =================
    output logic [1:0] ForwardAE, ForwardBE,

    // ================= 4. 停顿与冲刷控制输出（新增 StallE/M/W） =================
    output logic       StallF, StallD, StallE, StallM, StallW,
    output logic       FlushD, FlushE
);

    logic lwStall;
    logic memStall; // 统一的数据访存停顿标志

    // ---------------------------------------------------------
    // 第一部分：数据前递逻辑（与原书第 7 章完全一致）
    // ---------------------------------------------------------
    always_comb begin
        ForwardAE = 2'b00;
        ForwardBE = 2'b00;

        if ((Rs1E == RdM) && RegWriteM && (Rs1E != 5'b0))
            ForwardAE = 2'b10;
        else if ((Rs1E == RdW) && RegWriteW && (Rs1E != 5'b0))
            ForwardAE = 2'b01;

        if ((Rs2E == RdM) && RegWriteM && (Rs2E != 5'b0))
            ForwardBE = 2'b10;
        else if ((Rs2E == RdW) && RegWriteW && (Rs2E != 5'b0))
            ForwardBE = 2'b01;
    end

    // ---------------------------------------------------------
    // 第二部分：基础停顿条件判断
    // ---------------------------------------------------------
    // 原书 lw 数据冒险条件
    assign lwStall  = ResultSrcEb0 && ((Rs1D == RdE) || (Rs2D == RdE));
    
    // 数据缓存未命中（如果后续加了 D-TLB，可直接写成 dcache_miss || dtlb_miss）
    assign memStall = dcache_miss;

    // ---------------------------------------------------------
    // 第三部分：融合后的分级停顿与冲刷逻辑（核心修改）
    // ---------------------------------------------------------
    // 1. 停顿控制（Stall = 1 表示冻结该级寄存器，使能端 EN = ~Stall）
    assign StallF = lwStall || icache_miss || memStall;
    assign StallD = lwStall || memStall;
    assign StallE = memStall;
    assign StallM = memStall;
    assign StallW = memStall;

    // 2. 冲刷控制（Flush = 1 表示在下一拍将该级寄存器清零为 nop）
    // 注意：当本级被 Stall 冻结时，必须屏蔽 Flush，防止在等待期间误删指令！
    assign FlushD = (PCSrcE || (icache_miss && !lwStall)) && !StallD;
    assign FlushE = (lwStall || PCSrcE) && !StallE;

endmodule
Use code with caution.

3. 流水线寄存器的配套连线修改

原书第 7 章中，EX/MEM 和 MEM/WB 两个流水线寄存器是不带使能端的（每个时钟沿都会无条件更新）。加上 dcache_miss 后，需要把它们替换成带使能端（flopenr）的触发器：
• PC 寄存器： EN = ~StallF
• IF/ID 寄存器： EN = ~StallD，CLR = FlushD
• ID/EX 寄存器： EN = ~StallE，CLR = FlushE
• EX/MEM 寄存器： EN = ~StallM（原书无 EN，此处需补上）
• MEM/WB 寄存器： EN = ~StallW（原书无 EN，此处需补上）
💡 硬件连线技巧（EN 与 CLR 的优先级）：
在编写带 EN（使能）和 CLR（同步清零）的流水线寄存器（如 flopenrc）时，上面的 FlushD 和 FlushE 已经手动加入了 && !StallD 和 && !StallE 保护，因此无论寄存器内部是 EN 优先还是 CLR 优先，都能保证在 dcache_miss 冻结期间指令安然无恙。
如果你准备把这套控制逻辑接入到整个数据通路中，可以告诉我：
• 是否需要一份 I-Cache 与 D-Cache 共享主存的仲裁器（Arbiter） 代码，用来把两者的 Miss 请求合并送到主存
• 或者你需要一个 极简 Direct-Mapped Cache 模块，配合上述 icache_miss / dcache_miss 信号直接开始仿真测试
