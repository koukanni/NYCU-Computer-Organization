/*
 * Student ID: 112550157
 * FINAL CORRECTED VERSION
 */

`include "Adder.v"
`include "ALU_Ctrl.v"
`include "ALU.v"
`include "Data_Memory.v"
`include "Decoder.v"
`include "Forwarding_Unit.v"
`include "Hazard_Detection.v"
`include "Instruction_Memory.v"
`include "MUX_2to1.v"
`include "MUX_3to1.v"
`include "Reg_File.v"
`include "Shift_Left_Two_32.v"
`include "Sign_Extend.v"
`include "Pipe_Reg.v"
`include "ProgramCounter.v"

`timescale 1ns / 1ps

module Pipe_CPU_PRO(
    clk_i,
    rst_i
);
    
input clk_i;
input rst_i;

// --- Signal Declarations ---

// IF Stage
wire [31:0] pc_out, pc_in;
wire [31:0] pc_add4;
wire [31:0] instr;

// ID Stage
wire [31:0] ifid_pc, ifid_instr;
wire [31:0] reg_rs_data, reg_rt_data;
wire [31:0] sign_ext_out;
wire [1:0]  aluop;
wire        alusrc, regwrite, regdst, memread, memwrite, memtoreg;
wire [1:0]  branch;

// EX Stage  
wire [31:0] idex_pc, idex_reg_rs, idex_reg_rt, idex_sign_ext;
wire [4:0]  idex_rs, idex_rt, idex_rd;
wire [1:0]  idex_aluop;
wire        idex_alusrc, idex_regwrite, idex_regdst, idex_memread, idex_memwrite, idex_memtoreg;
wire [1:0]  idex_branch;
wire [31:0] alu_src1, alu_src2, alu_src2_forward, alu_result;
wire [4:0]  write_reg;
wire [3:0]  alu_ctrl;
wire        alu_zero;
wire [1:0]  forwarda, forwardb;
wire        branch_taken; // Generated in EX Stage
wire [31:0] pc_branch;    // Generated in EX Stage

// MEM Stage
wire [31:0] exmem_alu_result, exmem_reg_rt;
wire [4:0]  exmem_write_reg;
wire        exmem_regwrite, exmem_memread, exmem_memwrite, exmem_memtoreg;
wire [31:0] mem_data;

// WB Stage
wire [31:0] memwb_alu_result, memwb_mem_data;
wire [4:0]  memwb_write_reg;
wire        memwb_regwrite, memwb_memtoreg;
wire [31:0] write_data;

// Control Signals from Hazard Unit
wire pc_write, ifid_write, idex_flush, ifid_flush;


// IF Stage: Instruction Fetch
ProgramCounter PC(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .pc_write(pc_write), // Controlled by Hazard Unit
    .pc_in_i(pc_in),
    .pc_out_o(pc_out)
);

Instruction_Memory IM(
    .addr_i(pc_out),
    .instr_o(instr)
);

Adder PC_Add4(
    .src1_i(pc_out),
    .src2_i(32'd4),
    .sum_o(pc_add4)
);

MUX_2to1 PC_MUX(
    .data0_i(pc_add4),
    .data1_i(pc_branch),    // Branch target address comes from EX stage
    .select_i(branch_taken), // Branch decision comes from EX stage
    .data_o(pc_in)
);

// IF/ID Pipeline Register
Pipe_Reg #(.size(64)) IFID(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .flush(ifid_flush),   // Controlled by Hazard Unit
    .write(ifid_write),   // Controlled by Hazard Unit
    .data_i({pc_add4, instr}),
    .data_o({ifid_pc, ifid_instr})
);

// ID Stage: Instruction Decode & Register Fetch
Reg_File RF(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .RSaddr_i(ifid_instr[25:21]),
    .RTaddr_i(ifid_instr[20:16]),
    .RDaddr_i(memwb_write_reg), // Write port is from WB stage
    .RDdata_i(write_data),
    .RegWrite_i(memwb_regwrite),
    .RSdata_o(reg_rs_data),
    .RTdata_o(reg_rt_data)
);

Decoder DC(
    .instr_op_i(ifid_instr[31:26]),
    .ALUOp_o(aluop),
    .ALUSrc_o(alusrc),
    .RegWrite_o(regwrite),
    .RegDst_o(regdst),
    .Branch_o(branch),
    .MemRead_o(memread),
    .MemWrite_o(memwrite),
    .MemtoReg_o(memtoreg)
);

Sign_Extend SE(
    .data_i(ifid_instr[15:0]),
    .data_o(sign_ext_out)
);

// Hazard Unit is in the ID stage. It looks ahead and controls the previous stages.
Hazard_Detection HD(
    .memread(idex_memread),
    .instr_i(ifid_instr),
    .idex_regt(idex_rt),
    .branch(branch_taken), // Branch decision is fed back from EX stage
    .pcwrite(pc_write),
    .ifid_write(ifid_write),
    .ifid_flush(ifid_flush),
    .idex_flush(idex_flush),
    .exmem_flush() // Leave this disconnected
);

