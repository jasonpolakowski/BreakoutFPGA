// Takes in number of lives remaining (i_balls).
// Outputs enables for board LEDs.
module breakout_display_lives(
    input  [2:0] i_balls,
    output [4:0] o_led
    );
    
    assign o_led[4] = (i_balls == 3'd5);
    assign o_led[3] = (i_balls >= 3'd4);
    assign o_led[2] = (i_balls >= 3'd3);
    assign o_led[1] = (i_balls >= 3'd2);
    assign o_led[0] = (i_balls >= 3'd1);
    
endmodule
