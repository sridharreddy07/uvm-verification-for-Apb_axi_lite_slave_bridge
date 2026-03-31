import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_test extends uvm_test;

  `uvm_component_utils(apb_axi_test)

  apb_axi_env       env;
  apb_axi_write_seq write_seq;
  apb_axi_read_seq  read_seq;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_axi_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    write_seq = apb_axi_write_seq::type_id::create("write_seq");
    write_seq.start(env.agent.seqr);

    read_seq = apb_axi_read_seq::type_id::create("read_seq");
    read_seq.start(env.agent.seqr);

    phase.drop_objection(this);
  endtask

endclass