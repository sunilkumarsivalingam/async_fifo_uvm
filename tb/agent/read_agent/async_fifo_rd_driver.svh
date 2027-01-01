class async_fifo_rd_driver extends uvm_driver #(async_fifo_rd_item);

    `uvm_component_utils(async_fifo_rd_driver)

    async_fifo_rd_config rd_config;

    function new(string name="async_fifo_rd_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db #(async_fifo_rd_config)::get(this, "", "rd_config", rd_config))
            `uvm_fatal("RD_DRV","Unable to find Read Configuration")

        if (rd_config == null)
            `uvm_fatal("RD_DRV","Read Configuration is NULL")

        if (rd_config.rd_vif == null)
            `uvm_fatal("RD_DRV","Read Virtual Interface is NULL")
    endfunction

    task run_phase(uvm_phase phase);

        // Initialize read signals
        rd_config.rd_vif.rd_en = 1'b0;

        wait (rd_config.rd_vif.rst_n);
        repeat (2) @(posedge rd_config.rd_vif.clk_rd);

        forever begin
            seq_item_port.get_next_item(req);

            @(negedge rd_config.rd_vif.clk_rd)
                rd_config.rd_vif.rd_en = req.rd_en;

            // Deasserting so the stitulus doesn't assume its the same transaction.
            @(negedge rd_config.rd_vif.clk_rd)
                rd_config.rd_vif.rd_en = 1'b0;

            seq_item_port.item_done();
        end
    endtask

endclass