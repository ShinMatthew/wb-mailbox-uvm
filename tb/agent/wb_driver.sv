import uvm_pkg::*;
`include "uvm_macros.svh"

class wb_driver extends uvm_driver #(wb_seq_item);
  `uvm_component_utils(wb_driver)

  virtual wb_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual wb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "wb_driver: no virtual interface in config_db")
  endfunction

  virtual task run_phase(uvm_phase phase);
    vif.drv_cb.cyc_i <= 0;
    vif.drv_cb.stb_i <= 0;
    do @(vif.drv_cb); while (vif.rst_i !== 0);   // wait out reset

    forever begin
      seq_item_port.get_next_item(req);
      drive_item(req);
      seq_item_port.item_done();
    end
  endtask

  task drive_item(wb_seq_item item);
    repeat (item.idle) @(vif.drv_cb);

    // request
    vif.drv_cb.cyc_i <= 1;
    vif.drv_cb.stb_i <= 1;
    vif.drv_cb.adr_i <= item.adr;

    // 1) drive we, dat and sel (3 lines)
    vif.drv_cb.we_i <= item.we;
    vif.drv_cb.dat_i <= item.dat;
    vif.drv_cb.sel_i <= item.sel;


    // 2) wait for a response
    do @(vif.drv_cb); while (!(vif.drv_cb.ack_o || vif.drv_cb.err_o));

    // 3) save the response into the item
    item.rdata = vif.drv_cb.dat_o;
    item.err   = vif.drv_cb.err_o;

    // let go of the bus
    vif.drv_cb.cyc_i <= 0;
    vif.drv_cb.stb_i <= 0;
  endtask
endclass