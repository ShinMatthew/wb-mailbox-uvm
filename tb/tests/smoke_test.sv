import uvm_pkg::*;
`include "uvm_macros.svh"

class smoke_test extends uvm_test;
  `uvm_component_utils(smoke_test)

  wb_agent agent;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // create agent (1 line, like drv and mon)
    agent = wb_agent::type_id::create("agent", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    wb_smoke_seq seq = wb_smoke_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(agent.sqr);
    #20ns;   // let the monitor see the last transfer
    phase.drop_objection(this);
  endtask
endclass