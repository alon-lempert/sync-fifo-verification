//------------------------------------------------------------
// File        : fifo_monitor.sv
// Description : Passive monitor class. Every clock cycle,
//               samples all interface signals into a new
//               transaction, collects functional coverage,
//               and sends the transaction to the scoreboard.
//------------------------------------------------------------

class fifo_monitor #(parameter int WIDTH = 8);
  mailbox #(fifo_transaction #(WIDTH)) mbx;
  virtual fifo_if #(WIDTH)             vif;

  covergroup cg_fifo with function sample(bit empty, bit full, bit wr_en, bit rd_en);
    // F3 , F4: flag transitions
    cp_empty_tr : coverpoint empty { bins rise = (0 => 1); bins fall = (1 => 0); }
    cp_full_tr  : coverpoint full  { bins rise = (0 => 1); bins fall = (1 => 0); }

    // single-bin points used for the crosses
    cp_empty_on : coverpoint empty { bins on = {1}; }
    cp_full_on  : coverpoint full  { bins on = {1}; }
    cp_wr_on    : coverpoint wr_en { bins on = {1}; }
    cp_rd_on    : coverpoint rd_en { bins on = {1}; }

    // F5: write while full (overflow attempt)
    x_overflow  : cross cp_wr_on, cp_full_on;
    // F6: read while empty (underflow attempt)
    x_underflow : cross cp_rd_on, cp_empty_on;
  endgroup

  function new(mailbox #(fifo_transaction #(WIDTH)) mbx,
               virtual fifo_if #(WIDTH) vif);
    this.mbx = mbx;
    this.vif = vif;
    cg_fifo  = new();
  endfunction

  task run();
    fifo_transaction #(WIDTH) trn;
    forever begin
      @(posedge vif.clk);
      trn = new();              // new object for every sample
      trn.wr_en   = vif.wr_en;
      trn.rd_en   = vif.rd_en;
      trn.wr_data = vif.wr_data;
      trn.rd_data = vif.rd_data;
      trn.full    = vif.full;
      trn.empty   = vif.empty;
      trn.rst_n   = vif.rst_n;
      cg_fifo.sample(trn.empty, trn.full, trn.wr_en, trn.rd_en);
      trn.display("MON");
      mbx.put(trn);             // sends to scoreboard
    end
  endtask
endclass
