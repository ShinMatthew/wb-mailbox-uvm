import uvm_pkg::*;
`include "uvm_macros.svh"

class wb_smoke_seq extends uvm_sequence #(wb_seq_item);
  `uvm_object_utils(wb_smoke_seq)

  function new(string name = "wb_smoke_seq");
    super.new(name);
  endfunction

  virtual task body();
    // write DEADBEEF to SCRATCH
    req = wb_seq_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { adr == 4; we == 1; dat == 32'hDEADBEEF; sel == 4'hF; })
      `uvm_error("SEQ", "randomize failed")
    finish_item(req);

    // 1) read SCRATCH back (same steps; pin only adr and we)
    req = wb_seq_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { adr == 4; we == 0; })
      `uvm_error("SEQ", "randomize failed")
    finish_item(req);

    // 2) if req.rdata is not 32'hDEADBEEF, call `uvm_error
    if (req.rdata !== 32'hDEADBEEF)
      `uvm_error("SEQ", "rdata is not DEADBEEF")
  endtask
endclass