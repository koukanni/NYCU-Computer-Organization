/*
 * Student ID: 112550157
 */

`include "ProgramCounter.v"
`include "Instr_Memory.v"
`include "Reg_File.v"
`include "Data_Memory.v"
`include "Decoder.v"
`include "ALU_Ctrl.v"
`include "ALU.v"
`include "Adder.v"
`include "Sign_Extend.v"
`include "Shift_Left_Two_32.v"
`include "MUX_2to1.v"
`include "MUX_3to1.v"

module Simple_Single_CPU(
        clk_i,
	rst_i
);
		
// I/O port
input         clk_i;
input         rst_i;

// Internal Signals
wire [32-1:0] pc_in;
wire [32-1:0] pc_out;
wire [32-1:0] pc_add4;
wire [32-1:0] instr;
wire [32-1:0] ALUResult;
wire [32-1:0] RSdata;
wire [32-1:0] RTdata;
wire [32-1:0] extended_imm;
wire [32-1:0] shifted_imm;
wire [32-1:0] branch_addr;
wire [32-1:0] jump_addr;
wire [32-1:0] jr_addr;
wire [32-1:0] ALUsrc2;
wire [32-1:0] MemData;
wire [32-1:0] RDdata;
wire [5-1:0]  RDaddr;
wire [4-1:0]  ALUCtrl;
wire          ALUSrc;
wire          RegWrite;
wire [2-1:0]  RegDst;
wire [2-1:0]  MemtoReg;
wire [2-1:0]  Branch;
wire          Jump;
wire          MemRead;
wire          MemWrite;
wire [2-1:0]  ALUOp;
wire          Zero;
wire          Overflow;
wire          BranchTaken;
wire [32-1:0] branch_or_pc4;
wire [32-1:0] after_jump;

// PC
assign BranchTaken = ((Branch == 2'b01 && Zero) || (Branch == 2'b10 && !Zero)) ? 1'b1 : 1'b0;

ProgramCounter PC(
        .clk_i(clk_i),      
        .rst_i(rst_i),     
        .pc_in_i(pc_in),   
        .pc_out_o(pc_out) 
);

Adder PC_Add4(
        .src1_i(pc_out),
        .src2_i(32'd4),
        .sum_o(pc_add4)
);

Instr_Memory IM(
        .pc_addr_i(pc_out),  
        .instr_o(instr)    
);

// MUX for Register Destination (rd or rt or $ra)
MUX_3to1 #(.size(5)) Mux_RegDst(
        .data0_i(instr[20:16]),
        .data1_i(instr[15:11]),
        .data2_i(5'd31),
        .select_i(RegDst),
        .data_o(RDaddr)
);

// Register File
Reg_File Registers(
        .clk_i(clk_i),
        .rst_i(rst_i),     
        .RSaddr_i(instr[25:21]),
        .RTaddr_i(instr[20:16]),
        .RDaddr_i(RDaddr), 
        .RDdata_i(RDdata),
        .RegWrite_i(RegWrite),
        .RSdata_o(RSdata),  
        .RTdata_o(RTdata) 
);

// Decoder
Decoder Control(
        .instr_op_i(instr[31:26]), 
        .ALU_op_o(ALUOp),
        .ALUSrc_o(ALUSrc),
        .RegWrite_o(RegWrite),
        .RegDst_o(RegDst),
        .Branch_o(Branch),
        .Jump_o(Jump),
        .MemRead_o(MemRead),
        .MemWrite_o(MemWrite),
        .MemtoReg_o(MemtoReg)
);

// Sign Extend
Sign_Extend Sign_Extend(
        .data_i(instr[15:0]),
        .data_o(extended_imm)
);

// MUX for ALU source 2
MUX_2to1 #(.size(32)) Mux_ALUSrc(
        .data0_i(RTdata),
        .data1_i(extended_imm),
        .select_i(ALUSrc),
        .data_o(ALUsrc2)
);

// ALU Control
ALU_Ctrl ALU_Control(
        .funct_i(instr[5:0]),
        .ALUOp_i(ALUOp),
        .ALUCtrl_o(ALUCtrl)
);

// ALU
ALU ALU(
        .src1_i(RSdata),
        .src2_i(ALUsrc2),
        .ctrl_i(ALUCtrl),
        .result_o(ALUResult),
        .zero_o(Zero),
        .overflow(Overflow),
        .shamt(instr[10:6])     // Connect the shamt field from instruction
);

// Data Memory
Data_Memory Data_Memory(
	.clk_i(clk_i), 
	.addr_i(ALUResult), 
	.data_i(RTdata), 
	.MemRead_i(MemRead), 
	.MemWrite_i(MemWrite), 
	.data_o(MemData)
);

// Branch Address Calculation
Shift_Left_Two_32 Shift_Left_Two(
        .data_i(extended_imm),
        .data_o(shifted_imm)
);

Adder Branch_Adder(
        .src1_i(pc_add4),
        .src2_i(shifted_imm),
        .sum_o(branch_addr)
);

// Jump Address Calculation
assign jump_addr = {pc_add4[31:28], instr[25:0], 2'b00};

// JR Address
assign jr_addr = RSdata;

// MUX for branch or PC+4
MUX_2to1 #(.size(32)) Mux_PC_Source(
        .data0_i(pc_add4),
        .data1_i(branch_addr),
        .select_i(BranchTaken),
        .data_o(branch_or_pc4)
);

// MUX for Jump
MUX_2to1 #(.size(32)) Mux_Jump(
        .data0_i(branch_or_pc4),
        .data1_i(jump_addr),
        .select_i(Jump),
        .data_o(after_jump)
);

// MUX for JR
MUX_2to1 #(.size(32)) Mux_JR(
        .data0_i(after_jump),
        .data1_i(jr_addr),
        .select_i(ALUCtrl == 4'b1001 && instr[31:26] == 6'b000000),
        .data_o(pc_in)
);

// MUX for Memory to Register
MUX_3to1 #(.size(32)) Mux_MemtoReg(
        .data0_i(ALUResult),
        .data1_i(MemData),
        .data2_i(pc_add4),
        .select_i(MemtoReg),
        .data_o(RDdata)
);

endmodule
