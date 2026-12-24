class sync_fifo_predictor extends uvm_component;

    logic [DATA_WIDTH-1:0] ref_mem [$];
    int unsigned occupancy = 0;
    logic [DATA_WIDTH-1:0] expected_data_out = '0;
    bit full_before = 1'b0;
    bit empty_before = 1'b0;


    `uvm_component_utils(sync_fifo_predictor)

    // in Monitor - uvm_analysis_port #(sync_fifo_seq_item) mon_ap; - Output of monitor to broadcast
    // in predictor - uvm_analysis_imp (mon_imp) is the input
    uvm_analysis_imp #(sync_fifo_seq_item, sync_fifo_predictor) mon_imp;

    // in predictor - uvm_analysis_port (expected_ap) is the output
    uvm_analysis_port #(sync_fifo_seq_item) expected_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        mon_imp = new("mon_imp", this);
        expected_ap = new("expected_ap", this);
    endfunction

    function void write(sync_fifo_seq_item observed_trn);

        sync_fifo_seq_item expected_trn;
        expected_trn = sync_fifo_seq_item::type_id::create("expected_trn");
        
        full_before = (occupancy == DEPTH);
        empty_before = (occupancy == 1'b0);

        expected_trn.reset = observed_trn.reset;
        expected_trn.data_in = observed_trn.data_in;
        expected_trn.wr_en = observed_trn.wr_en;
        expected_trn.rd_en = observed_trn.rd_en;

        if(observed_trn.reset) begin
            expected_data_out = '0;
            occupancy = '0;
            ref_mem.delete();

        end
        else begin
            // Write Prediction
            if(observed_trn.wr_en && !full_before) begin
                ref_mem.push_back(observed_trn.data_in);
                occupancy++;
            end
            
            // Read Prediction
            if (observed_trn.rd_en && !empty_before) begin
                expected_data_out = ref_mem.pop_front();
                occupancy--;
            end
        end

        expected_trn.data_out = expected_data_out;
        expected_trn.full = (occupancy == DEPTH);
        expected_trn.empty = (occupancy == 1'b0);
        expected_trn.data_out = expected_data_out;

        expected_ap.write(expected_trn);

    endfunction
    

endclass