class async_fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(async_fifo_scoreboard)

    uvm_tlm_analysis_fifo #(async_fifo_wr_item) expected_wr_fifo;
    uvm_tlm_analysis_fifo #(async_fifo_wr_item) actual_wr_fifo;

    uvm_tlm_analysis_fifo #(async_fifo_rd_item) expected_rd_fifo;
    uvm_tlm_analysis_fifo #(async_fifo_rd_item) actual_rd_fifo;

    function new(string name = "async_fifo_scoreboard", uvm_component parent);
        super.new(name, parent);

        expected_wr_fifo = new("expected_wr_fifo", this);
        actual_wr_fifo = new("actual_wr_fifo", this);

        expected_rd_fifo = new("expected_rd_fifo", this);
        actual_rd_fifo = new("actual_rd_fifo", this);
    endfunction
 
    task compare_write();
        async_fifo_wr_item expected_wr_trn;
        async_fifo_wr_item actual_wr_trn;

        forever begin
            actual_wr_fifo.get(actual_wr_trn);
            expected_wr_fifo.get(expected_wr_trn);

            if (expected_wr_trn.full == actual_wr_trn.full)
                `uvm_info("SCB","Write Transaction Pass","UVM_MEDIUM")
            else begin
                `uvm_error("SCB","Write Transaction Missmatch")
                display_item();
            end
        end
    endtask

    task compare_read();
        async_fifo_rd_item expected_rd_trn;
        async_fifo_rd_item actual_rd_trn;

        forever begin
            actual_rd_fifo.get(actual_rd_trn);
            expected_rd_fifo.get(expected_rd_trn);
        end

    endtask

    task run_phase();
        fork
            compare_write();
            compare_read();
        join
    endtask

    function void display_item();
        
    endfunction
endclass