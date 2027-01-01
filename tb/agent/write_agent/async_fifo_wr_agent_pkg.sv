package async_fifo_wr_agent_pkg;

    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    import async_fifo_pkg::*;

    `include "uvm_macros.svh"

    `include "async_fifo_wr_item.svh"
    `include "async_fifo_wr_config.svh"
    `include "async_fifo_wr_sequencer.svh"
    `include "async_fifo_wr_driver.svh"
    `include "async_fifo_wr_monitor.svh"
    `include "async_fifo_wr_agent.svh"

endpackage