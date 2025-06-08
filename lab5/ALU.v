/*
 * Student ID: 112550157
 */

// ID
module ALU(
    src1_i,
	src2_i,
	ctrl_i,
	result_o,
	zero_o
	);

// Input and output declarations
input [31:0] src1_i;
input [31:0] src2_i;
input [3:0] ctrl_i;
output [31:0] result_o;
output zero_o;

reg [31:0] result_o;

// ALU operations based on control signal
always @(*) begin
    case (ctrl_i)
        4'b0000: // ADD
            result_o = src1_i + src2_i;
        4'b0001: // SUB
            result_o = src1_i - src2_i;
        4'b0010: // AND
            result_o = src1_i & src2_i;
        4'b0011: // OR
            result_o = src1_i | src2_i;
        4'b0100: // NOR
            result_o = ~(src1_i | src2_i);
        4'b0101: // SLT (Set Less Than)
            result_o = ($signed(src1_i) < $signed(src2_i)) ? 32'b1 : 32'b0;
        default:
            result_o = 32'b0;
    endcase
end

// Zero flag: asserted when result is zero
assign zero_o = (result_o == 32'b0) ? 1'b1 : 1'b0;

endmodule