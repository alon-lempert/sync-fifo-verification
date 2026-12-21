//------------------------------------------------------------
// File        : tb_top.sv
// Description : Top-level testbench for the class-based
//               verification environment. Instantiates the
//               DUT and interface, generates the clock, runs
//               a fill/drain scenario test (write-biased then
//               read-biased phase), and includes a watchdog
//               timeout.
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

  // Test: fill/drain scenario (write-biased phase, then read-biased phase)
  initial begin
    fifo_env #(WIDTH, DEPTH) env;
    env = new(fif, 40);
    env.start();
    // phase 1: fill
    env.gen.wr_weight = 7;
    env.gen.rd_weight = 3; 
    env.gen.run();
    // phase 2: drain
    env.gen.wr_weight = 3; 
    env.gen.rd_weight = 7; 
    env.gen.run();
    
    env.finish();
    $finish;
  end
  
  // Watchdog: stops the simulation if the test hangs
  initial begin
    #100us;
    $fatal(1, "[TB] Timeout: test did not finish within 100us");
  end
  
endmodule
