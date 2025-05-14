/*
 * Student ID: 112550157
 */

// ID

`include "Adder.v"
`include "ALU_Ctrl.v"
`include "ALU.v"
`include "Reg_File.v"
`include "Data_Memory.v"
`include "Decoder.v"
`include "Instruction_Memory.v"
`include "MUX_2to1.v"
`include "Pipe_Reg.v"
`include "ProgramCounter.v"
`include "Shift_Left_Two_32.v"
`include "Sign_Extend.v"

`timescale 1ns / 1ps

module Pipe_CPU(
  clk_i,
  rst_i
  );

input clk_i;
input rst_i;

// Internal signals

// IF stage
wire [31:0] PC_in, PC_out, PC_add4, instr;

// ID stage
wire [31:0] IF_ID_PC, IF_ID_INSTR;
wire [31:0] RSdata, RTdata, sign_extended;
wire [1:0] ALUOp, Branch;
wire ALUSrc, RegWrite, RegDst, MemRead, MemWrite, MemtoReg;

// EX stage
wire [31:0] ID_EX_PC, ID_EX_RSdata, ID_EX_RTdata, ID_EX_SIGN_EXT;
wire [4:0] ID_EX_RS, ID_EX_RT, ID_EX_RD;
wire [5:0] ID_EX_FUNCT; // Added wire for function field
wire [1:0] ID_EX_ALUOp, ID_EX_Branch;
wire ID_EX_ALUSrc, ID_EX_RegWrite, ID_EX_RegDst, ID_EX_MemRead, ID_EX_MemWrite, ID_EX_MemtoReg;

wire [31:0] ALU_src2, branch_addr, ALU_result, shifted_addr;
wire [4:0] write_reg;
wire [3:0] ALU_ctrl;
wire ALU_zero, ALU_cout, ALU_overflow;

// MEM stage
wire [31:0] EX_MEM_BRANCH_ADDR, EX_MEM_ALU_RESULT, EX_MEM_RTDATA;
wire [4:0] EX_MEM_WRITE_REG;
wire [1:0] EX_MEM_Branch;
wire EX_MEM_ALU_ZERO, EX_MEM_RegWrite, EX_MEM_MemRead, EX_MEM_MemWrite, EX_MEM_MemtoReg;

wire PCSrc;
wire [31:0] mem_data;

// WB stage
wire [31:0] MEM_WB_MEM_DATA, MEM_WB_ALU_RESULT;
wire [4:0] MEM_WB_WRITE_REG;
wire MEM_WB_RegWrite, MEM_WB_MemtoReg;

wire [31:0] write_data;

// Components in IF stage
MUX_2to1 MUX_PCSrc(
  .data0_i(PC_add4),
  .data1_i(EX_MEM_BRANCH_ADDR),
  .select_i(PCSrc),
  .data_o(PC_in)
);

ProgramCounter PC(
  .clk_i(clk_i),
  .rst_i(rst_i),
  .pc_in_i(PC_in),
  .pc_out_o(PC_out)
);

Instruction_Memory IM(
  .addr_i(PC_out),
  .instr_o(instr)
);

Adder PC_Adder(
  .src1_i(PC_out),
  .src2_i(32'd4),
  .sum_o(PC_add4)
);

// IF/ID pipeline register
Pipe_Reg #(.size(64)) IF_ID(
  .clk_i(clk_i),
  .rst_i(rst_i),
  .data_i({PC_add4, instr}),
  .data_o({IF_ID_PC, IF_ID_INSTR})
);

// Components in ID stage
Reg_File RF(
  .clk_i(clk_i),
  .rst_i(rst_i),
  .RSaddr_i(IF_ID_INSTR[25:21]),
  .RTaddr_i(IF_ID_INSTR[20:16]),
  .RDaddr_i(MEM_WB_WRITE_REG),
  .RDdata_i(write_data),
  .RegWrite_i(MEM_WB_RegWrite),
  .RSdata_o(RSdata),
  .RTdata_o(RTdata)
);

Decoder Control(
  .instr_op_i(IF_ID_INSTR[31:26]),
  .ALUOp_o(ALUOp),
  .ALUSrc_o(ALUSrc),
  .RegWrite_o(RegWrite),
  .RegDst_o(RegDst),
  .Branch_o(Branch),
  .MemRead_o(MemRead),
  .MemWrite_o(MemWrite),
  .MemtoReg_o(MemtoReg)
);

Sign_Extend Sign_Extend(
  .data_i(IF_ID_INSTR[15:0]),
  .data_o(sign_extended)
);

// ID/EX pipeline register
Pipe_Reg #(.size(159)) ID_EX(
  .clk_i(clk_i),
  .rst_i(rst_i),
  .data_i({
    ALUOp, ALUSrc, RegWrite, RegDst, Branch, MemRead, MemWrite, MemtoReg,
    IF_ID_PC, RSdata, RTdata, sign_extended,
    IF_ID_INSTR[25:21], IF_ID_INSTR[20:16], IF_ID_INSTR[15:11], IF_ID_INSTR[5:0]
  }),
  .data_o({
    ID_EX_ALUOp, ID_EX_ALUSrc, ID_EX_RegWrite, ID_EX_RegDst, ID_EX_Branch, ID_EX_MemRead, ID_EX_MemWrite, ID_EX_MemtoReg,
    ID_EX_PC, ID_EX_RSdata, ID_EX_RTdata, ID_EX_SIGN_EXT,
    ID_EX_RS, ID_EX_RT, ID_EX_RD, ID_EX_FUNCT
  })
);

// Components in EX stage
MUX_2to1 MUX_ALUSrc(
  .data0_i(ID_EX_RTdata),
  .data1_i(ID_EX_SIGN_EXT),
  .select_i(ID_EX_ALUSrc),
  .data_o(ALU_src2)
);

MUX_2to1 #(.size(5)) MUX_RegDst(
  .data0_i(ID_EX_RT),
  .data1_i(ID_EX_RD),
  .select_i(ID_EX_RegDst),
  .data_o(write_reg)
);

ALU_Ctrl ALU_Control(
  .funct_i(ID_EX_FUNCT),
  .ALUOp_i(ID_EX_ALUOp),
  .ALUCtrl_o(ALU_ctrl)
);

ALU ALU(
  .src1_i(ID_EX_RSdata),
  .src2_i(ALU_src2),
  .ctrl_i(ALU_ctrl),
  .result_o(ALU_result),
  .zero_o(ALU_zero),
  .cout(ALU_cout),
  .overflow(ALU_overflow)
);

Shift_Left_Two_32 Shifter(
  .data_i(ID_EX_SIGN_EXT),
  .data_o(shifted_addr)
);

Adder Branch_Adder(
  .src1_i(ID_EX_PC),
  .src2_i(shifted_addr),
  .sum_o(branch_addr)
);

// EX/MEM pipeline register
Pipe_Reg #(.size(108)) EX_MEM(
  .clk_i(clk_i),
  .rst_i(rst_i),
  .data_i({
    ID_EX_RegWrite, ID_EX_MemRead, ID_EX_MemWrite, ID_EX_MemtoReg, ID_EX_Branch,
    ALU_zero, branch_addr, ALU_result, ID_EX_RTdata, write_reg
  }),
  .data_o({
    EX_MEM_RegWrite, EX_MEM_MemRead, EX_MEM_MemWrite, EX_MEM_MemtoReg, EX_MEM_Branch,
    EX_MEM_ALU_ZERO, EX_MEM_BRANCH_ADDR, EX_MEM_ALU_RESULT, EX_MEM_RTDATA, EX_MEM_WRITE_REG
  })
);

// Components in MEM stage
// Branch control - handle both BEQ and BNE
assign PCSrc = (EX_MEM_Branch == 2'b01 && EX_MEM_ALU_ZERO) || (EX_MEM_Branch == 2'b10 && !EX_MEM_ALU_ZERO);

Data_Memory DM(
  .clk_i(clk_i),
  .addr_i(EX_MEM_ALU_RESULT),
  .data_i(EX_MEM_RTDATA),
  .MemRead_i(EX_MEM_MemRead),
  .MemWrite_i(EX_MEM_MemWrite),
  .data_o(mem_data)
);

// MEM/WB pipeline register
Pipe_Reg #(.size(71)) MEM_WB(
  .clk_i(clk_i),
  .rst_i(rst_i),
  .data_i({
    EX_MEM_RegWrite, EX_MEM_MemtoReg, mem_data, EX_MEM_ALU_RESULT, EX_MEM_WRITE_REG
  }),
  .data_o({
    MEM_WB_RegWrite, MEM_WB_MemtoReg, MEM_WB_MEM_DATA, MEM_WB_ALU_RESULT, MEM_WB_WRITE_REG
  })
);

// Components in WB stage
MUX_2to1 MUX_MemtoReg(
  .data0_i(MEM_WB_ALU_RESULT),
  .data1_i(MEM_WB_MEM_DATA),
  .select_i(MEM_WB_MemtoReg),
  .data_o(write_data)
);

endmodule