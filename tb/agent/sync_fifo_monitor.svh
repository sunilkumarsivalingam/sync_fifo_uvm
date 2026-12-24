class sync_fifo_monitor extends uvm_monitor;

    `uvm_component_utils(sync_fifo_monitor)

    uvm_analysis_port #(sync_fifo_seq_item) mon_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        mon_ap = new("mon_ap", this);
    endfunction

    virtual sync_fifo_intf.TB fifo_vif;
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db#(virtual sync_fifo_intf.TB)::get(this, "", "vif", fifo_vif)) begin
            `uvm_fatal("NO_VIF", "Monitor could not find the FIFO virtual interface")
        end
    endfunction

    task run_phase(uvm_phase phase);

        sync_fifo_seq_item trn;

        forever begin
            @(posedge fifo_vif.clk) begin
                if(fifo_vif.txn_valid) begin

                    trn = sync_fifo_seq_item::type_id::create("trn");

                    trn.reset = fifo_vif.reset;
                    
                    trn.wr_en = fifo_vif.wr_en;
                    trn.rd_en = fifo_vif.rd_en;
                    trn.data_in = fifo_vif.data_in;

                    #1step;
                    trn.data_out = fifo_vif.data_out;
                    trn.full = fifo_vif.full;
                    trn.empty = fifo_vif.empty;
                    
                    // Broadcasting the transaction to Scoreboard or Predictor
                    mon_ap.write(trn);
                end
            end
        end
    endtask

endclass