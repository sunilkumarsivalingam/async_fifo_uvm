package async_fifo_env_pkg;

    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    import async_fifo_pkg::*;
    import async_fifo_rd_agent_pkg::*;
    import async_fifo_wr_agent_pkg::*;

    `include "uvm_macros.svh"
    `include "async_fifo_virtual_sequencer.svh"
    `include "async_fifo_predictor.svh"
    `include "async_fifo_scoreboard.svh"

endpackage