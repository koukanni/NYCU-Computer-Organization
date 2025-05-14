/*
 * Student ID: 112550157
 */
module ALU(
	src1_i,
	src2_i,
	ctrl_i,
	result_o,
	zero_o,
	overflow,
	shamt 
	);
     
// I/O ports
input  [32-1:0]  src1_i;
input  [32-1:0]	 src2_i;
input  [4-1:0]   ctrl_i;
input  [5-1:0]   shamt;    // 5-bit shift amount from instruction

output [32-1:0]	 result_o;
output           zero_o;
output           overflow;

// Internal signals
reg    [32-1:0]  result_o;
reg              zero_o;
reg              overflow;

// Main function
always @(*) begin
    // Default initialization
    overflow = 0;
    
    case(ctrl_i)
        4'b0000: result_o = src1_i & src2_i;             // AND
        4'b0001: result_o = src1_i | src2_i;             // OR
        4'b0010: begin                                    // ADD
            result_o = $signed(src1_i) + $signed(src2_i);
            overflow = (src1_i[31] == src2_i[31]) && (result_o[31] != src1_i[31]);
        end
        4'b0110: begin                                    // SUB
            result_o = $signed(src1_i) - $signed(src2_i);
            overflow = (src1_i[31] != src2_i[31]) && (result_o[31] != src1_i[31]);
        end
        4'b0111: result_o = ($signed(src1_i) < $signed(src2_i)) ? 32'd1 : 32'd0; // SLT
        4'b1100: result_o = ~(src1_i | src2_i);          // NOR
        
        4'b0011: result_o = src2_i << shamt;             // SLL - use shamt field
        4'b0100: result_o = src2_i >> shamt;             // SRL - use shamt field
        
        4'b0101: result_o = src2_i << src1_i[4:0];       // SLLV
        4'b1000: result_o = src2_i >> src1_i[4:0];       // SRLV
        4'b1001: result_o = src1_i;                      // JR
        default: result_o = 32'd0;
    endcase
    
    zero_o = (result_o == 32'd0) ? 1'b1 : 1'b0;
end

endmodule