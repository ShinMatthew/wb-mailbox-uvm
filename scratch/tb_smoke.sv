`timescale 1ns/1ps
module tb_smoke;
  logic clk = 0, rst = 1;
  logic cyc = 0, stb = 0, we = 0;
  logic [4:2] adr = '0;  logic [3:0] sel = '0;
  logic [31:0] wdat = '0, rdat;
  logic ack, err, irq;
  always #5 clk = ~clk;

  wb_mailbox #(.WAIT_STATES(1)) dut (
    .clk_i(clk), .rst_i(rst), .cyc_i(cyc), .stb_i(stb), .we_i(we), .adr_i(adr),
    .dat_i(wdat), .sel_i(sel), .dat_o(rdat), .ack_o(ack), .err_o(err), .irq_o(irq));

  // one write: raise cyc/stb, hold until ack or err, then let go
  task automatic wb_write(input logic [2:0] a, input logic [31:0] d);
    @(posedge clk);
    cyc <= 1; stb <= 1; we <= 1; adr <= a; wdat <= d; sel <= 4'hF;
    do @(posedge clk); while (!(ack || err));
    cyc <= 0; stb <= 0; we <= 0;
  endtask

  // one read: same, but returns dat_o from the ack cycle
  task automatic wb_read(input logic [2:0] a, output logic [31:0] d);
    @(posedge clk);
    cyc <= 1; stb <= 1; we <= 0; adr <= a; sel <= 4'hF;
    do @(posedge clk); while (!(ack || err));
    d = rdat;
    cyc <= 0; stb <= 0;
  endtask

  logic [31:0] r;
  initial begin
    repeat (3) @(posedge clk);
    rst <= 0;

    wb_write(0, 32'h1);  //enable the mailbox
    wb_write(2, 32'h11); // push 32'h11, 32'h22, and 32'h33
    wb_write(2, 32'h22);   
    wb_write(2, 32'h33);
    wb_read(1, r); // read the status register
    $display("STATUS = %h  (count = %0d)", r, r[4:0]);  
    wb_read(3, r); // pop the next 3 values and check if its 32'h11
    if (r !== 32'h11) $display("FAIL: got %h, expected 11", r);
    else              $display("PASS: got %h", r);

    wb_read(3, r); // pop the next 3 values and check if its 32'h22
    if (r !== 32'h22) $display("FAIL: got %h, expected 22", r);
    else              $display("PASS: got %h", r);

    wb_read(3, r); // pop the next 3 values and check if its 32'h33
    if (r !== 32'h33) $display("FAIL: got %h, expected 33", r);
    else              $display("PASS: got %h", r);

    $finish;
  end
endmodule