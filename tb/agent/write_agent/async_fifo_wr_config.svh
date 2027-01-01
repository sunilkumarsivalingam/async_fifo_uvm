class async_fifo_wr_config extends uvm_object;

    `uvm_object_utils(async_fifo_wr_config)

    virtual async_fifo_intf.WR_TB wr_vif;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name="async_fifo_wr_config");
        super.new(name);
    endfunction

endclass