// Takes 4 digits as inputs and displays them on the 7-segment display.
// If any digit is > 9, that digit will be turned off.
module seven_seg_controller(
    input               i_clk,
    input wire [3:0]    i_num3, // Leftmost digit
    input wire [3:0]    i_num2,
    input wire [3:0]    i_num1,
    input wire [3:0]    i_num0, // Rightmost digit
    output reg [3:0]    o_an,   // Anode -- Think of this as an enable for a particular digit. So, an[3] enables digit 3 (leftmost). Active low.
    output wire [6:0]   o_seg,  // Segment enables -- only applies to currently enabled digit.
    output wire         o_dp    // Decimal enable for current digit   
    );
    
    // dp is active low. We hold it high so it is always turned off.
    assign o_dp = 1'b1;
    
    wire clock1k;
    reg [1:0] digit_mux = 2'b00;        // Variable used to cycle through the 4 digits
    reg [3:0] cur_digit = 4'd0;         // Number to be displayed on currently enabled digit
    reg [1:0] state_clock1k = 2'b00;    // State variable for 1 KHz clock -- allows us to avoid crossing clock domains
    localparam risingEdge = 2'b01;      // When state_clock1k == 2'b01, we've detected ma rising edge of the 1 KHz clock
    
    clock_1KHz clock1KHz(
    .i_clk(i_clk),
    .o_clock(clock1k)
    ); 
    
    single_digit_7seg_controller digit_controller(
    .i_num(cur_digit),
    .o_seg(o_seg)
    );
       
    always @ (posedge i_clk) begin
        state_clock1k <= {state_clock1k[0], clock1k};
        
        if (state_clock1k == risingEdge) begin
            digit_mux <= digit_mux + 1;
            
            case (digit_mux)
                2'b00:  begin
                    o_an <= 4'b0111;
                    cur_digit <= i_num3;
                end
                
                2'b01:  begin
                    o_an <= 4'b1011;
                    cur_digit <= i_num2;
                end
                
                2'b10:  begin
                    o_an <= 4'b1101;
                    cur_digit <= i_num1;
                end
            
                2'b11:  begin
                    o_an <= 4'b1110;
                    cur_digit <= i_num0;
                end 
            endcase    
                
        end // if (state_clock1k == risingEdge)
    end // always @ (posedge i_clk)
    
endmodule