// ID/EX Pipeline Register
Pipe_Reg #(.size(153)) IDEX(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .flush(idex_flush), // Controlled ONLY by Hazard Unit (for load-use stall)
    .write(1'b1),
    .data_i({ifid_pc, reg_rs_data, reg_rt_data, sign_ext_out, 
             ifid_instr[25:21], ifid_instr[20:16], ifid_instr[15:11],
             aluop, alusrc, regwrite, regdst, memread, memwrite, memtoreg, branch}),
    .data_o({idex_pc, idex_reg_rs, idex_reg_rt, idex_sign_ext,
             idex_rs, idex_rt, idex_rd,
             idex_aluop, idex_alusrc, idex_regwrite, idex_regdst, 
             idex_memread, idex_memwrite, idex_memtoreg, idex_branch})
);

// EX Stage: Execute / Address Calculation
Forwarding_Unit FU(
    .regwrite_mem(exmem_regwrite),
    .regwrite_wb(memwb_regwrite),
    .idex_regs(idex_rs),
    .idex_regt(idex_rt),
    .exmem_regd(exmem_write_reg),
    .memwb_regd(memwb_write_reg),
    .forwarda(forwarda),
    .forwardb(forwardb)
);

MUX_3to1 ForwardA_MUX(
    .data0_i(idex_reg_rs),
    .data1_i(write_data),      // Forward from MEM/WB
    .data2_i(exmem_alu_result), // Forward from EX/MEM
    .select_i(forwarda),
    .data_o(alu_src1)
);

MUX_3to1 ForwardB_MUX(
    .data0_i(idex_reg_rt),
    .data1_i(write_data),       // Forward from MEM/WB
    .data2_i(exmem_alu_result),  // Forward from EX/MEM
    .select_i(forwardb),
    .data_o(alu_src2_forward)
);

MUX_2to1 ALUSrc_MUX(
    .data0_i(alu_src2_forward),
    .data1_i(idex_sign_ext),
    .select_i(idex_alusrc),
    .data_o(alu_src2)
);

assign write_reg = idex_regdst ? idex_rd : idex_rt;

ALU_Ctrl AC(
    .funct_i(idex_sign_ext[5:0]),
    .ALUOp_i(idex_aluop),
    .ALUCtrl_o(alu_ctrl)
);

ALU ALU_unit(
    .src1_i(alu_src1),
    .src2_i(alu_src2),
    .ctrl_i(alu_ctrl),
    .result_o(alu_result),
    .zero_o(alu_zero)
);

// -- Branch Logic MOVED to EX Stage --
wire [31:0] branch_addr_ex;
Shift_Left_Two_32 SL2_EX(
    .data_i(idex_sign_ext),
    .data_o(branch_addr_ex)
);

Adder Branch_Add_EX(
    .src1_i(idex_pc),
    .src2_i(branch_addr_ex),
    .sum_o(pc_branch)
);

// The branch decision is made here, based on ALU output.
assign branch_taken = (idex_branch == 2'b01 && alu_zero) || // BEQ
                      (idex_branch == 2'b10 && !alu_zero); // BNE

// EX/MEM Pipeline Register
Pipe_Reg #(.size(73)) EXMEM(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .flush(1'b0), // This stage is not flushed by ID stage hazards
    .write(1'b1),
    .data_i({alu_result, alu_src2_forward, write_reg,
             idex_regwrite, idex_memread, idex_memwrite, idex_memtoreg}),
    .data_o({exmem_alu_result, exmem_reg_rt, exmem_write_reg,
             exmem_regwrite, exmem_memread, exmem_memwrite, exmem_memtoreg})
);

// MEM Stage: Memory Access
Data_Memory DM(
    .clk_i(clk_i),
    .addr_i(exmem_alu_result),
    .data_i(exmem_reg_rt),
    .MemRead_i(exmem_memread),
    .MemWrite_i(exmem_memwrite),
    .data_o(mem_data)
);

// MEM/WB Pipeline Register
Pipe_Reg #(.size(71)) MEMWB(
    .clk_i(clk_i),
    .rst_i(rst_i),
    .flush(1'b0),
    .write(1'b1),
    .data_i({exmem_alu_result, mem_data, exmem_write_reg,
             exmem_regwrite, exmem_memtoreg}),
    .data_o({memwb_alu_result, memwb_mem_data, memwb_write_reg,
             memwb_regwrite, memwb_memtoreg})
);

// WB Stage: Write Back
MUX_2to1 MemtoReg_MUX(
    .data0_i(memwb_alu_result),
    .data1_i(memwb_mem_data),
    .select_i(memwb_memtoreg),
    .data_o(write_data)
);

endmodule