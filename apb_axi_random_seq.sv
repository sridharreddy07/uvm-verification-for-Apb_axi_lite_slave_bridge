import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_random_seq extends uvm_sequence #(apb_axi_seq_item);

  `uvm_object_utils(apb_axi_random_seq)

  function new(string name="apb_axi_random_seq");
    super.new(name);
  endfunction

  task body();
    apb_axi_seq_item req;

    repeat (10) begin
      req = apb_axi_seq_item::type_id::create("req");
      start_item(req);

      assert(req.randomize());

      finish_item(req);
    end
  endtask

endclass