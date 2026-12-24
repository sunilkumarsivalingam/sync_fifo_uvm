class sync_fifo_reset_test extends sync_fifo_base_test;

    `uvm_component_utils(sync_fifo_reset_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);

        sync_fifo_reset_seq reset_seq;
        
        phase.raise_objection(this);

        reset_seq = sync_fifo_reset_seq::type_id::create("reset_seq", this);
        reset_seq.start(fifo_env.fifo_agt.sqr);

        phase.drop_objection(this);

    endtask

endclass