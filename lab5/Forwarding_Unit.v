/*
 * Student ID: 112550157
 */

// ID
module Forwarding_Unit(
  regwrite_mem,
  regwrite_wb,
  idex_regs,
  idex_regt,
  exmem_regd,
  memwb_regd,
  forwarda,
  forwardb
);

// Input/Output declarations
input regwrite_mem;       // EX/MEM.RegWrite
input regwrite_wb;        // MEM/WB.RegWrite
input [4:0] idex_regs;    // ID/EX.RegisterRs
input [4:0] idex_regt;    // ID/EX.RegisterRt
input [4:0] exmem_regd;   // EX/MEM.RegisterRd
input [4:0] memwb_regd;   // MEM/WB.RegisterRd
output [1:0] forwarda;    // Forward control for ALU input A
output [1:0] forwardb;    // Forward control for ALU input B

reg [1:0] forwarda;
reg [1:0] forwardb;

// Forwarding logic
always @(*) begin
    // Default: no forwarding
    forwarda = 2'b00;
    forwardb = 2'b00;
    
    // ForwardA logic
    // EX hazard: forward from EX/MEM stage
    if (regwrite_mem && (exmem_regd != 5'b0) && (exmem_regd == idex_regs)) begin
        forwarda = 2'b10;
    end
    // MEM hazard: forward from MEM/WB stage (only if no EX hazard)
    else if (regwrite_wb && (memwb_regd != 5'b0) && (memwb_regd == idex_regs)) begin
        forwarda = 2'b01;
    end
    
    // ForwardB logic
    // EX hazard: forward from EX/MEM stage
    if (regwrite_mem && (exmem_regd != 5'b0) && (exmem_regd == idex_regt)) begin
        forwardb = 2'b10;
    end
    // MEM hazard: forward from MEM/WB stage (only if no EX hazard)
    else if (regwrite_wb && (memwb_regd != 5'b0) && (memwb_regd == idex_regt)) begin
        forwardb = 2'b01;
    end
end

endmodule