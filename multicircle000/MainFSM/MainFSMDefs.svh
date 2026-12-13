`ifndef MAIN_FSM_DEFS_SVH
`define MAIN_FSM_DEFS_SVH

// ---- 状态枚举 ----
typedef enum logic [3:0] {
  FsmState_0_Fetch = 4'd0,  // Fetch: Instr ← Mem[PC]; PC ← PC+4
  FsmState_1_Decode = 4'd1,  // Decode: ALUOut ← PCTarget
  FsmState_2_MemAdr = 4'd2,  // MemAdr: ALUOut ← rs1 + imm
  FsmState_3_MemRead = 4'd3,  // MemRead: Data ← Mem[ALUOut]
  FsmState_4_MemWB = 4'd4,  // MemWB: rd ← Data
  FsmState_5_MemWrite = 4'd5,  // MemWrite: Mem[ALUOut] ← rd
  FsmState_6_ExecuteR = 4'd6,  // ExecuteR: ALUOut ← rs1 op rs2
  FsmState_7_ALUWB = 4'd7,  // ALUWB: rd ← ALUOut
  FsmState_8_ExecuteI = 4'd8,  // ExecuteI: ALUOut ← rs1 op imm
  FsmState_9_JAL = 4'd9,  // JAL: PC ← ALUOut; ALUOut ← PC+4
  FsmState_10_BEQ     = 4'd10, // Branch: ALUResult = rs1 − rs2; PCWrite←cond|PCUpdate, PC ← ALUOut
  FsmState_11_LUI = 4'd11,  // LUI: rd ← ImmExt
  FsmState_12_AUIPC = 4'd12  // AUIPC: rd ← PC + ImmExt
} fsm_state_e;

// ---- opcode ----
localparam logic [6:0] OpLoad = 7'b0000011;
localparam logic [6:0] OpStore = 7'b0100011;
localparam logic [6:0] OpRType = 7'b0110011;
localparam logic [6:0] OpIType = 7'b0010011;
localparam logic [6:0] OpJal = 7'b1101111;
localparam logic [6:0] OpJalr = 7'b1100111;
localparam logic [6:0] OpBranch = 7'b1100011;
localparam logic [6:0] OpLui = 7'b0110111;
localparam logic [6:0] OpAuipc = 7'b0010111;

// ---- 控制字段 ----
// {Branch, PCUpdate, RegWrite, MemWrite, IRWrite, ResultSrc, ALUSrcB, ALUSrcA, AdrSrc, ALUOp}
localparam logic Branch_0 = 1'b0;
localparam logic Branch_1 = 1'b1;
localparam logic PCUpdate_0 = 1'b0;
localparam logic PCUpdate_1 = 1'b1;
localparam logic RegWrite_0 = 1'b0;
localparam logic RegWrite_1 = 1'b1;
localparam logic MemWrite_0 = 1'b0;
localparam logic MemWrite_1 = 1'b1;
localparam logic IRWrite_0 = 1'b0;
localparam logic IRWrite_1 = 1'b1;
localparam logic [1:0] ResultSrc_0 = 2'b00;
localparam logic [1:0] ResultSrc_1 = 2'b01;
localparam logic [1:0] ResultSrc_2 = 2'b10;
localparam logic [1:0] ResultSrc_3 = 2'b11;
localparam logic [1:0] ALUSrcB_0 = 2'b00;
localparam logic [1:0] ALUSrcB_1 = 2'b01;
localparam logic [1:0] ALUSrcB_2 = 2'b10;
localparam logic [1:0] ALUSrcB_3 = 2'b11;
localparam logic [1:0] ALUSrcA_0 = 2'b00;
localparam logic [1:0] ALUSrcA_1 = 2'b01;
localparam logic [1:0] ALUSrcA_2 = 2'b10;
localparam logic [1:0] ALUSrcA_3 = 2'b11;
localparam logic AdrSrc_0 = 1'b0;
localparam logic AdrSrc_1 = 1'b1;
localparam logic [1:0] ALUOp_0 = 2'b00;
localparam logic [1:0] ALUOp_1 = 2'b01;
localparam logic [1:0] ALUOp_2 = 2'b10;
localparam logic [1:0] ALUOp_3 = 2'b11;

