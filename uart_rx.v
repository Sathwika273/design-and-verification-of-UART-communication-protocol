
module uart_rx #(
    parameter CLK_FREQ  = 50_000_000,
    parameter BAUD_RATE = 115200
)(
    input  wire clk,
    input  wire rst,
    input  wire rx,
    output reg  [7:0] rx_data,
    output reg  rx_done
);

    localparam BAUD_TICK = CLK_FREQ / BAUD_RATE;

    reg [15:0] baud_cnt = 0;
    reg baud_tick_en = 0;

    always @(posedge clk) begin
        if (rst) begin
            baud_cnt <= 0;
            baud_tick_en <= 0;
        end 
        else begin
            if (baud_cnt == BAUD_TICK-1) begin
                baud_cnt <= 0;
                baud_tick_en <= 1;
            end else begin
                baud_cnt <= baud_cnt + 1;
                baud_tick_en <= 0;
            end
        end
    end

    //--------------------------------------------------------
    //      FSM STATES
    //--------------------------------------------------------
  
     parameter  IDLE       = 2'b00;
       parameter  START_BIT  = 2'b01;
       parameter  DATA_BITS  = 2'b10;
       parameter  STOP_BIT   = 2'b11;

reg [1:0] state;


    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    //--------------------------------------------------------
    //      RX FSM
    //--------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            bit_index <= 0;
            rx_done <= 0;
        end else begin
            case (state)

                IDLE: begin
                    rx_done <= 0;
                    if (rx == 0)           // start bit detected
                        state <= START_BIT;
                end

                START_BIT: begin
                    if (baud_tick_en) begin
                        state <= DATA_BITS;
                        bit_index <= 0;
                    end
                end

                DATA_BITS: begin
                    if (baud_tick_en) begin
                       bit_index <= bit_index + 1;
                        shift_reg[bit_index] <= rx;
                     
                        if (bit_index == 3'd7)
                            state <= STOP_BIT;
                    end
                end

                STOP_BIT: begin
                    if (baud_tick_en) begin
                        rx_data <= shift_reg;
                        rx_done <= 1'b1;
                        state <= IDLE;
                    end
                end

            endcase
        end
    end

endmodule
