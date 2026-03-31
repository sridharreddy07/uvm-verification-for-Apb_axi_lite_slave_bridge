import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_agent extends uvm_agent;

  `uvm_component_utils(apb_axi_agent)

  apb_axi_driver    drv;
  apb_axi_monitor   mon;
  apb_axi_sequencer seqr;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv  = apb_axi_driver   ::type_id::create("drv",  this);
    mon  = apb_axi_monitor  ::type_id::create("mon",  this);
    seqr = apb_axi_sequencer::type_id::create("seqr", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    drv.seq_item_port.connect(seqr.seq_item_export);  // <-- critical line
  endfunction

endclass