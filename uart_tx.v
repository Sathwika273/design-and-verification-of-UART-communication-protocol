
module uart_tx #(
    parameter CLK_FREQ  = 50_000_000,
    parameter BAUD_RATE = 115200
)(
    input  wire clk,
    input  wire rst,
    input  wire tx_start,
    input  wire [7:0] tx_data,
    output reg  tx,
    output reg  tx_busy
);

    // Baud tick generator
    localparam BAUD_TICK = CLK_FREQ / BAUD_RATE;
    reg [15:0] baud_cnt = 0;
    reg baud_tick_en = 0;

    always @(posedge clk) begin
        if (rst) begin
            baud_cnt <= 0;
            baud_tick_en <= 0;
        end else if (tx_busy) begin
            if (baud_cnt == BAUD_TICK-1) begin
                baud_cnt <= 0;
                baud_tick_en <= 1;
            end else begin
                baud_cnt <= baud_cnt + 1;
                baud_tick_en <= 0;
            end
        end else begin
            baud_cnt <= 0;
            baud_tick_en <= 0;
        end
    end

    //      FSM STATES

  
      parameter IDLE       = 2'b00;
        parameter START_BIT  = 2'b01;
        parameter DATA_BITS  = 2'b10;
       parameter STOP_BIT   = 2'b11;


    reg [1:0]state;

  reg [7:0] shift_reg;
  reg [2:0] bit_index;

    //      TX FSM
   
    always @(posedge clk) begin
        if (rst) begin
            tx       <= 1'b1;    // idle
            tx_busy  <= 0;
            state    <= IDLE;
            bit_index<= 0;
            shift_reg <=8'd0;
        end else begin
            case (state)
              
             IDLE: begin
    tx <= 1'b1;
    tx_busy <= 0;
    if (tx_start) begin
        shift_reg <= tx_data;
        tx_busy   <= 1;
        tx        <= 1'b0;        // START BIT IMMEDIATELY
        bit_index <= 0;
        state     <= START_BIT;
    end
end

START_BIT: begin
    if (baud_tick_en) begin
        tx    <= shift_reg[0];    // first data bit
        state <= DATA_BITS;
    end
end

DATA_BITS: begin
    if (baud_tick_en) begin
        bit_index <= bit_index + 1;
        if (bit_index == 3'd7) begin
            tx    <= 1'b1;        // STOP BIT IMMEDIATELY
            state <= STOP_BIT;
        end else begin
            tx <= shift_reg[bit_index + 1];
        end
    end
end

STOP_BIT: begin
    if (baud_tick_en) begin
        state   <= IDLE;
        tx_busy <= 0;
    end
end
      endcase
        end
    end

endmodule

