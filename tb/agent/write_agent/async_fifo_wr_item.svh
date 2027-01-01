class async_fifo_wr_item extends uvm_sequence_item;

    `uvm_object_utils(async_fifo_wr_item)

    rand logic wr_en;
    rand logic [DATA_WIDTH-1:0] data_in;

    localparam logic [DATA_WIDTH-1:0] DATA_MAX = '1;

    logic full_before;
    logic full;
    logic rst_n;

    function new(string name="async_fifo_wr_item");
        super.new(name);
    endfunction

    constraint wr_en_c {
        wr_en dist {
            1 := 8,
            0 := 2
         };
    }

    constraint data_in_c {
        data_in dist {
            DATA_MAX := 5,                  // 5% Max Value
            '0 := 5,                        // 5% Minimum value
            [1: DATA_MAX - 1'b1] :/ 90    // 90% probability across the whole range
        };
    }

endclass