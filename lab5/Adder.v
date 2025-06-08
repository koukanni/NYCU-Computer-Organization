/*
 * Student ID: 112550157
 */

// ID
module Adder(
  src1_i,
	src2_i,
	sum_o
);

input  [32-1:0]  src1_i;
input  [32-1:0]  src2_i;
output [32-1:0]  sum_o;

wire   [32-1:0]  sum_o;

assign sum_o = src1_i + src2_i;

endmodule