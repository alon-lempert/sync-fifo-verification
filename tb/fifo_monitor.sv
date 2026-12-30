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

  covergroup cg_fifo with function sample(bit rst_n, bit empty, bit full, bit wr_en, bit rd_en);
    // F3 , F4: flag transitions
    cp_empty_tr : coverpoint empty { bins rise = (0 => 1); bins fall = (1 => 0); }
    cp_full_tr  : coverpoint full  { bins rise = (0 => 1); bins fall = (1 => 0); }

    // single-bin points used for the crosses
    cp_empty_on : coverpoint empty { bins on  = {1}; }
    cp_full_on  : coverpoint full  { bins on  = {1}; }
    cp_wr_on    : coverpoint wr_en { bins on  = {1}; }
    cp_rd_on    : coverpoint rd_en { bins on  = {1}; }
    cp_rstn_on  : coverpoint rst_n { bins on  = {1}; }

    // F5: write while full, not during reset (overflow attempt)
    x_overflow  : cross cp_wr_on, cp_full_on, cp_rstn_on;
    // F6: read while empty, not during reset (underflow attempt)
    x_underflow : cross cp_rd_on, cp_empty_on, cp_rstn_on;
  endgroup

  // F1: FIFO state and traffic just before reset is asserted
  covergroup cg_reset with function sample(bit empty, bit full, bit wr_en, bit rd_en);
    // counted only without a request, otherwise the state is not up to date
    cp_state : coverpoint {full, empty} iff (!(wr_en || rd_en)) {
      bins empty_st   = {2'b01};
      bins partial_st = {2'b00};
      bins full_st    = {2'b10};
    }
    cp_traffic : coverpoint (wr_en || rd_en) { bins active = {1}; }
  endgroup

  function new(mailbox #(fifo_transaction #(WIDTH)) mbx,
               virtual fifo_if #(WIDTH) vif);
    this.mbx = mbx;
    this.vif = vif;
    cg_fifo  = new();
    cg_reset = new();
  endfunction

  task run();
    fifo_transaction #(WIDTH) trn;
    fifo_transaction #(WIDTH) prev;   // previous sample, null at start
    forever begin
      @(posedge vif.clk);
      trn = new();                    // new object for every sample
      trn.wr_en   = vif.wr_en;
      trn.rd_en   = vif.rd_en;
      trn.wr_data = vif.wr_data;
      trn.rd_data = vif.rd_data;
      trn.full    = vif.full;
      trn.empty   = vif.empty;
      trn.rst_n   = vif.rst_n;
      // reset was just asserted: sample the state before it
      if (prev != null && prev.rst_n && !trn.rst_n)
        cg_reset.sample(prev.empty, prev.full, prev.wr_en, prev.rd_en);
      cg_fifo.sample(trn.rst_n, trn.empty, trn.full, trn.wr_en, trn.rd_en);
      trn.display("MON");
      mbx.put(trn);                    // sends to scoreboard
      prev = trn;
    end
  endtask
endclass
