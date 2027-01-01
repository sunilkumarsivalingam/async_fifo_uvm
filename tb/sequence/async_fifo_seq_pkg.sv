package async_fifo_seq_pkg;
    
    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    import async_fifo_pkg::*;
    import async_fifo_wr_agent_pkg::async_fifo_wr_item;
    import async_fifo_rd_agent_pkg::async_fifo_rd_item;
    import async_fifo_env_pkg::*;

    `include "uvm_macros.svh"
    
    `include "async_fifo_rd_seq.svh"
    `include "async_fifo_wr_seq.svh"
    `include "async_fifo_virtual_seq.svh"

endpackage