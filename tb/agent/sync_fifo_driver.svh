class sync_fifo_driver extends uvm_driver #(sync_fifo_seq_item);

    `uvm_component_utils(sync_fifo_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual sync_fifo_intf.TB fifo_vif;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        //Looking for Vif inside the config db
        if (!uvm_config_db#(virtual sync_fifo_intf.TB)::get(this, "", "vif", fifo_vif)) begin
            `uvm_fatal("NO_VIF", "Driver couldn't find the FIFO virtual interface")
        end
    endfunction

    task run_phase(uvm_phase phase);
        
        fifo_vif.txn_valid = 1'b0;
        fifo_vif.reset = 1'b0;
        fifo_vif.data_in = '0;
        fifo_vif.wr_en = 1'b0;
        fifo_vif.rd_en = 1'b0;

        forever begin
            seq_item_port.get_next_item(req); //Requesting the transacrion "req"
            @(negedge fifo_vif.clk) begin
                fifo_vif.txn_valid = 1'b1;
                fifo_vif.reset = req.reset;
                fifo_vif.data_in = req.data_in;
                fifo_vif.wr_en = req.wr_en;
                fifo_vif.rd_en = req.rd_en;
            end

            /*
            * Deassert control signals after each transaction.
            *
            * get_next_item() is a blocking task. Returning the interface
            * to idle prevents repeated DUT operations while waiting
            * for the next sequence item.
            *
            * This implementation introduces one idle cycle between
            * consecutive transactions.
            */
                
            @(negedge fifo_vif.clk) begin
                fifo_vif.txn_valid = 1'b0;
                fifo_vif.reset = 1'b0;
                fifo_vif.wr_en = 1'b0;
                fifo_vif.rd_en = 1'b0;
            end
            seq_item_port.item_done();
        end
    endtask

endclass