//------------------------------------------------------------
// File        : fifo_generator.sv
// Description : Generator class. Creates randomized
//               transactions and sends them to the driver
//               through a mailbox. Weight knobs set by the
//               test control the write/read bias.
//------------------------------------------------------------

class fifo_generator #(parameter int WIDTH = 8);
  mailbox #(fifo_transaction #(WIDTH)) mbx;
  int num_trans;
  int wr_weight = 7; 
  int rd_weight = 3;
  int num_generated = 0;    // total over all run() calls

  // constructor: receives the shared mailbox from outside
  function new(mailbox #(fifo_transaction #(WIDTH)) mbx, int num_trans = 10);
    this.mbx       = mbx;
    this.num_trans = num_trans;
  endfunction

  task run();
    fifo_transaction #(WIDTH) trn;
    // sanity check on knobs
    if (wr_weight < 0 || wr_weight > 10 || rd_weight < 0 || rd_weight > 10)
      $fatal(1, "[GEN] Illegal weights: wr=%0d rd=%0d (must be 0-10)", wr_weight, rd_weight);

    for (int i = 0; i < num_trans; i++) begin
      trn = new();
      trn.wr_weight = wr_weight;
      trn.rd_weight = rd_weight;
      if (!trn.randomize()) $fatal(1, "Randomization failed");
      trn.display("GEN");
      mbx.put(trn);
      num_generated++;
    end
  endtask
endclass
