class sync_fifo_env extends uvm_env;

    `uvm_component_utils(sync_fifo_env)

    sync_fifo_agent fifo_agt;
    sync_fifo_predictor fifo_pdr;
    sync_fifo_scoreboard fifo_sb;
    sync_fifo_coverage fifo_cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        fifo_agt = sync_fifo_agent::type_id::create("fifo_agt",this);
        fifo_pdr = sync_fifo_predictor::type_id::create("fifo_pdr",this);
        fifo_sb = sync_fifo_scoreboard::type_id::create("fifo_sb",this);
        fifo_cov = sync_fifo_coverage::type_id::create("fifo_cov",this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        //source.port.connect(destination.endpoint)
        // Agent (Monitor) to Predictor
        fifo_agt.mon.mon_ap.connect(fifo_pdr.mon_imp);

        // Predictor to Scoreboard - Expected Transactions
        fifo_pdr.expected_ap.connect(fifo_sb.expected_fifo.analysis_export);

        // Agent (Monitor) to Scoreboard - Actual Transaction
        fifo_agt.mon.mon_ap.connect(fifo_sb.actual_fifo.analysis_export);

        // Agent (Monitor) to Coverage - Functional Coverage Collection
        fifo_agt.mon.mon_ap.connect(fifo_cov.analysis_export);

    endfunction

endclass