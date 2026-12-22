module wb_mailbox #(
  parameter int DEPTH       = 16,
  parameter int WAIT_STATES = 0     // 0..3
) (
    //in
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        cyc_i,
  input  logic        stb_i,
  input  logic        we_i,
  input  logic [4:2]  adr_i,
  input  logic [31:0] dat_i,
  input  logic [3:0]  sel_i,
  //out
  output logic [31:0] dat_o,
  output logic        ack_o,
  output logic        err_o,
  output logic        irq_o
);
  localparam logic [2:0] A_CTRL = 3'd0, A_STATUS = 3'd1, A_TX = 3'd2,
                         A_RX   = 3'd3, A_SCRATCH = 3'd4;

logic [1:0] wait_cnt;
wire req, fire, valid_access, rd, wr;
assign req = (cyc_i & stb_i & ~ack_o & ~err_o);
assign fire = (req & (WAIT_STATES == wait_cnt));
assign valid_access = (adr_i inside {A_CTRL, A_STATUS, A_SCRATCH})|((adr_i == A_RX) & ~we_i)|((adr_i == A_TX) & we_i);
assign wr = (fire & valid_access & we_i);
assign rd = (fire & valid_access & ~we_i);

always_ff @(posedge clk_i) begin
    if (rst_i) begin
        wait_cnt <= 0;
        ack_o <= 0;
        err_o <= 0;

    end else begin
        wait_cnt <= (req & ~fire) ? wait_cnt + 1 : '0;
        ack_o <= (fire & valid_access);
        err_o <= (fire & ~valid_access);
    end
end





 
endmodule