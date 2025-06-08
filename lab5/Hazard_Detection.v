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
input [31:0] instr_i;       // Current instruction from IF/ID
input [4:0] idex_regt;      // ID/EX.RegisterRt
input branch;               // Branch taken signal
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

// Extract fields from instruction
wire [4:0] rs = instr_i[25:21];
wire [4:0] rt = instr_i[20:16];

always @(*) begin
    // Default: no stall, no flush
    pcwrite = 1'b1;
    ifid_write = 1'b1;
    ifid_flush = 1'b0;
    idex_flush = 1'b0;
    exmem_flush = 1'b0;
    
    // Load-use hazard detection has priority over branch hazard
    if (memread && idex_regt != 5'b0 && 
        ((idex_regt == rs) || (idex_regt == rt))) begin
        // Stall the pipeline for load-use hazard
        pcwrite = 1'b0;      // Don't update PC
        ifid_write = 1'b0;   // Don't update IF/ID
        idex_flush = 1'b1;   // Insert bubble in ID/EX
    end
    // Branch hazard: flush the instruction fetched after the branch
    else if (branch) begin
        ifid_flush = 1'b1;   // Flush IF/ID (wrong path instruction)
        // Don't flush ID/EX - let the branch instruction complete
    end
end

endmodule