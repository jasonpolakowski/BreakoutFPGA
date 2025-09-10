// Converts a 100 MHz input clock into a 1 KHz clock enable.
module clock_1KHz(
    input  i_clk,   // 100 MHz system clock
    output o_clock  // 1 KHz clock enable
    );
    
    reg [16:0] counter = 0;
    reg enable = 1'b0;
    assign o_clock = enable;
    
    always @ (posedge i_clk) begin
        counter <= (counter < 17'd99999) ? counter + 17'd1 : 17'd0;
        enable <= (counter == 17'd99999);
    end
    
endmodule