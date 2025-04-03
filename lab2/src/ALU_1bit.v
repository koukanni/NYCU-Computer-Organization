/*
 * Student ID: 112550157
 */

`timescale 1ns/1ps
`include "MUX_2to1.v"
`include "MUX_4to1.v"

module ALU_1bit (
	input				src1,       //1 bit source 1  (input)
	input				src2,       //1 bit source 2  (input)
	input				less,       //1 bit less      (input)
	input 				Ainvert,    //1 bit A_invert  (input)
	input				Binvert,    //1 bit B_invert  (input)
	input 				cin,        //1 bit carry in  (input)
	input 	    [2-1:0] operation,  //2 bit operation (input)
	output reg          result,     //1 bit result    (output)
	output reg          cout        //1 bit carry out (output)
);

wire A, B;

MUX_2to1 muxA (
  .src1(src1),
  .src2(~src1),
  .select(Ainvert),
  .result(A)
);
MUX_2to1 muxB (
  .src1(src2),
  .src2(~src2),
  .select(Binvert),
  .result(B)
);

wire and_result, or_result, sum_result;
wire mux_result;

assign and_result = A & B;
assign or_result = A | B;
assign sum_result = cin ^ A ^ B;

MUX_4to1 muxResult (
  .src1(and_result),
  .src2(or_result),
  .src3(sum_result),
  .src4(less),
  .select(operation),
  .result(mux_result)
);

always @(*) begin
  result = mux_result;
  cout = (A & B) | (cin & B) | (cin & A);
end

endmodule
