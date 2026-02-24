// Code your testbench here
// or browse Examples

module uart_toptb;

    parameter CLK_FREQ  = 50_000_000;
    parameter BAUD_RATE = 115200;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire rx = tx;
    wire [7:0] rx_data;
    wire rx_done;
  

    // DUT
    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    // 50 MHz clock
    always #10 clk = ~clk;

    initial begin
   
        $dumpfile("uart_wave.vcd");
        $dumpvars(0, uart_toptb);

    
        clk = 0;
        rst = 1;
        tx_start = 0;
        tx_data = 8'h00;

       
        #100 rst = 0;

        $display("\n--- UART SIMPLE TEST START ---");

        // 1st byte
        #100 tx_data = 8'h55;
        tx_start = 1;
        #20 tx_start = 0;

        
        #200000;
        $display("Sent = 0x55  Received = 0x%0h", rx_data);

        // 2nd byte
        #100 tx_data = 8'hA5;
        tx_start = 1;
        #20 tx_start = 0;

        #200000;
      $display("Sent = 0xa5  Received = 0x%0h", rx_data);

        // 3rd byte
        #100 tx_data = 8'hFF;
        tx_start = 1;
        #20 tx_start = 0;

        #200000;
      $display("Sent = 0xff  Received = 0x%0h", rx_data);

        // 4th byte
        #100 tx_data = 8'hc6;
        tx_start = 1;
        #20 tx_start = 0;

        #200000;
      $display("Sent = 0xc6  Received = 0x%0h", rx_data);

        $display("\n--- UART TEST COMPLETED ---");
        $finish;
    end

endmodule
