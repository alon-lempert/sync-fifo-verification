//------------------------------------------------------------
// File        : tb_top.sv
// Description : Top-level testbench for the class-based
//               verification environment. Instantiates the
//               DUT and interface, generates the clock, and
//               runs randomized transactions.
//------------------------------------------------------------

`timescale 1ns/1ps
`include "fifo_if.sv"
`include "fifo_transaction.sv" 
`include "fifo_generator.sv"
`include "fifo_driver.sv"
`include "fifo_monitor.sv"
`include "fifo_scoreboard.sv"
`include "fifo_env.sv"

module tb;
  localparam int WIDTH = 8;
  localparam int DEPTH = 4;
  logic clk;

  // Interface instance
  fifo_if #(.WIDTH(WIDTH)) fif (.clk(clk));

  // DUT instance
  sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (
    .clk     (clk),
    .rst_n   (fif.rst_n),
    .wr_en   (fif.wr_en),
    .wr_data (fif.wr_data),
    .rd_en   (fif.rd_en),
    .rd_data (fif.rd_data),
    .full    (fif.full),
    .empty   (fif.empty)
  );
  
  // Clock generation: 100 MHz (10 ns period)
  initial clk=0;
  always #5 clk = ~clk;
  
  // Waveform dump
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end

  // Test: random write-biased traffic
  initial begin
    fifo_env #(WIDTH, DEPTH) env;
    env = new(fif, 40);
    env.gen.wr_weight = 3;
    env.gen.rd_weight = 7;
    env.run();
    $finish;
  end
  
endmodule
