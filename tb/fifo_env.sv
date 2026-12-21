//------------------------------------------------------------
// File        : fifo_env.sv
// Description : Environment class. Builds the generator,
//               driver, monitor and scoreboard and connects
//               them through mailboxes. start() applies reset
//               and launches driver, monitor and scoreboard;
//               the test drives the generator in phases;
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
  
  task start();  
    drv.reset();
    fork
      drv.run();
      mon.run();
      scb.run();
    join_none    
  endtask
  
  task finish();
    wait (drv.num_driven == gen.num_generated);
    repeat (2) @(negedge vif.clk);
    scb.report();
    $display("Coverage = %0.2f%%", mon.cg_fifo.get_coverage());
  endtask    
  
endclass
