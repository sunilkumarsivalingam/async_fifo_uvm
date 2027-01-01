class async_fifo_rd_seq extends uvm_sequence #(async_fifo_rd_item);

    `uvm_object_utils(async_fifo_rd_seq)

    int unsigned num_of_transactions = 20;

    function new(string name="async_fifo_rd_seq");
        super.new(name);
    endfunction

    virtual task body();
        async_fifo_rd_item rd_trn;

        repeat (num_of_transactions) begin
            rd_trn = async_fifo_rd_item::type_id::create("rd_trn");
            start_item(rd_trn);

            if (!rd_trn.randomize())
                `uvm_fatal("RD_SEQ","Radomization failed for Read Sequence.")

            finish_item(rd_trn);
        end
    endtask

endclass