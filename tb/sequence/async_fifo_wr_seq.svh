class async_fifo_wr_seq extends uvm_sequence #(async_fifo_wr_item);

    `uvm_object_utils(async_fifo_wr_seq)

    int unsigned num_of_transactions = 20;

    function new(string name="async_fifo_wr_seq");
        super.new(name);
    endfunction

    virtual task body();
        async_fifo_wr_item wr_trn;

        repeat (num_of_transactions) begin
            wr_trn = async_fifo_wr_item::type_id::create("wr_trn");
            start_item(wr_trn);

            if (!wr_trn.randomize())
                `uvm_fatal("WR_SEQ","Randomization Failed for Write Sequence.")

            finish_item(wr_trn);
        end
    endtask

endclass