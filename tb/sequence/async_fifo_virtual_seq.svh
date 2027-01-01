class async_fifo_virtual_seq extends uvm_sequence;

    `uvm_object_utils(async_fifo_virtual_seq)

    //Virtual Sequencer
    `uvm_declare_p_sequencer(async_fifo_virtual_sequencer)

    function new(string name="async_fifo_virtual_seq");
        super.new(name);
    endfunction

    virtual task body();

        async_fifo_wr_seq wr_vseq;
        async_fifo_rd_seq rd_vseq;

        wr_vseq = async_fifo_wr_seq::type_id::create("wr_vseq");
        rd_vseq = async_fifo_rd_seq::type_id::create("rd_vseq");

        fork
            wr_vseq.start(p_sequencer.wr_seqr);
            rd_vseq.start(p_sequencer.rd_seqr);
        join

    endtask
endclass