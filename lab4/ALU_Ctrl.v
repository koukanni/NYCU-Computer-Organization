/*
 * Student ID: 112550157
 */

// ALU Control Module
module ALU_Ctrl(
  funct_i,
  ALUOp_i,
  ALUCtrl_o
);

// I/O ports 
input      [5:0] funct_i;   // function code
input      [1:0] ALUOp_i;   // ALU operation type
output     [3:0] ALUCtrl_o; // ALU control output

reg        [3:0] ALUCtrl_o;

always @(*) begin
  ALUCtrl_o = 4'b1111; // default

  case (ALUOp_i)    2'b10: begin // R-type
      case (funct_i)
        6'b100010: ALUCtrl_o = 4'b0000; // add
        6'b100000: ALUCtrl_o = 4'b0001; // sub
        6'b100101: ALUCtrl_o = 4'b0010; // AND
        6'b100100: ALUCtrl_o = 4'b0011; // OR
        6'b101010: ALUCtrl_o = 4'b0100; // NOR
        6'b100111: ALUCtrl_o = 4'b0101; // slt
        default:    ALUCtrl_o = 4'b1111;
      endcase
    end
    2'b00: ALUCtrl_o = 4'b0000; // add (lw, sw, addi)
    2'b01: ALUCtrl_o = 4'b0001; // sub (beq)
    default: ALUCtrl_o = 4'b1111;
  endcase
end

endmodule
