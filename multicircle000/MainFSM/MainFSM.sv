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
    if (RESET) state <= StateFetch;
    else state <= nextstate;
  end

  always_comb begin
    case (state)
      StateFetch: nextstate = StateDecode;
      StateDecode:
      case (op)
        OpLoad:   nextstate = StateMemAdr;
        OpStore:  nextstate = StateMemAdr;
        OpRType:  nextstate = StateExecuteR;
        OpIType:  nextstate = StateExecuteI;
        OpJal:    nextstate = StateJAL;
        OpBranch: nextstate = StateBEQ;
        default:  nextstate = StateFetch;
      endcase
      StateMemAdr:
      if (op == OpLoad) nextstate = StateMemRead;
      else nextstate = StateMemWrite;
      StateMemRead:  nextstate = StateMemWB;
      StateMemWB:    nextstate = StateFetch;
      StateMemWrite: nextstate = StateFetch;
      StateExecuteR: nextstate = StateALUWB;
      StateALUWB:    nextstate = StateFetch;
      StateExecuteI: nextstate = StateALUWB;
      StateJAL:      nextstate = StateALUWB;
      StateBEQ:      nextstate = StateFetch;
      default:       nextstate = StateFetch;
    endcase
  end

  always_comb begin
    case (state)
      StateFetch:    controls = StateFetchControls;
      StateDecode:   controls = StateDecodeControls;
      StateMemAdr:   controls = StateMemAdrControls;
      StateMemRead:  controls = StateMemReadControls;
      StateMemWB:    controls = StateMemWBControls;
      StateMemWrite: controls = StateMemWriteControls;
      StateExecuteR: controls = StateExecuteRControls;
      StateALUWB:    controls = StateALUWBControls;
      StateExecuteI: controls = StateExecuteIControls;
      StateJAL:      controls = StateJALControls;
      StateBEQ:      controls = StateBEQControls;
      default:       controls = 14'b0;
    endcase
  end

endmodule : MainFSM
