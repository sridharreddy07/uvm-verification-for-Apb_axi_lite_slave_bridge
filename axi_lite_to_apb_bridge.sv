module axi_lite_to_apb_bridge (

    input  logic ACLK,
    input  logic ARESETn,

    // AXI WRITE
    input  logic [7:0] AWADDR,
    input  logic       AWVALID,
    output logic       AWREADY,

    input  logic [7:0] WDATA,
    input  logic       WVALID,
    output logic       WREADY,

    output logic       BVALID,
    input  logic       BREADY,

    // AXI READ
    input  logic [7:0] ARADDR,
    input  logic       ARVALID,
    output logic       ARREADY,

    output logic [7:0] RDATA,
    output logic       RVALID,
    input  logic       RREADY,

    // APB
    output logic       PSEL,
    output logic       PENABLE,
    output logic       PWRITE,
    output logic [7:0] PADDR,
    output logic [7:0] PWDATA,

    input  logic [7:0] PRDATA,
    input  logic       PREADY
);

    typedef enum logic [2:0] {
        IDLE,
        WRITE_SETUP,
        WRITE_ACCESS,
        WRITE_RESP,
        READ_SETUP,
        READ_ACCESS,
        READ_CAPTURE,
        READ_RESP
    } state_t;

    state_t state;

    // ---------------- RESET + FSM ----------------
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            state   <= IDLE;

            PSEL    <= 0;
            PENABLE <= 0;
            PWRITE  <= 0;

            AWREADY <= 0;
            WREADY  <= 0;
            BVALID  <= 0;

            ARREADY <= 0;
            RVALID  <= 0;
            RDATA   <= 0;
        end
        else begin
            case (state)

                // ================= IDLE =================
                IDLE: begin
                    AWREADY <= 1;
                    WREADY  <= 1;
                    ARREADY <= 1;

                    BVALID  <= 0;
                    RVALID  <= 0;

                    if (AWVALID && WVALID) begin
                        // WRITE start
                        AWREADY <= 0;
                        WREADY  <= 0;

                        PADDR   <= AWADDR;
                        PWDATA  <= WDATA;
                        PWRITE  <= 1;

                        PSEL    <= 1;
                        PENABLE <= 0;

                        state <= WRITE_SETUP;
                    end
                    else if (ARVALID) begin
                        // READ start
                        ARREADY <= 0;

                        PADDR   <= ARADDR;
                        PWRITE  <= 0;   // READ

                        PSEL    <= 1;
                        PENABLE <= 0;

                        state <= READ_SETUP;
                    end
                end

                // ================= WRITE =================
                WRITE_SETUP: begin
                    PENABLE <= 1;
                    state   <= WRITE_ACCESS;
                end

                WRITE_ACCESS: begin
                    if (PREADY) begin
                        PSEL    <= 0;
                        PENABLE <= 0;

                        BVALID  <= 1;
                        state   <= WRITE_RESP;
                    end
                end

                WRITE_RESP: begin
                    if (BREADY) begin
                        BVALID <= 0;
                        state  <= IDLE;
                    end
                end

                // ================= READ =================
                READ_SETUP: begin
                    PENABLE <= 1;
                    PWRITE  <= 0;   // <-- ENSURE READ
                    state   <= READ_ACCESS;
                end

                READ_ACCESS: begin
                    PWRITE <= 0;    // <-- CRITICAL FIX
                    if (PREADY) begin
                        state <= READ_CAPTURE;
                    end
                end

                READ_CAPTURE: begin
                    // APB read completed — capture data
                    RDATA <= PRDATA;

                    PSEL    <= 0;
                    PENABLE <= 0;

                    RVALID <= 1;   // AXI read response valid
                    state  <= READ_RESP;
                end

                READ_RESP: begin
                    if (RREADY) begin
                        RVALID <= 0;
                        state  <= IDLE;
                    end
                end

            endcase
        end
    end

endmodule