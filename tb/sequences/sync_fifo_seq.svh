class sync_fifo_seq extends uvm_sequence #(sync_fifo_seq_item);

    `uvm_object_utils(sync_fifo_seq)

    int unsigned num_transactions = 20;

    function new(string name = "sync_fifo_seq");
        super.new(name);
    endfunction

    virtual task body();
        
        sync_fifo_seq_item trn;
        repeat(num_transactions) begin
            trn = sync_fifo_seq_item::type_id::create("trn");
            start_item(trn);

            if (!trn.randomize()) begin
                `uvm_fatal("Sequence","Randomisation failed.");
            end
            finish_item(trn);
        end
    endtask

endclass