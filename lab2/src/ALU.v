/*
 * Student ID: 112550157
 */

`timescale 1ns/1ps
`include "ALU_1bit.v"

module ALU (
	input                   rst_n,         // negative reset            (input)
	input	     [32-1:0]	src1,          // 32 bits source 1          (input)
	input	     [32-1:0]	src2,          // 32 bits source 2          (input)
	input 	     [4-1:0] 	ALU_control,   // 4 bits ALU control input  (input)
	output reg   [32-1:0]	result,        // 32 bits result            (output)
	output reg              zero,          // 1 bit when the output is 0, zero must be set (output)
	output reg              cout,          // 1 bit carry out           (output)
	output reg              overflow       // 1 bit overflow            (output)
);

wire [31:0] carry;
wire [31:0] w_result;
wire set;
wire Ainvert, Binvert;
wire [1:0] operation;

assign Ainvert = ALU_control[3];
assign Binvert = ALU_control[2];
assign operation = ALU_control[1:0];

// signed set on less than: for slt
wire src1_sign = src1[31];
wire src2_sign = src2[31];
wire [31:0] sub_result = src1 - src2;
assign set = (src1_sign != src2_sign) ? src1_sign : sub_result[31];

ALU_1bit alu0 (
  .src1(src1[0]),
  .src2(src2[0]),
  .less((ALU_control == 4'b0111) ? set : 1'b0),
  .Ainvert(Ainvert),
  .Binvert(Binvert),
  .cin(Binvert),
  .operation(operation),
  .result(w_result[0]),
  .cout(carry[0])
);

genvar i;
generate
  for (i = 1; i < 31; i = i + 1) begin: alu_block
    ALU_1bit alu (
      .src1(src1[i]),
      .src2(src2[i]),
      .less(1'b0),
      .Ainvert(Ainvert),
      .Binvert(Binvert),
      .cin(carry[i - 1]),
      .operation(operation),
      .result(w_result[i]),
      .cout(carry[i])
    );
  end
endgenerate

ALU_1bit alu31 (
  .src1(src1[31]),
  .src2(src2[31]),
  .less(1'b0),
  .Ainvert(Ainvert),
  .Binvert(Binvert),
  .cin(carry[30]),
  .operation(operation),
  .result(w_result[31]),
  .cout(carry[31])
);

always @(negedge rst_n or w_result) begin
  if (rst_n == 1'b0) begin
    result <= 32'b0;
    zero <= 1'b0;
    cout <= 1'b0;
    overflow <= 1'b0;
  end else begin
    result <= w_result;
    if (ALU_control == 4'b0111) begin
      zero <= ~w_result[0];
    end else begin
      zero <= (w_result == 32'b0) ? 1'b1 : 1'b0;
    end
    if (ALU_control == 4'b0010 || ALU_control == 4'b0110) begin
      cout <= carry[31];
      overflow <= carry[30] ^ carry[31];
    end else begin
      cout <= 1'b0;
      overflow <= 1'b0;
    end
  end
end

endmodule
