class async_fifo_rd_config extends uvm_object;

    `uvm_object_utils(async_fifo_rd_config)

    virtual async_fifo_intf.RD_TB rd_vif;
    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name="async_fifo_rd_config");
        super.new(name);
    endfunction

endclass