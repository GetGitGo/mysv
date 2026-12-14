/*
*/
`timescale 1ns / 1ps

module MainFSM (
    input  logic       CLK,
    input  logic       RESET,
    input  logic [6:0] op,
    output logic       Branch,
    output logic       PCUpdate,
    output logic       RegWrite,
    output logic       MemWrite,
    output logic       IRWrite,
    output logic [1:0] ResultSrc,
    output logic [1:0] ALUSrcB,
    output logic [1:0] ALUSrcA,
    output logic       AdrSrc,
    output logic [1:0] ALUOp
);

  `include "../MainFSM/MainFSMDefs.svh"

  // Branch PCUpdate RegWrite MemWrite IRWrite ResultSrc ALUSrcB ALUSrcA AdrSrc ALUOp
  //   1       1        1        1        1        2         2        2      1     2  = 14
  logic [13:0] controls;

  assign {Branch, PCUpdate, RegWrite, MemWrite, IRWrite,
          ResultSrc, ALUSrcB, ALUSrcA, AdrSrc, ALUOp} = controls;

  fsm_state_e state, nextstate;

  always_ff @(posedge CLK or posedge RESET) begin
    if (RESET) state <= FsmState_0_Fetch;
    else state <= nextstate;
  end

  always_comb begin
    case (state)
      FsmState_0_Fetch: nextstate = FsmState_1_Decode;
      FsmState_1_Decode:
      case (op)
        OpLoad:   nextstate = FsmState_2_MemAdr;
        OpJalr:   nextstate = FsmState_2_MemAdr;
        OpStore:  nextstate = FsmState_2_MemAdr;
        OpRType:  nextstate = FsmState_6_ExecuteR;
        OpIType:  nextstate = FsmState_8_ExecuteI;
        OpJal:    nextstate = FsmState_9_JAL;
        OpBranch: nextstate = FsmState_10_BEQ;
        OpLui:    nextstate = FsmState_11_LUI;
        OpAuipc:  nextstate = FsmState_12_AUIPC;
        default:  nextstate = FsmState_0_Fetch;
      endcase
      FsmState_2_MemAdr:
      if (op == OpLoad) nextstate = FsmState_3_MemRead;
      else if (op == OpJalr) nextstate = FsmState_9_JAL;
      else nextstate = FsmState_5_MemWrite;
      FsmState_3_MemRead: nextstate = FsmState_4_MemWB;
      FsmState_4_MemWB: nextstate = FsmState_0_Fetch;
      FsmState_5_MemWrite: nextstate = FsmState_0_Fetch;
      FsmState_6_ExecuteR: nextstate = FsmState_7_ALUWB;
      FsmState_7_ALUWB: nextstate = FsmState_0_Fetch;
      FsmState_8_ExecuteI: nextstate = FsmState_7_ALUWB;
      FsmState_9_JAL: nextstate = FsmState_7_ALUWB;
      FsmState_10_BEQ: nextstate = FsmState_0_Fetch;
      FsmState_11_LUI: nextstate = FsmState_0_Fetch;
      FsmState_12_AUIPC: nextstate = FsmState_7_ALUWB;
      default: nextstate = FsmState_0_Fetch;
    endcase
  end

  always_comb begin
    case (state)
      FsmState_0_Fetch:    controls = FsmState0FetchControls;
      FsmState_1_Decode:   controls = FsmState1DecodeControls;
      FsmState_2_MemAdr:   controls = FsmState2MemAdrControls;
      FsmState_3_MemRead:  controls = FsmState3MemReadControls;
      FsmState_4_MemWB:    controls = FsmState4MemWBControls;
      FsmState_5_MemWrite: controls = FsmState5MemWriteControls;
      FsmState_6_ExecuteR: controls = FsmState6ExecuteRControls;
      FsmState_7_ALUWB:    controls = FsmState7ALUWBControls;
      FsmState_8_ExecuteI: controls = FsmState8ExecuteIControls;
      FsmState_9_JAL:      controls = FsmState9JALControls;
      FsmState_10_BEQ:     controls = FsmState10BEQControls;
      FsmState_11_LUI:     controls = FsmState11LUIControls;
      FsmState_12_AUIPC:   controls = FsmState12AUIPCControls;
      default:             controls = 14'b0;
    endcase
  end

endmodule : MainFSM
