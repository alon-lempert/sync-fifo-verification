//------------------------------------------------------------
// File        : fifo_env.sv
// Description : Environment class. Builds the generator,
//               driver, monitor and scoreboard and connects
//               them through mailboxes. start() launches the
//               monitor and scoreboard, applies reset, then
//               launches the driver; the test generates
//               traffic with wr_rd_operation() and applies
//               reset with the reset_*() tasks;
//               finish() waits for all transactions and
//               prints the scoreboard result and coverage.
//------------------------------------------------------------

class fifo_env #(parameter int WIDTH = 8, parameter int DEPTH = 16);
  mailbox #(fifo_transaction #(WIDTH)) gen2drv;
  mailbox #(fifo_transaction #(WIDTH)) mon2scb;
  fifo_generator  #(WIDTH) gen;
  fifo_driver     #(WIDTH) drv;
  fifo_monitor    #(WIDTH) mon;
  fifo_scoreboard #(WIDTH, DEPTH) scb;
  virtual fifo_if #(WIDTH) vif;
  int num_trans; 

  function new(virtual fifo_if #(WIDTH) vif, int num_trans = 40);    
    this.num_trans = num_trans;
    this.vif       = vif;

    // mailboxes
    gen2drv = new();
    mon2scb = new();

    // create components and connection
    gen = new(gen2drv, num_trans);
    drv = new(gen2drv, vif);
    mon = new(mon2scb, vif);
    scb = new(mon2scb);
  endfunction 

  // Launch monitor and scoreboard, apply reset, then launch the driver
  task start();  
    fork
      mon.run();
      scb.run();
    join_none
    drv.reset();
    fork
      drv.run();
    join_none    
  endtask

  // Wait until all transactions are driven and sampled, then print results
  task finish();
    wait (drv.num_driven == gen.num_generated);
    repeat (2) @(negedge vif.clk);
    scb.report();
    $display("Coverage = %0.2f%%", mon.cg_fifo.get_coverage());
    $display("Reset coverage = %0.2f%%", mon.cg_reset.get_coverage());
  endtask    

  // Wait until all transactions are driven and sampled, then apply reset
  task reset_after_driver_done();
    wait (drv.num_driven == gen.num_generated);
    repeat (2) @(negedge vif.clk);
    drv.reset();
  endtask

  // Apply reset while transactions are still being driven
  task reset_during_traffic();
    repeat (4) @(negedge vif.clk);
    drv.reset();    
  endtask

  // Generate num_trans transactions with the given write/read weights (0-10)
  task wr_rd_operation (int num_trans, int wr_weight, int rd_weight);
    gen.num_trans = num_trans;
    gen.wr_weight = wr_weight;
    gen.rd_weight = rd_weight;
    gen.run();    
  endtask

endclass
