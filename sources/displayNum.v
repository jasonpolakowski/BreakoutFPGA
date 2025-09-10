// Takes in a number (i_num) and displays in on the 7-segment display.
// If i_num >= 9999, then 9999 will be displayed.
module displayNum(
    input wire [13:0]   i_num,  // Number to display
    input wire          i_clk,  // 100 MHz system clock
    output wire [3:0]   o_an,   // Anode enables for 7-seg display -- Active low
    output wire [6:0]   o_seg,  // Segment enables for current digit
    output wire         o_dp    // Decimal point enable
    );
    
    reg [3:0] digit3 = 4'd7; // Leftmost digit
    reg [3:0] digit2 = 4'd7;
    reg [3:0] digit1 = 4'd7;
    reg [3:0] digit0 = 4'd7; // Rightmost digit
    
    reg [13:0] inputNum = 14'd0;    // Input number. Gets sampled from i_num each clock cycle.
    
    seven_seg_controller sevenSeg(
        .i_clk(i_clk),      // 100 MHz system clock
        .i_num3(digit3),    // 3-bit input for leftmost digit
        .i_num2(digit2),
        .i_num1(digit1),
        .i_num0(digit0),    // 3-bit input for rightmost digit
        .o_an(o_an),        // 3-bit output anode enable (selects current digit)
        .o_seg(o_seg),      // 7-bit output segment enable for current digit
        .o_dp(o_dp)         // output decimal point enable for current digit
    );
    
    always @ (posedge i_clk)
    begin
        inputNum <= i_num;
        
        if (inputNum < 10)
        begin
            digit3 <= 4'd15;
            digit2 <= 4'd15;
            digit1 <= 4'd15;
            digit0 <= inputNum % 10;
        end
        
        else if (inputNum < 100)
        begin
            digit3 <= 4'd15;
            digit2 <= 4'd15;
            digit1 <= (inputNum % 100) / 10;
            digit0 <= inputNum % 10;
        end
        
        else if (inputNum < 1000)
        begin
            digit3 <= 4'd15;
            digit2 <= (inputNum % 1000) / 100;
            digit1 <= (inputNum % 100) / 10;
            digit0 <= inputNum % 10;
        end
        
        else if (inputNum < 10000)
        begin
            digit3 <= inputNum / 1000;
            digit2 <= (inputNum % 1000) / 100;
            digit1 <= (inputNum % 100) / 10;
            digit0 <= inputNum % 10;
        end
        
        else
        begin
            digit3 <= 4'd9;
            digit2 <= 4'd9;
            digit1 <= 4'd9;
            digit0 <= 4'd9;
        end
    end
    
    
    
endmodule
