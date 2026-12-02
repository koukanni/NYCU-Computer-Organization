/*
 * Student ID: 112550157
 */

// ID
module Hazard_Detection(
    memread,
    instr_i,
    idex_regt,
    branch,
    pcwrite,
    ifid_write,
    ifid_flush,
    idex_flush,
    exmem_flush
);

// Input/Output declarations
input memread;              // ID/EX.MemRead
input [31:0] instr_i;       // IF/ID instruction
input [4:0] idex_regt;      // ID/EX.RegisterRt
input branch;               // Branch signal
output pcwrite;             // PC write enable
output ifid_write;          // IF/ID write enable
output ifid_flush;          // IF/ID flush
output idex_flush;          // ID/EX flush
output exmem_flush;         // EX/MEM flush

reg pcwrite;
reg ifid_write;
reg ifid_flush;
reg idex_flush;
reg exmem_flush;

// Register fields
wire [4:0] rs = instr_i[25:21];
wire [4:0] rt = instr_i[20:16];

always @(*) begin
    // Default: no hazard
    pcwrite = 1'b1;
    ifid_write = 1'b1;
    ifid_flush = 1'b0;
    idex_flush = 1'b0;
    exmem_flush = 1'b0;
    
    // Branch taken in EX: load target, squash IF/ID and ID/EX
    if (branch) begin
        ifid_flush = 1'b1;
        idex_flush = 1'b1;
    end
    // Load-use hazard
    else if (memread && idex_regt != 5'b0 &&
        ((idex_regt == rs) || (idex_regt == rt))) begin
        pcwrite = 1'b0;
        ifid_write = 1'b0;
        idex_flush = 1'b1;
    end
end

endmodule