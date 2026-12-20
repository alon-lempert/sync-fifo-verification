//------------------------------------------------------------
// File        : fifo_transaction.sv
// Description : Transaction class representing one FIFO
//               cycle: randomized stimulus (wr_en, rd_en,
//               wr_data) and observed outputs (rd_data,
//               full, empty).
//               Write-biased constraints to fill the FIFO.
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

  // write-biased stimulus (~70% writes, ~30% reads)
  // so the FIFO fills up and full/overflow are exercised
  constraint c_wr_en_dist {
    wr_en dist {1 := 7, 0 := 3};
  }
  constraint c_rd_en_dist {
    rd_en dist {1 := 3, 0 := 7};
  }
  
  function void display(string tag = "");
    $display("[%0t][%s] : wr_en=%0b, rd_en=%0b, wr_data=%0h | rd_data=%0h, full=%0b, empty=%0b",
             $time, tag, wr_en, rd_en, wr_data, rd_data, full, empty);
  endfunction
endclass
