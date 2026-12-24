class sync_fifo_base_test extends uvm_test;

    `uvm_component_utils(sync_fifo_base_test)

    sync_fifo_env fifo_env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        fifo_env = sync_fifo_env::type_id::create("fifo_env", this);
    endfunction

endclass