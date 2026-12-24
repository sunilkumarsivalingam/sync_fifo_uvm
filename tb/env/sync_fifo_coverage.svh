class sync_fifo_coverage extends uvm_subscriber #(sync_fifo_seq_item);

    `uvm_component_utils(sync_fifo_coverage)

    sync_fifo_seq_item sampled_trn;
    localparam logic [DATA_WIDTH-1:0] DATA_MAX = '1;

    covergroup sync_fifo_cg;
        
        option.per_instance = 1;

        cp_reset: coverpoint sampled_trn.reset{
            bins reset_not_active = {1'b0};
            bins reset_active = {1'b1};
        }

        cp_wr_en: coverpoint sampled_trn.wr_en{
            bins write_not_active = {1'b0};
            bins write_active = {1'b1};
        }

        cp_rd_en: coverpoint sampled_trn.rd_en{
            bins read_en_not_active = {1'b0};
            bins read_en_active = {1'b1};
        }

        cp_data_in: coverpoint sampled_trn.data_in{
            bins data_in_zero = {0};
            bins data_in_mid = {[1:DATA_MAX-1]};
            bins data_in_max = {DATA_MAX};
        }

        cp_data_out: coverpoint sampled_trn.data_out{
            bins data_out_zero = {0};
            bins data_out_mid = {[1:DATA_MAX-1]};
            bins data_out_max = {DATA_MAX};
        }

        cp_full: coverpoint sampled_trn.full{
            bins not_full = {1'b0};
            bins is_full = {1'b1};
        }

        cp_empty: coverpoint sampled_trn.empty{
            bins not_empty = {1'b0};
            bins is_empty = {1'b1};
        }

        cp_cross_write_read: cross cp_wr_en, cp_rd_en;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        sync_fifo_cg = new();
    endfunction

    function void write(sync_fifo_seq_item t);
        sampled_trn = t;
        sync_fifo_cg.sample();
    endfunction

endclass