`timescale 1ns/1ps

module AHB_arbiter (
    input  logic         HCLK,
    input  logic         HRESETn,
    input  logic         arbiter_WR,   // Priority select: 0=A higher, 1=B higher

    // Master A
    input  logic [31:0]  HADDR_A,
    input  logic         HWRITE_A,
    input  logic [1:0]   HSIZE_A,
    input  logic [1:0]   HTRANS_A,
    input  logic [2:0]   HBURST_A,
    input  logic [31:0]  HWDATA_A,
    input  logic         HSEL_P_A,

    // Master B
    input  logic [31:0]  HADDR_B,
    input  logic         HWRITE_B,
    input  logic [1:0]   HSIZE_B,
    input  logic [1:0]   HTRANS_B,
    input  logic [2:0]   HBURST_B,
    input  logic [31:0]  HWDATA_B,
    input  logic         HSEL_P_B,

    // Slave output
    output logic         HSEL_P,
    output logic [31:0]  HADDR,
    output logic         HWRITE,
    output logic [1:0]   HSIZE,
    output logic [1:0]   HTRANS,
    output logic [2:0]   HBURST,
    output logic [31:0]  HWDATA
);

    //===============================
    // Request struct (no HWDATA stored!)
    //===============================
    typedef struct packed {
        logic [31:0] HADDR;
        logic        HWRITE;
        logic [1:0]  HSIZE;
        logic [1:0]  HTRANS;
        logic [2:0]  HBURST;
        logic        HSEL;
        logic        loser_id; // 0 = A is loser, 1 = B is loser
    } req_t;

    req_t loser_req;

    logic HSEL_P_A_reg;
    logic HSEL_P_B_reg;
    logic arbiter_WR_reg;

    logic loser_valid;
    logic loser_valid_reg;   // delayed version of loser_valid

    //===============================
    // Arbiter logic (store loser)
    //===============================
    always_ff @(posedge HCLK or negedge HRESETn) begin
        if (!HRESETn) begin
            loser_valid     <= 1'b0;
            loser_req       <= '0;
            loser_valid_reg <= 1'b0;
            HSEL_P_A_reg    <= 1'b0;
            HSEL_P_B_reg    <= 1'b0;
            arbiter_WR_reg  <= 1'b0;
        end else begin
            // Pipeline loser_valid
            loser_valid_reg <= loser_valid;

            HSEL_P_A_reg    <= HSEL_P_A;
            HSEL_P_B_reg    <= HSEL_P_B;
            arbiter_WR_reg  <= arbiter_WR;

            if (HSEL_P_A && HSEL_P_B) 
                loser_valid <= 1'b1;
            else
                loser_valid <= 1'b0;

            // Both masters request at the same time
            if (HSEL_P_A && HSEL_P_B) begin
                if (arbiter_WR) begin
                    // B wins, store A
                    loser_req.HADDR    <= HADDR_A;
                    loser_req.HWRITE   <= HWRITE_A;
                    loser_req.HSIZE    <= HSIZE_A;
                    loser_req.HTRANS   <= HTRANS_A;
                    loser_req.HBURST   <= HBURST_A;
                    loser_req.HSEL     <= HSEL_P_A;
                    loser_req.loser_id <= 1'b0; // A is loser
                end else begin
                    // A wins, store B
                    loser_req.HADDR    <= HADDR_B;
                    loser_req.HWRITE   <= HWRITE_B;
                    loser_req.HSIZE    <= HSIZE_B;
                    loser_req.HTRANS   <= HTRANS_B;
                    loser_req.HBURST   <= HBURST_B;
                    loser_req.HSEL     <= HSEL_P_B;
                    loser_req.loser_id <= 1'b1; // B is loser
                end
            end
        end
    end

    //===============================
    // Output mux
    //===============================
    always_comb begin
        // Default idle
        HADDR  = 32'b0;
        HWRITE = 1'b0;
        HSIZE  = 2'b0;
        HTRANS = 2'b0;
        HBURST = 3'b0;
        HWDATA = 32'b0;
        HSEL_P = 1'b0;

        if (loser_valid && ((!HSEL_P_A && !arbiter_WR) || (!HSEL_P_B && arbiter_WR))) begin
            // Serve stored loser (addr/control) + delayed HWDATA
            HADDR  = loser_req.HADDR;
            HWRITE = loser_req.HWRITE;
            HSIZE  = loser_req.HSIZE;
            HTRANS = loser_req.HTRANS;
            HBURST = loser_req.HBURST;
            HSEL_P = loser_req.HSEL;

        end else begin
            // Normal arbitration
            if (HSEL_P_A && HSEL_P_B) begin
                if (arbiter_WR) begin
                    HADDR  = HADDR_B;
                    HWRITE = HWRITE_B;
                    HSIZE  = HSIZE_B;
                    HTRANS = HTRANS_B;
                    HBURST = HBURST_B;
                    HSEL_P = HSEL_P_B;
                end else begin
                    HADDR  = HADDR_A;
                    HWRITE = HWRITE_A;
                    HSIZE  = HSIZE_A;
                    HTRANS = HTRANS_A;
                    HBURST = HBURST_A;
                    HSEL_P = HSEL_P_A;
                end
            end else if (HSEL_P_A) begin
                HADDR  = HADDR_A;
                HWRITE = HWRITE_A;
                HSIZE  = HSIZE_A;
                HTRANS = HTRANS_A;
                HBURST = HBURST_A;
                HSEL_P = HSEL_P_A;
            end else if (HSEL_P_B) begin
                HADDR  = HADDR_B;
                HWRITE = HWRITE_B;
                HSIZE  = HSIZE_B;
                HTRANS = HTRANS_B;
                HBURST = HBURST_B;
                HSEL_P = HSEL_P_B;
            end
        end
        // Forward HWDATA from loser (but aligned with delayed valid)
        if(loser_valid_reg) begin
            if (loser_req.loser_id == 1'b0)
                HWDATA = HWDATA_A; // A was loser
            else
                HWDATA = HWDATA_B; // B was loser
        end else if (HSEL_P_A_reg && HSEL_P_B_reg) begin
            if (arbiter_WR_reg) 
                HWDATA = HWDATA_B;
            else 
                HWDATA = HWDATA_A;    
        end else begin
            if (HSEL_P_A_reg) begin
                HWDATA = HWDATA_A;
            end else if (HSEL_P_B_reg) begin
                HWDATA = HWDATA_B;
            end
        end
    end

endmodule
