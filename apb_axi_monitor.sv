import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_monitor extends uvm_monitor;

  `uvm_component_utils(apb_axi_monitor)

  virtual apb_axi_if vif;
  uvm_analysis_port #(apb_axi_seq_item) mon_ap;

  bit [7:0] last_araddr;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    mon_ap = new("mon_ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual apb_axi_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Interface not set")
  endfunction

  task run_phase(uvm_phase phase);
    apb_axi_seq_item tr;

    forever begin
      @(posedge vif.clk);

      // ---------------- WRITE MONITOR ----------------
      if (vif.AWVALID && vif.AWREADY &&
          vif.WVALID  && vif.WREADY) begin
        tr = apb_axi_seq_item::type_id::create("tr_write");
        tr.write = 1;
        tr.addr  = vif.AWADDR;
        tr.data  = vif.WDATA;
        mon_ap.write(tr);
      end

      // ---------------- READ ADDRESS MONITOR ----------------
      if (vif.ARVALID && vif.ARREADY) begin
        last_araddr = vif.ARADDR;
      end

      // ---------------- READ DATA MONITOR ----------------
      if (vif.RVALID && vif.RREADY) begin
        tr = apb_axi_seq_item::type_id::create("tr_read");
        tr.write = 0;
        tr.addr  = last_araddr;
        tr.data  = vif.RDATA;
        mon_ap.write(tr);
      end

    end
  endtask

endclass