import uvm_pkg::*;
import apb_axi_pkg::*;
`include "uvm_macros.svh"

module tb_top;

  logic clk = 0;
  logic rstn = 0;

  // Clock generation
  always #5 clk = ~clk;

  // Instantiate interface
  apb_axi_if intf(clk, rstn);

  // Instantiate DUT
  axi_lite_to_apb_bridge dut (
    .ACLK(clk),
    .ARESETn(rstn),

    .AWADDR(intf.AWADDR),
    .AWVALID(intf.AWVALID),
    .AWREADY(intf.AWREADY),

    .WDATA(intf.WDATA),
    .WVALID(intf.WVALID),
    .WREADY(intf.WREADY),

    .BVALID(intf.BVALID),
    .BREADY(intf.BREADY),

    .ARADDR(intf.ARADDR),
    .ARVALID(intf.ARVALID),
    .ARREADY(intf.ARREADY),

    .RDATA(intf.RDATA),
    .RVALID(intf.RVALID),
    .RREADY(intf.RREADY),

    .PSEL(intf.PSEL),
    .PENABLE(intf.PENABLE),
    .PWRITE(intf.PWRITE),
    .PADDR(intf.PADDR),
    .PWDATA(intf.PWDATA),
    .PRDATA(intf.PRDATA),
    .PREADY(intf.PREADY)
  );

  // ---------------------------------------------------------
  // SIMPLE APB SLAVE MODEL (THIS MAKES WAVEFORMS APPEAR)
  // ---------------------------------------------------------

  logic [7:0] apb_mem;

  // Simple APB memory behavior
  always_ff @(posedge clk or negedge rstn) begin
    if (!rstn) begin
      apb_mem <= 8'h00;
    end else begin
      // Write operation
      if (intf.PSEL && intf.PENABLE && intf.PWRITE)
        apb_mem <= intf.PWDATA;
    end
  end

  // Read data always returned from memory
  assign intf.PRDATA = apb_mem;
  //assign intf.PRDATA = apb_mem + 8'h01;  // WRONG on purpose

  // Always ready (no wait states)
  assign intf.PREADY = 1'b1;

  // ---------------------------------------------------------
  // RESET
  // ---------------------------------------------------------
  initial begin
    rstn = 0;
    #20 rstn = 1;
  end

  // ---------------------------------------------------------
  // START UVM
  // ---------------------------------------------------------
  initial begin
    uvm_config_db#(virtual apb_axi_if)::set(null, "*", "vif", intf);
    run_test("apb_axi_test");
  end

endmodule