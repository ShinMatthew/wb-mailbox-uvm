interface wb_if (input logic clk_i);
  logic        rst_i;
  logic        cyc_i, stb_i, we_i;
  logic [4:2]  adr_i;
  logic [31:0] dat_i, dat_o;
  logic [3:0]  sel_i;
  logic        ack_o, err_o, irq_o;

  // driver: drives the request, reads the response
  clocking drv_cb @(posedge clk_i);
    default input #1step output #1ns;
    output cyc_i, stb_i, we_i, adr_i, dat_i, sel_i;
    input  dat_o, ack_o, err_o;
  endclocking

  // monitor: watches the wires and rebuilds the item
  clocking mon_cb @(posedge clk_i);
    default input #1step;
    input cyc_i, stb_i, we_i, adr_i, dat_i, sel_i, dat_o, ack_o, err_o, rst_i, irq_o;

  endclocking
endinterface