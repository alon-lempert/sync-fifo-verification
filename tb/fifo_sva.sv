//------------------------------------------------------------
// File        : fifo_sva.sv
// Description : Reset assertions for sync_fifo. Checks that
//               empty=1, full=0 and rd_data=0 during reset
//               and one clock after it. Connected to the DUT
//               with bind in tb_top.sv.
//------------------------------------------------------------

module fifo_sva #(parameter int WIDTH = 8) (
  input  logic             clk,
  input  logic             rst_n,
  input  logic             full,
  input  logic             empty,
  input  logic [WIDTH-1:0] rd_data
);

  // F1: reset values while rst_n is low
  property p_reset;
    @(posedge clk) 
    (!rst_n) |-> (empty && !full && (rd_data == 0));    
  endproperty

  a_reset: assert property(p_reset)
    else $error("[SVA]: Wrong outputs during reset- empty=%h, full=%h, rd_data=%h",
                $sampled(empty), $sampled(full), $sampled(rd_data));
    
  // F1: reset values still hold on the next clock, so requests
  //     during reset had no effect
  property p_after_reset;
    @(posedge clk) 
    (!rst_n) |=> (empty && !full && (rd_data == 0)); 
  endproperty

  a_after_reset: assert property(p_after_reset)
    else $error("[SVA]: Wrong outputs one clock after reset- empty=%b, full=%b, rd_data=%h",
                $sampled(empty), $sampled(full), $sampled(rd_data));
endmodule
