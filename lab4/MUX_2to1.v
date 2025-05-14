/*
 * Student ID: 112550157
 */

// ID
module MUX_2to1 #(
  parameter size = 32
)(
  data0_i,
  data1_i,
  select_i,
  data_o
);

input  [size-1:0] data0_i;
input  [size-1:0] data1_i;
input             select_i;
output reg [size-1:0] data_o;

always @(*) begin
  data_o = (select_i) ? data1_i : data0_i;
end

endmodule

