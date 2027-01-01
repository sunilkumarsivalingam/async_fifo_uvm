class async_fifo_wr_monitor extends uvm_monitor;

    `uvm_component_utils(async_fifo_wr_monitor)

    //TLM port
    uvm_analysis_port #(async_fifo_wr_item) wr_mon_ap;

    //Configuration to access interface
    async_fifo_wr_config wr_config;

    function new(string name="async_fifo_wr_monitor", uvm_component parent);
        super.new(name, parent);
        wr_mon_ap = new("wr_mon_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db #(async_fifo_wr_config)::get(this, "", "wr_config", wr_config))
            `uvm_fatal("WR_MON","Unable to find the Write Configuration")

        if(wr_config == null)
            `uvm_fatal("WR_MON","Write configuration is Null")
        
        if(wr_config.wr_vif == null)
            `uvm_fatal("WR_MON","Write Virtual Interface is Null")
            
    endfunction

    task run_phase(uvm_phase phase);

        async_fifo_wr_item wr_trn;

        forever begin
            wr_trn = async_fifo_wr_item::type_id::create("wr_trn");
            @(posedge wr_config.wr_vif.clk_wr) begin
                wr_trn.rst_n = wr_config.wr_vif.rst_n;
                wr_trn.wr_en = wr_config.wr_vif.wr_en;
                wr_trn.data_in = wr_config.wr_vif.data_in;
                wr_trn.full_before = wr_config.wr_vif.full;

                #1step;
                wr_trn.full = wr_config.wr_vif.full;
            end
            wr_mon_ap.write(wr_trn);
        end
    endtask

endclass