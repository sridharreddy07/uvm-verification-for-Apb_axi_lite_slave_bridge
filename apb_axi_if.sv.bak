interface apb_axi_if(input logic clk, input logic rst);

    // AXI signals
    logic [7:0] AWADDR;
    logic       AWVALID;
    logic       AWREADY;

    logic [7:0] WDATA;
    logic       WVALID;
    logic       WREADY;

    logic [1:0] BRESP;
    logic       BVALID;
    logic       BREADY;

    logic [7:0] ARADDR;
    logic       ARVALID;
    logic       ARREADY;

    logic [7:0] RDATA;
    logic [1:0] RRESP;
    logic       RVALID;
    logic       RREADY;

    // APB signals
    logic       PSEL;
    logic       PENABLE;
    logic       PWRITE;
    logic [7:0] PADDR;
    logic [7:0] PWDATA;
    logic [7:0] PRDATA;
    logic       PREADY;

endinterface