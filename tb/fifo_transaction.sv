//------------------------------------------------------------
// File        : fifo_transaction.sv
// Description : Transaction class representing one FIFO
//               cycle: randomized stimulus (wr_en, rd_en,
//               wr_data) and observed outputs (rd_data,
//               full, empty). wr_en/rd_en distributions are
//               controlled by weight knobs (wr_weight,
//               rd_weight, 0-10).
//------------------------------------------------------------

class fifo_transaction #(parameter int WIDTH = 8);
  // stimulus (randomized)
  rand bit             wr_en;
  rand bit             rd_en;
  rand bit [WIDTH-1:0] wr_data;
  // observed (sampled from DUT)
  logic [WIDTH-1:0]    rd_data;
  logic                full;
  logic                empty;
  int                  wr_weight = 7;
  int                  rd_weight = 3;

  // constraints by defined weight
  constraint c_wr_en_dist {
    wr_en dist {1 := wr_weight, 0 := 10 - wr_weight};
  }
  constraint c_rd_en_dist {
    rd_en dist {1 := rd_weight, 0 := 10 - rd_weight};
  }
  
  function void display(string tag = "");
    $display("[%0t][%s] : wr_en=%0b, rd_en=%0b, wr_data=%0h | rd_data=%0h, full=%0b, empty=%0b",
             $time, tag, wr_en, rd_en, wr_data, rd_data, full, empty);
  endfunction
endclass
