`timescale 1ns/10ps

module fifo_tb;

//------------------------------------------------------
// Parameters
//------------------------------------------------------
parameter DATASIZE  = 8;
parameter ADDRSIZE  = 4;
parameter MEM_DEPTH = 16;

//------------------------------------------------------
// DUT I/O
//------------------------------------------------------
reg                   i_wr_clk;
reg                   i_rd_clk;
reg                   i_wr_rst_n;
reg                   i_rd_rst_n;
reg                   i_wr_en;
reg                   i_rd_en;
reg  [DATASIZE-1:0]   i_wr_data;
wire [DATASIZE-1:0]   o_rd_data;
wire                  o_full;
wire                  o_empty;

//------------------------------------------------------
// DUT Instantiation
//------------------------------------------------------
fifo #(.DATASIZE(DATASIZE),
       .ADDRSIZE(ADDRSIZE),
       .MEM_DEPTH(MEM_DEPTH))
DUT (
    .o_rd_data (o_rd_data),
    .o_full    (o_full),
    .o_empty   (o_empty),
    .i_wr_data (i_wr_data),
    .i_wr_en   (i_wr_en),
    .i_wr_clk  (i_wr_clk),
    .i_wr_rst_n(i_wr_rst_n),
    .i_rd_en   (i_rd_en),
    .i_rd_clk  (i_rd_clk),
    .i_rd_rst_n(i_rd_rst_n)
);

//------------------------------------------------------
// Clock Generation
//------------------------------------------------------
initial begin
    i_wr_clk = 0;
    forever #5 i_wr_clk = ~i_wr_clk; // 100 MHz write clock
end

initial begin
    i_rd_clk = 0;
    forever #7 i_rd_clk = ~i_rd_clk; // ~71 MHz read clock
end

//------------------------------------------------------
// Stimulus
//------------------------------------------------------
integer i;

initial begin
    // Initialize
    i_wr_en     = 0;
    i_rd_en     = 0;
    i_wr_data   = 0;
    i_wr_rst_n  = 0;
    i_rd_rst_n  = 0;

    // Apply Reset
    #20;
    i_wr_rst_n = 1;
    i_rd_rst_n = 1;

    $display("----- Reset complete -----");

   
    // Write 10 values into FIFO
   
    @(posedge i_wr_clk);
    $display("----- Writing to FIFO -----");
    for (i = 0; i < 10; i = i + 1) begin
        @(posedge i_wr_clk);
        if (!o_full) begin
            i_wr_en   <= 1;
            i_wr_data <= i;
            $display("[%0t] WR: Data = %0d", $time, i);
        end
    end
    @(posedge i_wr_clk);
    i_wr_en <= 0;

   
    // Read 10 values from FIFO
   
    repeat (10) @(posedge i_rd_clk);
    $display("----- Reading from FIFO -----");
    for (i = 0; i < 10; i = i + 1) begin
        @(posedge i_rd_clk);
        if (!o_empty) begin
            i_rd_en <= 1;
            $display("[%0t] RD: Data = %0d", $time, o_rd_data);
        end
    end
    @(posedge i_rd_clk);
    i_rd_en <= 0;

   
    // Mixed read/write (simultaneous operations)
   
    $display("----- Simultaneous Read/Write -----");
    fork
        begin // write process
            for (i = 20; i < 25; i = i + 1) begin
                @(posedge i_wr_clk);
                if (!o_full) begin
                    i_wr_en   <= 1;
                    i_wr_data <= i;
                    $display("[%0t] WR: Data = %0d", $time, i);
                end
            end
            i_wr_en <= 0;
        end

        begin // read process
            repeat (3) @(posedge i_rd_clk);
            for (i = 0; i < 5; i = i + 1) begin
                @(posedge i_rd_clk);
                if (!o_empty) begin
                    i_rd_en <= 1;
                    $display("[%0t] RD: Data = %0d", $time, o_rd_data);
                end
            end
            i_rd_en <= 0;
        end
    join

   
    // Finish Simulation
   
    #100;
    $display("----- Simulation Complete -----");
    $finish;
end

//------------------------------------------------------
// Monitor FIFO Flags
//------------------------------------------------------
always @(posedge i_wr_clk or posedge i_rd_clk)
begin
    $strobe("[%0t] FULL=%b EMPTY=%b RD_DATA=%0d",
             $time, o_full, o_empty, o_rd_data);
end

endmodule
