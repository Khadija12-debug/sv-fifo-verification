// --- DESIGN.SV ---
module sync_fifo #(
  parameter WIDTH = 8, 
  parameter DEPTH = 4
)(
  input  logic clk, rst_n,
  input  logic wr_en, rd_en,
  input  logic [WIDTH-1:0] data_in,
  output logic [WIDTH-1:0] data_out,
  output logic full, empty
);

  // Memory and pointers
  logic [WIDTH-1:0] mem [0:DEPTH-1];
  logic [$clog2(DEPTH)-1:0] wr_ptr, rd_ptr;
  logic [$clog2(DEPTH):0] count; 

  // Single always_ff block for all logic
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr  <= 0;
      rd_ptr  <= 0;
      count   <= 0;
      // Don't need to reset mem or data_out for simulation
    end else begin
      // Handle Write
      if (wr_en && !full) begin
        mem[wr_ptr] <= data_in;
        wr_ptr      <= (wr_ptr + 1) % DEPTH;
      end
      
      // Handle Read
      if (rd_en && !empty) begin
        data_out <= mem[rd_ptr];
        rd_ptr   <= (rd_ptr + 1) % DEPTH;
      end
      
      // Update count based on Read/Write operations
      if (wr_en && !full && rd_en && !empty) begin
        count <= count; // Read and Write at the same time -> count doesn't change
      end else if (wr_en && !full) begin
        count <= count + 1; // Only Write
      end else if (rd_en && !empty) begin
        count <= count - 1; // Only Read
      end
    end
  end

  // Flags
  assign full  = (count == DEPTH);
  assign empty = (count == 0);

endmodule