import uvm_pkg::*;
`include "uvm_macros.svh"

class apb_axi_scoreboard extends uvm_component;

  `uvm_component_utils(apb_axi_scoreboard)

  uvm_analysis_imp #(apb_axi_seq_item, apb_axi_scoreboard) mon_imp;

  bit [7:0] ref_mem [256];
  bit       ref_valid [256];  // tracks which locations have been written

  function new(string name, uvm_component parent);
    super.new(name, parent);
    mon_imp = new("mon_imp", this);
  endfunction

  function void write(apb_axi_seq_item tr);

    if (tr.write) begin
      ref_mem[tr.addr]  = tr.data;
      ref_valid[tr.addr] = 1;
    end
    else begin
      if (!ref_valid[tr.addr]) begin
        `uvm_info("SCOREBOARD",
          $sformatf("READ SKIP: addr=%0h has no reference value yet", tr.addr),
          UVM_LOW)
      end
      else begin
        bit [7:0] exp = ref_mem[tr.addr];

        if (tr.data !== exp)
          `uvm_error("SCOREBOARD",
            $sformatf("READ MISMATCH: addr=%0h EXP=%0h GOT=%0h",
                      tr.addr, exp, tr.data))
        else
          `uvm_info("SCOREBOARD",
            $sformatf("READ OK: addr=%0h data=%0h",
                      tr.addr, tr.data),
            UVM_LOW)
      end
    end

  endfunction

endclass