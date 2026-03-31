import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_driver extends uvm_driver #(apb_axi_seq_item);

  `uvm_component_utils(apb_axi_driver)

  virtual apb_axi_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_axi_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Interface not set")
  endfunction

  task run_phase(uvm_phase phase);
    apb_axi_seq_item req;

    // Just wait a few cycles for reset to be released in tb_top
    repeat (5) @(posedge vif.clk);

    // Initialize outputs
    vif.AWADDR  <= '0;
    vif.AWVALID <= 0;
    vif.WDATA   <= '0;
    vif.WVALID  <= 0;
    vif.BREADY  <= 0;

    vif.ARADDR  <= '0;
    vif.ARVALID <= 0;
    vif.RREADY  <= 0;

    forever begin
      seq_item_port.get_next_item(req);

      if (req.write)
        drive_write(req);
      else
        drive_read(req);

      seq_item_port.item_done();
    end
  endtask

  task drive_write(apb_axi_seq_item req);
    // Drive AW and W channels
    vif.AWADDR  <= req.addr;
    vif.AWVALID <= 1;
    vif.WDATA   <= req.data;
    vif.WVALID  <= 1;

    // Wait for handshake
    @(posedge vif.clk);
    wait (vif.AWREADY && vif.WREADY);

    // Deassert valids
    vif.AWVALID <= 0;
    vif.WVALID  <= 0;

    // Wait for write response
    vif.BREADY <= 1;
    wait (vif.BVALID);
    @(posedge vif.clk);
    vif.BREADY <= 0;
  endtask

  task drive_read(apb_axi_seq_item req);
    // Drive AR channel
    vif.ARADDR  <= req.addr;
    vif.ARVALID <= 1;

    // Wait for AR handshake
    @(posedge vif.clk);
    wait (vif.ARREADY);

    // Deassert ARVALID
    vif.ARVALID <= 0;

    // Wait for read data
    vif.RREADY <= 1;
    wait (vif.RVALID);
    @(posedge vif.clk);
    vif.RREADY <= 0;
  endtask

endclass