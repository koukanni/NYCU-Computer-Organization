/*
 * Student ID: 112550157
 */
module ALU_Ctrl(
        funct_i,
        ALUOp_i,
        ALUCtrl_o
        );
        
// I/O ports 
input      [6-1:0] funct_i;
input      [2-1:0] ALUOp_i;

output     [4-1:0] ALUCtrl_o;  
     
// Internal Signals
reg        [4-1:0] ALUCtrl_o;

// Main function
always @(*) begin
    case(ALUOp_i)
        2'b00: ALUCtrl_o = 4'b0010; // add for lw, sw, addi
        2'b01: ALUCtrl_o = 4'b0110; // sub for beq, bne
        2'b10: begin // R-type
            case(funct_i)
                6'b100010: ALUCtrl_o = 4'b0010; // add
                6'b100000: ALUCtrl_o = 4'b0110; // sub
                6'b100101: ALUCtrl_o = 4'b0000; // AND
                6'b100100: ALUCtrl_o = 4'b0001; // OR
                6'b101010: ALUCtrl_o = 4'b1100; // NOR
                6'b100111: ALUCtrl_o = 4'b0111; // slt
                6'b000000: ALUCtrl_o = 4'b0011; // sll
                6'b000010: ALUCtrl_o = 4'b0100; // srl
                6'b000100: ALUCtrl_o = 4'b0101; // sllv
                6'b000110: ALUCtrl_o = 4'b1000; // srlv
                6'b001000: ALUCtrl_o = 4'b1001; // jr
                default:   ALUCtrl_o = 4'b0000;
            endcase
        end
        default: ALUCtrl_o = 4'b0000;
    endcase
end  

endmodule