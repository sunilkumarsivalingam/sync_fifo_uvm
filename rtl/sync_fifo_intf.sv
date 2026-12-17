interface sync_fifo_intf;

    import sync_fifo_pkg::*;

    logic clk;
    logic reset; //Synchronous High Reset

    logic rd_en;
    logic wr_en;

    logic [DATA_WIDTH-1:0]data_in;

    logic [DATA_WIDTH-1:0]data_out;
    logic full;
    logic empty;

    logic txn_valid;

    modport DUT (
        input clk,
        input reset,
        input rd_en,
        input wr_en,
        input data_in,

        output data_out,
        output full,
        output empty
    );

    modport TB (
        output clk,
        output reset,
        output rd_en,
        output wr_en,
        output data_in,
        output txn_valid,

        input data_out,
        input full,
        input empty
    );

endinterface