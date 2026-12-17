package sync_fifo_pkg;

    //FIFO Depth
    parameter int DEPTH = 32;
    //Size of address of each FIFO Element
    parameter int DATA_WIDTH = 8;
    
    //Pointer Width Calculation
    localparam int ADDR_WIDTH = $clog2(DEPTH);
    localparam int PTR_WIDTH = ADDR_WIDTH + 1;

endpackage