/*
 * Student ID: 112550157
 */

// ID
module Shift_Left_Two_32(
  data_i,
  data_o
);

input  [31:0] data_i;
output reg [31:0] data_o;

always @(*) begin
  data_o[31:2] <= data_i[29:0];
  data_o[1:0] <= 2'b0;
end

endmodule
