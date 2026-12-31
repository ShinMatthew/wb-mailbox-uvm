import uvm_pkg::*;
`include "uvm_macros.svh"

module tb_top;
  logic clk = 0;
  always #5 clk = ~clk;

  wb_if bus (.clk_i(clk));

  wb_mailbox #(.WAIT_STATES(1)) dut (
    .clk_i (clk),
    .rst_i (bus.rst_i),
    .cyc_i (bus.cyc_i),
	.stb_i (bus.stb_i),
	.we_i  (bus.we_i),
	.adr_i (bus.adr_i),
	.dat_i (bus.dat_i),
	.sel_i (bus.sel_i),
	.dat_o (bus.dat_o),
	.ack_o (bus.ack_o),
	.err_o (bus.err_o),
	.irq_o (bus.irq_o)
  );

  // reset for 3 clocks
  initial begin
    bus.rst_i = 1;
    repeat (3) @(posedge clk);
    bus.rst_i <= 0;
  end

  initial begin
    uvm_config_db#(virtual wb_if)::set(null, "*", "vif", bus);
    run_test();
  end
endmodule