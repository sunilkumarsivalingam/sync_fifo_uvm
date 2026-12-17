module sync_fifo(
    sync_fifo_intf.DUT fifo_intf
);

    import sync_fifo_pkg::*;

    //Internal Signal
    logic [DATA_WIDTH-1:0]memory[0:DEPTH-1];    // FIFO Memory
    logic [PTR_WIDTH-1:0] wr_ptr;               // Write Pointer
    logic [PTR_WIDTH-1:0] rd_ptr;               // Read Pointer

    //Write Logic
    always_ff @(posedge fifo_intf.clk) begin
        if (fifo_intf.reset) begin
            wr_ptr <= '0;

        end
        else if ((fifo_intf.wr_en == 1'b1) && (fifo_intf.full != 1'b1)) begin
                memory[wr_ptr[ADDR_WIDTH-1:0]] <= fifo_intf.data_in;
                wr_ptr <= wr_ptr + 'b1;
        end
    end

    //Read Logic
    always_ff @(posedge fifo_intf.clk) begin
        if (fifo_intf.reset) begin
            rd_ptr <= '0;
            fifo_intf.data_out <= '0;
        end
        else if ((fifo_intf.rd_en == 1'b1) && (fifo_intf.empty != 1'b1)) begin
                fifo_intf.data_out <= memory[rd_ptr[ADDR_WIDTH-1:0]];
                rd_ptr <= rd_ptr + 1'b1;
        end
    end

    //Full and Empty Logic
    assign fifo_intf.full = ((wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]) && (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]));
    assign fifo_intf.empty = (wr_ptr == rd_ptr);

endmodule