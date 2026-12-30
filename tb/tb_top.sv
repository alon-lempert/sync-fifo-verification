//------------------------------------------------------------
// File        : tb_top.sv
// Description : Top-level testbench for the class-based
//               verification environment. Instantiates the
//               DUT and interface, binds the assertions,
//               generates the clock, runs reset scenarios
//               (partial, empty, full, during traffic) and a
//               fill/drain scenario, and includes a watchdog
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
`include "fifo_sva.sv"

// Attach the reset assertions to the DUT
bind sync_fifo fifo_sva #(.WIDTH(WIDTH)) u_fifo_sva (.*);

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

  // Test: reset scenarios and 
  //       fill/drain scenario (write-biased phase, then read-biased phase)
  initial begin
    fifo_env #(WIDTH, DEPTH) env;
    env = new(fif, 40);
    env.start();
    // reset when partially full:
    //   3 writes
    env.wr_rd_operation(3, 10, 0);   
    //   1 read
    env.wr_rd_operation(1, 0, 10);
    env.reset_after_driver_done(); // reset

    // reset when empty:
    env.wr_rd_operation(DEPTH, 10, 0);
    env.wr_rd_operation(DEPTH, 0, 10);
    env.reset_after_driver_done(); // reset
    // reset when full:
    env.wr_rd_operation(DEPTH, 10, 0);
    env.reset_after_driver_done(); // reset

    // reset during write/read traffic
    env.wr_rd_operation(10, 10, 10);
    env.reset_during_traffic();

    // fill/drain scenarios (write-biased phase, then read-biased phase)
    //  phase 1: fill
    env.wr_rd_operation(40, 7, 3);
    //  phase 2: drain
    env.wr_rd_operation(40, 3, 7);

    env.finish();
    $finish;
  end

  // Watchdog: kill the simulation if the test hangs
  initial begin
    #100us;
    $fatal(1, "[TB] Timeout: test did not finish within 100us");
  end

endmodule
