/*
 * Student ID: 112550157
 */

// ID
module Decoder(
  instr_op_i,
  ALUOp_o,
  ALUSrc_o,
  RegWrite_o,
  RegDst_o,
  Branch_o,
  MemRead_o,
  MemWrite_o,
  MemtoReg_o
);

// I/O ports
input      [5:0] instr_op_i; // 6-bit opcode

output     [1:0] ALUOp_o;    // ALU control
output           ALUSrc_o;   // ALU source: 0=reg, 1=imm
output           RegWrite_o; // Register write enable
output           RegDst_o;   // Register dest: 0=rt, 1=rd
output     [1:0] Branch_o;   // Branch type: 00=none, 01=BEQ, 10=BNE
output           MemRead_o;  // Memory read enable
output           MemWrite_o; // Memory write enable
output           MemtoReg_o; // Register write data: 0=ALU, 1=Mem

// Internal Signals
reg        [1:0] ALUOp_o;
reg              ALUSrc_o;
reg              RegWrite_o;
reg              RegDst_o;
reg        [1:0] Branch_o;
reg              MemRead_o;
reg              MemWrite_o;
reg              MemtoReg_o;

// Opcode parameters
parameter R_TYPE = 6'b000000;
parameter ADDI   = 6'b001000;
parameter LW     = 6'b101011;
parameter SW     = 6'b100011;
parameter BEQ    = 6'b000101;
parameter BNE    = 6'b000100;

always @(*) begin
  // Default: NOP
  RegDst_o   = 1'b0;
  ALUSrc_o   = 1'b0;
  MemtoReg_o = 1'b0;
  RegWrite_o = 1'b0;
  MemRead_o  = 1'b0;
  MemWrite_o = 1'b0;
  Branch_o   = 2'b00;
  ALUOp_o    = 2'b00;

  case (instr_op_i)
    R_TYPE: begin
      RegDst_o   = 1'b1;
      ALUSrc_o   = 1'b0;
      MemtoReg_o = 1'b0;
      RegWrite_o = 1'b1;
      MemRead_o  = 1'b0;
      MemWrite_o = 1'b0;
      Branch_o   = 2'b00;
      ALUOp_o    = 2'b10;
    end
    ADDI: begin
      RegDst_o   = 1'b0;
      ALUSrc_o   = 1'b1;
      MemtoReg_o = 1'b0;
      RegWrite_o = 1'b1;
      MemRead_o  = 1'b0;
      MemWrite_o = 1'b0;
      Branch_o   = 2'b00;
      ALUOp_o    = 2'b00;
    end
    LW: begin
      RegDst_o   = 1'b0;
      ALUSrc_o   = 1'b1;
      MemtoReg_o = 1'b1;
      RegWrite_o = 1'b1;
      MemRead_o  = 1'b1;
      MemWrite_o = 1'b0;
      Branch_o   = 2'b00;
      ALUOp_o    = 2'b00;
    end
    SW: begin
      ALUSrc_o   = 1'b1;
      RegWrite_o = 1'b0;
      MemRead_o  = 1'b0;
      MemWrite_o = 1'b1;
      Branch_o   = 2'b00;
      ALUOp_o    = 2'b00;
    end
    BEQ: begin
      ALUSrc_o   = 1'b0;
      RegWrite_o = 1'b0;
      MemRead_o  = 1'b0;
      MemWrite_o = 1'b0;
      Branch_o   = 2'b01;
      ALUOp_o    = 2'b01;
    end
    BNE: begin
      ALUSrc_o   = 1'b0;
      RegWrite_o = 1'b0;
      MemRead_o  = 1'b0;
      MemWrite_o = 1'b0;
      Branch_o   = 2'b10;
      ALUOp_o    = 2'b01;
    end
    default: begin
      RegDst_o   = 1'b0;
      ALUSrc_o   = 1'b0;
      MemtoReg_o = 1'b0;
      RegWrite_o = 1'b0;
      MemRead_o  = 1'b0;
      MemWrite_o = 1'b0;
      Branch_o   = 2'b00;
      ALUOp_o    = 2'b00;
    end
  endcase
end

endmodule