// ---- 各状态控制字（图7.44；圆圈未写的信号=0）----
// S0 Fetch: AdrSrc=0, IRWrite, ALUSrcA=00, ALUSrcB=10, ALUOp=00, ResultSrc=10, PCUpdate
localparam logic [13:0] FsmState0FetchControls = {
  Branch_0,
  PCUpdate_1,
  RegWrite_0,
  MemWrite_0,
  IRWrite_1,
  ResultSrc_2,
  ALUSrcB_2,
  ALUSrcA_0,
  AdrSrc_0,
  ALUOp_0
};
// S1 Decode: ALUSrcA=01, ALUSrcB=01, ALUOp=00
localparam logic [13:0] FsmState1DecodeControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_1,
  ALUSrcA_1,
  AdrSrc_0,
  ALUOp_0
};
// S2 MemAdr: ALUSrcA=10, ALUSrcB=01, ALUOp=00
localparam logic [13:0] FsmState2MemAdrControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_1,
  ALUSrcA_2,
  AdrSrc_0,
  ALUOp_0
};
// S3 MemRead: ResultSrc=00, AdrSrc=1
localparam logic [13:0] FsmState3MemReadControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_0,
  ALUSrcA_0,
  AdrSrc_1,
  ALUOp_0
};
// S4 MemWB: ResultSrc=01, RegWrite
localparam logic [13:0] FsmState4MemWBControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_1,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_1,
  ALUSrcB_0,
  ALUSrcA_0,
  AdrSrc_0,
  ALUOp_0
};
// S5 MemWrite: ResultSrc=00, AdrSrc=1, MemWrite
localparam logic [13:0] FsmState5MemWriteControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_1,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_0,
  ALUSrcA_0,
  AdrSrc_1,
  ALUOp_0
};
// S6 ExecuteR: ALUSrcA=10, ALUSrcB=00, ALUOp=10
localparam logic [13:0] FsmState6ExecuteRControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_0,
  ALUSrcA_2,
  AdrSrc_0,
  ALUOp_2
};
// S7 ALUWB: ResultSrc=00, RegWrite
localparam logic [13:0] FsmState7ALUWBControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_1,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_0,
  ALUSrcA_0,
  AdrSrc_0,
  ALUOp_0
};
// S8 ExecuteI: ALUSrcA=10, ALUSrcB=01, ALUOp=10
localparam logic [13:0] FsmState8ExecuteIControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_1,
  ALUSrcA_2,
  AdrSrc_0,
  ALUOp_2
};
// S9 JAL: ALUSrcA=01, ALUSrcB=10, ALUOp=00, ResultSrc=00, PCUpdate
localparam logic [13:0] FsmState9JALControls = {
  Branch_0,
  PCUpdate_1,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_2,
  ALUSrcA_1,
  AdrSrc_0,
  ALUOp_0
};
// S10 Branch: ALUSrcA=10, ALUSrcB=00, ALUOp=01, ResultSrc=00, Branch（beq/bne/blt/bge/bltu/bgeu）
localparam logic [13:0] FsmState10BEQControls = {
  Branch_1,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_0,
  ALUSrcA_2,
  AdrSrc_0,
  ALUOp_1
};
// S11 LUI: ResultSrc=11 (ImmExt), RegWrite
localparam logic [13:0] FsmState11LUIControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_1,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_3,
  ALUSrcB_0,
  ALUSrcA_0,
  AdrSrc_0,
  ALUOp_0
};
// S12 AUIPC: ResultSrc=11 (ImmExt), RegWrite
localparam logic [13:0] FsmState12AUIPCControls = {
  Branch_0,
  PCUpdate_0,
  RegWrite_0,
  MemWrite_0,
  IRWrite_0,
  ResultSrc_0,
  ALUSrcB_1,
  ALUSrcA_1,
  AdrSrc_0,
  ALUOp_0
};

`endif

