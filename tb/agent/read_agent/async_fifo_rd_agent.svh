class async_fifo_rd_agent extends uvm_agent;

    `uvm_component_utils(async_fifo_rd_agent)

    async_fifo_rd_config rd_config;
    async_fifo_rd_sequencer rd_sqr;
    async_fifo_rd_driver rd_drv;
    async_fifo_rd_monitor rd_mon;

    function new(string name="async_fifo_rd_agent", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(async_fifo_rd_config)::get(this, "", "rd_config", rd_config))
            `uvm_fatal("RD_AGT","Unable to find Read Configuration")

        if (rd_config == null)
            `uvm_fatal("RD_AGT","Read Configuration is NULL")

        if (rd_config.is_active == UVM_ACTIVE) begin
            rd_sqr = async_fifo_rd_sequencer::type_id::create("rd_sqr", this);
            rd_drv = async_fifo_rd_driver::type_id::create("rd_drv", this);
        end

        rd_mon = async_fifo_rd_monitor::type_id::create("rd_mon", this);

    endfunction

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        if (rd_config.is_active == UVM_ACTIVE)
            rd_drv.seq_item_port.connect(rd_sqr.seq_item_export);

    endfunction

endclass