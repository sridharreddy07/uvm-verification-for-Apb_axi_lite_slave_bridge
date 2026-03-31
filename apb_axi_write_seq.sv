import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_write_seq extends uvm_sequence #(apb_axi_seq_item);

  `uvm_object_utils(apb_axi_write_seq)

  function new(string name="apb_axi_write_seq");
    super.new(name);
  endfunction

  task body();
    apb_axi_seq_item req;

    req = apb_axi_seq_item::type_id::create("req");
    start_item(req);

    req.write = 1;       // write transaction
    req.addr  = 8'h10;   // example address
    req.data  = 8'hA5;   // example data

    finish_item(req);
  endtask

endclass