// Analysis implementation macros
`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)

class async_fifo_predictor extends uvm_component;

    `uvm_component_utils(async_fifo_predictor)

    // Input - Analysis implementations
    uvm_analysis_imp_wr #(async_fifo_wr_item,
                          async_fifo_predictor) wr_imp;

    uvm_analysis_imp_rd #(async_fifo_rd_item,
                          async_fifo_predictor) rd_imp;

    // Output - Analysis ports
    uvm_analysis_port #(async_fifo_wr_item) wr_prd_ap;
    uvm_analysis_port #(async_fifo_rd_item) rd_prd_ap;

    // Reference memory
    logic [DATA_WIDTH-1:0] mem[$];
    logic [DATA_WIDTH-1:0] expected_data_out;

    // Predicted flags
    logic predicted_full  = 1'b0;
    logic predicted_empty = 1'b1;

    // Cumulative transaction counts
    longint unsigned total_writes = 0;
    longint unsigned total_reads  = 0;

    // Read count synchronization into write domain
    longint unsigned rd_count_wr_clk_ff1 = 0;
    longint unsigned rd_count_wr_clk_ff2 = 0;

    // Write count synchronization into read domain
    longint unsigned wr_count_rd_clk_ff1 = 0;
    longint unsigned wr_count_rd_clk_ff2 = 0;

    // Snapshot variables for coincident clock edges
    realtime last_snapshot_time = -1.0;
    longint unsigned writes_snapshot = 0;
    longint unsigned reads_snapshot  = 0;
    int unsigned occupancy_snapshot  = 0;

    // Local reset recovery counters
    int unsigned wr_reset_count = 0;
    int unsigned rd_reset_count = 0;

    localparam int unsigned RESET_RECOVERY_CYCLES = 2;


    // Constructor
    function new(string name, uvm_component parent);
        super.new(name, parent);

        wr_imp = new("wr_imp", this);
        rd_imp = new("rd_imp", this);

        wr_prd_ap = new("wr_prd_ap", this);
        rd_prd_ap = new("rd_prd_ap", this);
    endfunction


    // Capture reference state once per simulation timestamp
    function void take_snapshot();

        if ($realtime != last_snapshot_time) begin

            writes_snapshot    = total_writes;
            reads_snapshot     = total_reads;
            occupancy_snapshot = mem.size();

            last_snapshot_time = $realtime;

        end

    endfunction


    // Reset reference model
    function void reset_model();

        mem.delete();

        total_writes = 0;
        total_reads  = 0;

        rd_count_wr_clk_ff1 = 0;
        rd_count_wr_clk_ff2 = 0;

        wr_count_rd_clk_ff1 = 0;
        wr_count_rd_clk_ff2 = 0;

        writes_snapshot    = 0;
        reads_snapshot     = 0;
        occupancy_snapshot = 0;

        last_snapshot_time = -1.0;

        wr_reset_count = 0;
        rd_reset_count = 0;

        predicted_full  = 1'b0;
        predicted_empty = 1'b1;

        // expected_data_out is retained because
        // the DUT read data register has no reset.

    endfunction


    //=========================================================
    // WRITE DOMAIN PREDICTION
    //=========================================================

    function void write_wr(async_fifo_wr_item wr_trn_observed);

        async_fifo_wr_item wr_trn_expected;

        wr_trn_expected =
            async_fifo_wr_item::type_id::create("wr_trn_expected");

        // Capture pre-edge reference state
        take_snapshot();

        // Reset prediction
        if (!wr_trn_observed.rst_n) begin

            reset_model();

        end
        // Write-domain reset recovery
        else if (wr_reset_count < RESET_RECOVERY_CYCLES) begin

            wr_reset_count++;
            predicted_full = 1'b0;

        end
        else begin

            // Write acceptance
            if (wr_trn_observed.wr_en &&
                !wr_trn_observed.full_before) begin

                // Reference queue overflow detection
                if (occupancy_snapshot >= FIFO_DEPTH) begin

                    `uvm_error("WR_PRD",
                        "Write accepted with full reference queue")

                end
                else begin

                    mem.push_back(wr_trn_observed.data_in);
                    total_writes++;

                end
            end

            // Registered full flag prediction
            predicted_full =
                ((total_writes - rd_count_wr_clk_ff2)
                    == FIFO_DEPTH);

            // Read count synchronization pipeline
            rd_count_wr_clk_ff2 = rd_count_wr_clk_ff1;
            rd_count_wr_clk_ff1 = reads_snapshot;

        end

        // Populate expected write transaction
        wr_trn_expected.rst_n =
            wr_trn_observed.rst_n;

        wr_trn_expected.wr_en =
            wr_trn_observed.wr_en;

        wr_trn_expected.data_in =
            wr_trn_observed.data_in;

        wr_trn_expected.full_before =
            wr_trn_observed.full_before;

        wr_trn_expected.full = predicted_full;

        // Broadcast expected write transaction
        wr_prd_ap.write(wr_trn_expected);

    endfunction


    //=========================================================
    // READ DOMAIN PREDICTION
    //=========================================================

    function void write_rd(async_fifo_rd_item rd_trn_observed);

        async_fifo_rd_item rd_trn_expected;

        rd_trn_expected =
            async_fifo_rd_item::type_id::create("rd_trn_expected");

        // Capture pre-edge reference state
        take_snapshot();

        // Reset prediction
        if (!rd_trn_observed.rst_n) begin

            reset_model();

        end
        // Read-domain reset recovery
        else if (rd_reset_count < RESET_RECOVERY_CYCLES) begin

            rd_reset_count++;
            predicted_empty = 1'b1;

        end
        else begin

            // Read acceptance
            if (rd_trn_observed.rd_en &&
                !rd_trn_observed.empty_before) begin

                // Reference queue underflow detection
                if (occupancy_snapshot == 0) begin

                    `uvm_error("RD_PRD",
                        "Read accepted with empty reference queue")

                end
                else begin

                    expected_data_out = mem.pop_front();
                    total_reads++;

                end
            end

            // Registered empty flag prediction
            predicted_empty =
                (total_reads == wr_count_rd_clk_ff2);

            // Write count synchronization pipeline
            wr_count_rd_clk_ff2 = wr_count_rd_clk_ff1;
            wr_count_rd_clk_ff1 = writes_snapshot;

        end

        // Populate expected read transaction
        rd_trn_expected.rst_n =
            rd_trn_observed.rst_n;

        rd_trn_expected.rd_en =
            rd_trn_observed.rd_en;

        rd_trn_expected.empty_before =
            rd_trn_observed.empty_before;

        rd_trn_expected.empty = predicted_empty;
        rd_trn_expected.data_out = expected_data_out;

        // Broadcast expected read transaction
        rd_prd_ap.write(rd_trn_expected);

    endfunction

endclass