/*
 * Student ID: 112550157
 */

// ID
module MUX_2to1(
  data0_i,
  data1_i,
  select_i,
  data_o
);

input [31:0] data0_i;
input [31:0] data1_i;
input select_i;
output [31:0] data_o;

assign data_o = (select_i == 1'b0) ? data0_i : data1_i;

endmodule
