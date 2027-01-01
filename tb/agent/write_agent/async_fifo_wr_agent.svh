class async_fifo_wr_agent extends uvm_agent;

    `uvm_component_utils(async_fifo_wr_agent)

    async_fifo_wr_sequencer wr_sqr;
    async_fifo_wr_driver wr_drv;
    async_fifo_wr_monitor wr_mon;
    async_fifo_wr_config wr_config;

    function new(string name="async_fifo_wr_agent", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        if(!uvm_config_db #(async_fifo_wr_config)::get(this, "", "wr_config", wr_config))
            `uvm_fatal("WR_AGT","Unable to find Write Configuration")

        if(wr_config == null)
            `uvm_fatal("WR_AGT","Write Configuration is NULL")

        if (wr_config.is_active == UVM_ACTIVE) begin
            wr_sqr = async_fifo_wr_sequencer::type_id::create("wr_sqr", this);
            wr_drv = async_fifo_wr_driver::type_id::create("wr_drv", this);
        end

        wr_mon = async_fifo_wr_monitor::type_id::create("wr_mon", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        if (wr_config.is_active == UVM_ACTIVE)
            wr_drv.seq_item_port.connect(wr_sqr.seq_item_export);

    endfunction
    
endclass