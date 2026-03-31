import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_seq_item extends uvm_sequence_item;

  rand bit        write;      // 1 = write, 0 = read
  rand bit [7:0]  addr;
  rand bit [7:0]  data;

  `uvm_object_utils(apb_axi_seq_item)

  function new(string name="apb_axi_seq_item");
    super.new(name);
  endfunction

endclass