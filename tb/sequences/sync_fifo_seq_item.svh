class sync_fifo_seq_item extends uvm_sequence_item;

    `uvm_object_utils(sync_fifo_seq_item)

    rand logic [DATA_WIDTH-1:0]data_in;
    rand logic  wr_en;
    rand logic rd_en;

    rand logic reset;

    logic full;
    logic empty;
    logic [DATA_WIDTH-1:0]data_out;

    function new(string name = "sync_seq_item");
        super.new(name);
    endfunction

    constraint reset_c {
        soft reset == 1'b0;
    }

    constraint wr_en_c {
        wr_en dist {1'b1:=6, 1'b0:=4};
    }

    constraint rd_en_c {
        rd_en dist {1'b1:=6, 1'b0:=4};
    }

endclass