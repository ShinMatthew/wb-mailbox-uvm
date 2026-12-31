import uvm_pkg::*;
`include "uvm_macros.svh"

class wb_seq_item extends uvm_sequence_item;
  `uvm_object_utils(wb_seq_item)

  // request
  rand bit [4:2]  adr;
  rand bit        we;
  rand bit [31:0]  dat;    //  32-bit write data
  rand bit [3:0]  sel;    //  byte enables
  rand int unsigned idle;   // idle cycles before this transfer

  // response
  logic [31:0] rdata;
  logic        err;

  // 80% legal addresses (0-4), 20% bad ones (5-7)
  constraint c_adr  { adr dist { [0:4] :/ 8, [5:7] :/ 2 }; }

  // 80% 4'hF, 20% spread over everything else
  constraint c_sel  { sel dist { 4'hF :/ 8, [4'h0:4'hE] :/ 2}; }

  // idle is between 0 and 3
  constraint c_idle { idle inside { [0:3] }; }

  function new(string name = "wb_seq_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("%s adr=%0d dat=%h sel=%b idle=%0d rdata=%h err=%b",
                     we ? "WR" : "RD", adr, dat, sel, idle, rdata, err);
  endfunction
endclass