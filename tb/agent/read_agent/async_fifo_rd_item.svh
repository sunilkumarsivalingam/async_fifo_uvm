class async_fifo_rd_item extends uvm_sequence_item;

    `uvm_object_utils(async_fifo_rd_item)

    // Stimulus Signal
    rand logic rd_en;

    // Observed Signals
    logic empty;
    logic empty_before;
    logic [DATA_WIDTH-1:0] data_out;
    logic rst_n;

    function new(string name="async_fifo_rd_item");
        super.new(name);
    endfunction

    constraint rd_en_c{
        rd_en dist {0:=4, 1:=6};
    }
    
endclass