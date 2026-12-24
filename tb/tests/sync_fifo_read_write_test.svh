class sync_fifo_read_write_test extends sync_fifo_base_test;

    `uvm_component_utils(sync_fifo_read_write_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        sync_fifo_reset_seq reset_seq;
        sync_fifo_seq read_write_seq;

        phase.raise_objection(this);
        
        reset_seq = sync_fifo_reset_seq::type_id::create("reset_seq", this);
        read_write_seq = sync_fifo_seq::type_id::create("read_write_seq", this);

        if (!$value$plusargs("NUM_TRANSACTIONS=%d", read_write_seq.num_transactions)) begin
            read_write_seq.num_transactions = 20;
        end
        
        reset_seq.start(fifo_env.fifo_agt.sqr);
        read_write_seq.start(fifo_env.fifo_agt.sqr);

        phase.drop_objection(this);

    endtask

endclass