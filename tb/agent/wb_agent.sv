import uvm_pkg::*;
`include "uvm_macros.svh"

class wb_agent extends uvm_agent;
  `uvm_component_utils(wb_agent)

  uvm_sequencer #(wb_seq_item) sqr;
  wb_driver  drv;
  wb_monitor mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sqr = uvm_sequencer#(wb_seq_item)::type_id::create("sqr", this);
    drv = wb_driver::type_id::create("drv", this);
    mon = wb_monitor::type_id::create("mon", this);

  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction
endclass