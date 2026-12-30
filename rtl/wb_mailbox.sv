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
logic req, fire, valid_access, rd, wr;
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

logic fifo_full, fifo_empty;
logic       ctrl_en, ctrl_irq_en;
logic [3:0] ctrl_thresh;
logic [31:0] scratch;
logic       overflow, underflow;
logic       fifo_clr;

assign fifo_clr = wr & (adr_i == A_CTRL) & sel_i[0] & dat_i[1];

always_ff @(posedge clk_i) begin
  if (rst_i) begin
    ctrl_en     <= 0;
    ctrl_irq_en <= 0;
    ctrl_thresh <= 4'hF;
    scratch     <= 0;
    overflow    <= 0;
    underflow   <= 0;
  end else begin
    if (wr & (adr_i == A_CTRL) & sel_i[0]) begin
      ctrl_en     <= dat_i[0];
      ctrl_irq_en <= dat_i[2];
      ctrl_thresh <= dat_i[7:4];
    end

    if (wr & (adr_i == A_SCRATCH)) begin
      for (int n = 0; n < 4; n++)
        if (sel_i[n]) scratch[8*n +: 8] <= dat_i[8*n +: 8];
    end

    if (wr & (adr_i == A_TX) & ctrl_en & fifo_full) overflow <= 1;
    else if (wr & (adr_i == A_STATUS) & sel_i[1] & dat_i[8]) overflow <= 0;

    if(rd & (adr_i == A_RX) & ctrl_en & fifo_empty) underflow <= 1;
    else if (wr & (adr_i == A_STATUS) & sel_i[1] & dat_i[9]) underflow <= 0;
  end
end

logic [$clog2(DEPTH+1)-1:0] fifo_count; 
logic [31:0] fifo_dout;

sync_fifo #(.DEPTH(DEPTH), .WIDTH(32)) u_fifo (
  .clk(clk_i), .rst(rst_i), .clr(fifo_clr),
  .push((wr & (adr_i == A_TX) & ctrl_en)), .din(dat_i),
  .pop(rd & (adr_i == A_RX) & ctrl_en),  .dout(fifo_dout),
  .count(fifo_count), .full(fifo_full), .empty(fifo_empty)
);

always_ff @(posedge clk_i) begin
  if (rst_i) begin
    dat_o <= '0;
  end else if (rd) begin
    case (adr_i)
      A_CTRL:    dat_o <= {24'b0, ctrl_thresh, 1'b0, ctrl_irq_en, 1'b0, ctrl_en};
      A_STATUS:  dat_o <= {22'b0, underflow, overflow, 1'b0, fifo_full, fifo_empty, fifo_count};
      A_RX:      dat_o <= (ctrl_en & ~fifo_empty) ? fifo_dout : 32'b0;
      A_SCRATCH: dat_o <= scratch;
      default:   dat_o <= 32'b0;
    endcase
  end
end

assign irq_o = ctrl_irq_en & (fifo_count >= ctrl_thresh);
 
endmodule