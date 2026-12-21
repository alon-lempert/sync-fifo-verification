//------------------------------------------------------------
// File        : fifo_env.sv
// Description : Environment class. Builds the generator,
//               driver, monitor and scoreboard, connects them
//               through mailboxes, and runs them in parallel.
//               Prints the scoreboard result and functional
//               coverage at the end of the test.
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
  
  task run();  
    drv.reset();
    fork
      gen.run();
      drv.run();
      mon.run();
      scb.run();
    join_none    
    
    wait (drv.num_driven == num_trans);
    repeat (2) @(negedge vif.clk);
    scb.report();
    $display("Coverage = %0.2f%%", mon.cg_fifo.get_coverage());
  endtask  
  
endclass
