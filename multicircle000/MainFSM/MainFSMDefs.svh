`ifndef MAIN_FSM_DEFS_SVH
`define MAIN_FSM_DEFS_SVH

// ---- 状态枚举 ----
typedef enum logic [3:0] {
  StateFetch    = 4'd0,   // Fetch
  StateDecode   = 4'd1,   // Decode
  StateMemAdr   = 4'd2,   // MemAdr
  StateMemRead  = 4'd3,   // MemRead
  StateMemWB    = 4'd4,   // MemWB
  StateMemWrite = 4'd5,   // MemWrite
  StateExecuteR = 4'd6,   // ExecuteR
  StateALUWB    = 4'd7,   // ALUWB
  StateExecuteI = 4'd8,   // ExecuteI
  StateJAL      = 4'd9,   // JAL
  StateBEQ      = 4'd10   // BEQ
} fsm_state_e;

// ---- opcode ----
localparam logic [6:0] OpLoad = 7'b0000011;
localparam logic [6:0] OpStore = 7'b0100011;
localparam logic [6:0] OpRType = 7'b0110011;
localparam logic [6:0] OpIType = 7'b0010011;
localparam logic [6:0] OpJal = 7'b1101111;
localparam logic [6:0] OpBranch = 7'b1100011;

// ---- 控制字段 ----
// {Branch, PCUpdate, RegWrite, MemWrite, IRWrite, ResultSrc, ALUSrcB, ALUSrcA, AdrSrc, ALUOp}
localparam logic Branch0 = 1'b0;
localparam logic Branch1 = 1'b1;
localparam logic PCUpdate0 = 1'b0;
localparam logic PCUpdate1 = 1'b1;
localparam logic RegWrite0 = 1'b0;
localparam logic RegWrite1 = 1'b1;
localparam logic MemWrite0 = 1'b0;
localparam logic MemWrite1 = 1'b1;
localparam logic IRWrite0 = 1'b0;
localparam logic IRWrite1 = 1'b1;
localparam logic [1:0] ResultSrc0 = 2'b00;
localparam logic [1:0] ResultSrc1 = 2'b01;
localparam logic [1:0] ResultSrc2 = 2'b10;
localparam logic [1:0] ResultSrc3 = 2'b11;
localparam logic [1:0] ALUSrcB0 = 2'b00;
localparam logic [1:0] ALUSrcB1 = 2'b01;
localparam logic [1:0] ALUSrcB2 = 2'b10;
localparam logic [1:0] ALUSrcB3 = 2'b11;
localparam logic [1:0] ALUSrcA0 = 2'b00;
localparam logic [1:0] ALUSrcA1 = 2'b01;
localparam logic [1:0] ALUSrcA2 = 2'b10;
localparam logic [1:0] ALUSrcA3 = 2'b11;
localparam logic AdrSrc0 = 1'b0;
localparam logic AdrSrc1 = 1'b1;
localparam logic [1:0] ALUOp0 = 2'b00;
localparam logic [1:0] ALUOp1 = 2'b01;
localparam logic [1:0] ALUOp2 = 2'b10;
localparam logic [1:0] ALUOp3 = 2'b11;

// ---- 各状态控制字 ----
localparam logic [13:0] StateFetchControls = {
  Branch0,
  PCUpdate1,
  RegWrite0,
  MemWrite0,
  IRWrite1,
  ResultSrc2,
  ALUSrcB2,
  ALUSrcA0,
  AdrSrc0,
  ALUOp0
};  // Fetch
localparam logic [13:0] StateDecodeControls = {
  Branch0,
  PCUpdate0,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB1,
  ALUSrcA1,
  AdrSrc0,
  ALUOp0
};  // Decode
localparam logic [13:0] StateMemAdrControls = {
  Branch0,
  PCUpdate0,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB1,
  ALUSrcA2,
  AdrSrc0,
  ALUOp0
};  // MemAdr
localparam logic [13:0] StateMemReadControls = {
  Branch0,
  PCUpdate0,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB0,
  ALUSrcA0,
  AdrSrc1,
  ALUOp0
};  // MemRead
localparam logic [13:0] StateMemWBControls = {
  Branch0,
  PCUpdate0,
  RegWrite1,
  MemWrite0,
  IRWrite0,
  ResultSrc1,
  ALUSrcB0,
  ALUSrcA0,
  AdrSrc0,
  ALUOp0
};  // MemWB
localparam logic [13:0] StateMemWriteControls = {
  Branch0,
  PCUpdate0,
  RegWrite0,
  MemWrite1,
  IRWrite0,
  ResultSrc0,
  ALUSrcB0,
  ALUSrcA0,
  AdrSrc1,
  ALUOp0
};  // MemWrite
localparam logic [13:0] StateExecuteRControls = {
  Branch0,
  PCUpdate0,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB0,
  ALUSrcA2,
  AdrSrc0,
  ALUOp2
};  // ExecuteR
localparam logic [13:0] StateALUWBControls = {
  Branch0,
  PCUpdate0,
  RegWrite1,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB0,
  ALUSrcA0,
  AdrSrc0,
  ALUOp0
};  // ALUWB
localparam logic [13:0] StateExecuteIControls = {
  Branch0,
  PCUpdate0,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB1,
  ALUSrcA2,
  AdrSrc0,
  ALUOp2
};  // ExecuteI
localparam logic [13:0] StateJALControls = {
  Branch0,
  PCUpdate1,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB2,
  ALUSrcA1,
  AdrSrc0,
  ALUOp0
};  // JAL
localparam logic [13:0] StateBEQControls = {
  Branch1,
  PCUpdate0,
  RegWrite0,
  MemWrite0,
  IRWrite0,
  ResultSrc0,
  ALUSrcB0,
  ALUSrcA2,
  AdrSrc0,
  ALUOp1
};  // BEQ

`endif
