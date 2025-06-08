/*
 * Student ID: 112550157
 */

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

// Inputs/Outputs
input regwrite_mem;
input regwrite_wb;
input [4:0] idex_regs;
input [4:0] idex_regt;
input [4:0] exmem_regd;
input [4:0] memwb_regd;
output [1:0] forwarda;
output [1:0] forwardb;

reg [1:0] forwarda;
reg [1:0] forwardb;

// Forwarding control
always @(*) begin
    forwarda = 2'b00;
    forwardb = 2'b00;
    if (regwrite_mem && (exmem_regd != 5'b0) && (exmem_regd == idex_regs))
        forwarda = 2'b10;
    else if (regwrite_wb && (memwb_regd != 5'b0) && (memwb_regd == idex_regs))
        forwarda = 2'b01;
    if (regwrite_mem && (exmem_regd != 5'b0) && (exmem_regd == idex_regt))
        forwardb = 2'b10;
    else if (regwrite_wb && (memwb_regd != 5'b0) && (memwb_regd == idex_regt))
        forwardb = 2'b01;
end

endmodule