package apb_axi_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // MUST BE FIRST
  `include "../env/apb_axi_sequence.sv"       // defines apb_axi_seq_item

  // MUST COME AFTER sequence
  `include "../env/apb_axi_sequencer.sv"
  `include "../env/apb_axi_driver.sv"
  `include "../env/apb_axi_monitor.sv"
  `include "../env/apb_axi_agent.sv"
  `include "../env/apb_axi_scoreboard.sv"
  `include "../env/apb_axi_env.sv"

  // sequences
  `include "../env/apb_axi_write_seq.sv"
  `include "../env/apb_axi_read_seq.sv"
  `include "../env/apb_axi_random_seq.sv"

  // test
  `include "../env/apb_axi_test.sv"

endpackage