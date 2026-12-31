import uvm_pkg::*;
`include "uvm_macros.svh"

class wb_monitor extends uvm_monitor;
  `uvm_component_utils(wb_monitor)

  virtual wb_if vif;
  uvm_analysis_port #(wb_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual wb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "wb_monitor: no virtual interface in config_db")
  endfunction

  virtual task run_phase(uvm_phase phase);
    wb_seq_item item;
    forever begin
      @(vif.mon_cb);

      // 1) is a transfer finishing on this clock?
      if (vif.mon_cb.cyc_i && vif.mon_cb.stb_i && (vif.mon_cb.ack_o || vif.mon_cb.err_o)) begin
        item = wb_seq_item::type_id::create("item");   // a fresh item each time

        // 2) copy adr, we, dat, sel, rdata and err

        item.adr = vif.mon_cb.adr_i;
        item.we = vif.mon_cb.we_i;
        item.dat = vif.mon_cb.dat_i;
        item.sel = vif.mon_cb.sel_i;
        item.rdata = vif.mon_cb.dat_o;
        item.err = vif.mon_cb.err_o;


        `uvm_info("MON", item.convert2string(), UVM_MEDIUM)
        ap.write(item);
      end
    end
  endtask
endclass