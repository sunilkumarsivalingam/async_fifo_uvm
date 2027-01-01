class async_fifo_rd_monitor extends uvm_monitor;

    `uvm_component_utils(async_fifo_rd_monitor)

    async_fifo_rd_config rd_config;
    uvm_analysis_port #(async_fifo_rd_item) rd_mon_ap;

    function new(string name="async_fifo_rd_monitor", uvm_component parent);
        super.new(name, parent);
        rd_mon_ap = new("rd_mon_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(async_fifo_rd_config)::get(this, "", "rd_config", rd_config))
            `uvm_fatal("RD_MON","Unable to find Read Configuration")

        if (rd_config == null)
            `uvm_fatal("RD_MON","Read Configuration is NULL.")

        if (rd_config.rd_vif == null)
            `uvm_fatal("RD_MON","Read virtual interface is NULL")

    endfunction

    task run_phase(uvm_phase phase);

        async_fifo_rd_item observed_trn;

        forever begin
            observed_trn = async_fifo_rd_item::type_id::create("async_fifo_rd_item");
            @(posedge rd_config.rd_vif.clk_rd) begin
                observed_trn.rst_n = rd_config.rd_vif.rst_n;
                observed_trn.rd_en = rd_config.rd_vif.rd_en;
                observed_trn.empty_before = rd_config.rd_vif.empty;

                #1step;
                observed_trn.empty = rd_config.rd_vif.empty;
                observed_trn.data_out = rd_config.rd_vif.data_out;
            end

            rd_mon_ap.write(observed_trn);
        end

    endtask


endclass