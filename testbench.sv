// --- TESTBENCH.SV ---

// 1. INTERFACE (Must be outside modules)
interface fifo_if (input logic clk);
  logic rst_n;
  logic wr_en, rd_en;
  logic [7:0] data_in;
  logic [7:0] data_out;
  logic full, empty;
endinterface

// 2. TRANSACTION CLASS (Must be complete before the module)
class Transaction;
  rand bit wr_en;
  rand bit rd_en;
  rand bit [7:0] data_in;
  
  constraint c_valid_ops {
    wr_en dist {1 := 70, 0 := 30};
    rd_en dist {1 := 70, 0 := 30};
  }
  
  function void display(string tag);
    $display("[%s] Time=%0t | WR=%b RD=%b Data=%h", tag, $time, wr_en, rd_en, data_in);
  endfunction
endclass // <--- Class ends HERE, before the module

// 3. DRIVER CLASS
class Driver;
  virtual fifo_if vif;
  
  function new(virtual fifo_if vif);
    this.vif = vif;
  endfunction
  
  task drive(Transaction tr);
    @(posedge vif.clk);
    vif.wr_en   <= tr.wr_en;
    vif.rd_en   <= tr.rd_en;
    vif.data_in <= tr.data_in;
  endtask
endclass

// 4. SCOREBOARD CLASS
class Scoreboard;
  bit [7:0] expected_q[$];
  
  function void check_read(bit [7:0] actual_data);
    if (expected_q.size() == 0) begin
      $display("ERROR: Read from empty FIFO! Data=%h", actual_data);
    end else begin
      bit [7:0] expected_data = expected_q.pop_front();
      if (actual_data !== expected_data) begin
        $display("ERROR: Data mismatch! Expected=%h, Actual=%h", expected_data, actual_data);
      end else begin
        $display("PASS: Read matched. Data=%h", actual_data);
      end
    end
  endfunction
  
  function void push_write(bit [7:0] data);
    expected_q.push_back(data);
  endfunction
endclass

// 5. TOP TESTBENCH MODULE
module testbench;
  logic clk = 0;
  always #5 clk = ~clk;
  
  fifo_if _if(clk);
  
  sync_fifo dut (
    .clk(clk), .rst_n(_if.rst_n),
    .wr_en(_if.wr_en), .rd_en(_if.rd_en),
    .data_in(_if.data_in), .data_out(_if.data_out),
    .full(_if.full), .empty(_if.empty)
  );
  
  Driver       drv;
  Scoreboard   sb;
  Transaction  tr;
  
  initial begin
    drv = new(_if);
    sb  = new();
    tr  = new();
    
    _if.rst_n = 0;
    _if.wr_en = 0;
    _if.rd_en = 0;
    _if.data_in = 0;
    
    repeat(2) @(posedge clk);
    _if.rst_n = 1;
    
    $display("--- Starting Test ---");
    repeat(20) begin
      void'(tr.randomize());
      
      drv.drive(tr);
      
      if (tr.wr_en && !_if.full) begin
        sb.push_write(tr.data_in);
      end
      
      @(posedge clk);      
#1; // <--- Wait 1 time unit for hardware to settle
      if (tr.rd_en && !_if.empty) begin
        sb.check_read(_if.data_out);
      end
      
      tr.display("TB");
    end
    
    $display("--- Test Finished ---");
    $finish;
  end
endmodule