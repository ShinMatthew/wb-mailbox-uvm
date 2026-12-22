module sync_fifo #(
  parameter int DEPTH = 16, //Depth must be a power of two
  parameter int WIDTH = 32
) (
  input  logic                       clk,
  input  logic                       rst,     // sync, active-high
  input  logic                       clr,     // empty the FIFO (CTRL.clear)
  input  logic                       push,
  input  logic [WIDTH-1:0]           din,
  input  logic                       pop,
  output logic [WIDTH-1:0]           dout,    // = oldest word, always visible
  output logic [$clog2(DEPTH+1)-1:0] count,   // 0..DEPTH, so 5 bits for 16
  output logic                       full,
  output logic                       empty
);

logic [$clog2(DEPTH)-1:0] wr_ptr, rd_ptr;
logic [WIDTH-1:0] FIFO [DEPTH];   

always_ff @(posedge clk) begin
    if (rst) begin
         wr_ptr <= '0;
         rd_ptr <= '0;
         count <= '0;

    end else if (clr) begin
         wr_ptr <= 4'b0000;
         rd_ptr <= 4'b0000;
         count <= 0;

    end else if(push & ~full & ~pop) begin
         FIFO[wr_ptr] <= din;
         wr_ptr <= wr_ptr +1;
         count <= count +1;

    end else if (~push & ~empty & pop) begin
        rd_ptr <= rd_ptr + 1;
        count <= count - 1;

    end else if (push & ~full & pop & ~empty) begin
        FIFO[wr_ptr] <= din;
        wr_ptr <= wr_ptr +1;
        rd_ptr <= rd_ptr + 1;

    end else if (push & full & pop) begin
        rd_ptr <= rd_ptr + 1;
        count <= count - 1;

    end else if (push & empty & pop) begin
        FIFO[wr_ptr] <= din;
        wr_ptr <= wr_ptr +1;
        count <= count + 1;

    end
end


assign full = (count == DEPTH);
assign empty = (count == 0);
assign dout = FIFO[rd_ptr];



endmodule