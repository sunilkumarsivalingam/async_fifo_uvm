class async_fifo_wr_driver extends uvm_driver #(async_fifo_wr_item);

    `uvm_component_utils(async_fifo_wr_driver)

    async_fifo_wr_config wr_config;

    function new(string name="async_fifo_wr_driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db #(async_fifo_wr_config)::get(this, "", "wr_config", wr_config)) begin
            `uvm_fatal("DRV","Unable to find the Write Configuration")
        end

        if(wr_config == null)
            `uvm_fatal("DRV","Write configuration is NULL")

        if(wr_config.wr_vif == null)
            `uvm_fatal("DRV","Write Virtual Interface is NULL")

    endfunction

    task run_phase(uvm_phase phase);

        //Initialize the signals
        wr_config.wr_vif.wr_en = 1'b0;
        wr_config.wr_vif.data_in = '0;

        wait (wr_config.wr_vif.rst_n === 1'b1);
        repeat (2) @(posedge wr_config.wr_vif.clk_wr);

        forever begin
            seq_item_port.get_next_item(req);
            @(negedge wr_config.wr_vif.clk_wr) begin
                wr_config.wr_vif.wr_en = req.wr_en;
                wr_config.wr_vif.data_in = req.data_in;
            end

            @(negedge wr_config.wr_vif.clk_wr) begin
                wr_config.wr_vif.wr_en = 1'b0;
            end
            seq_item_port.item_done();
        end

    endtask

endclass