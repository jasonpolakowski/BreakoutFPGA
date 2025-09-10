// Top-level module for a Breakout-style game using a Basys3 board, a usb mouse for control, 
// 7-segment display for score, the built-in LED array for lives, and VGA for video output
// Created by Jason Polakowski, Aug - Sep 2025
module breakout_top(
    input           i_clk,      // 100 MHz system clock
    input           i_PS2Clk,   // PS/2 clock. Data is valid on the falling edge
    input           i_PS2Data,  // PS/2 data line. Organized into 44-bit packets composed of 11-bit words
    input           i_btnC,     // Center button. Used for manual reset
    output [6:0]    o_seg,      // Segment enables for 7-segment display. Used to display number of bricks broken.
    output [3:0]    o_an,       // Enable for current digit of 7-seg display.
    output          o_dp,       // Enable for decimal point on 7-seg display.
    output          o_Hsync,    // Horizontal sync signal for VGA video output
    output          o_Vsync,    // Vertical sync signal for VGA video output
    output [3:0]    o_vgaRed,   // Intensity of color red for current pixel. == 4'b0000 during porches and retrace
    output [3:0]    o_vgaGreen, // Intensity of color green for current pixel. == 4'b0000 during porches and retrace
    output [3:0]    o_vgaBlue,  // Intensity of color blue for current pixel. == 4'b0000 during porches and retrace
    output [4:0]    o_led       // Array of enables for LEDs. Used to dieplay number of lives remaining.
    );
    
    wire [2:0] balls;
    wire [13:0] score;
    
    // Module responsible for generating video output.
    // The game code is contained within.
    breakout_videogen videogen(
        .i_clk(i_clk),
        .i_reset(i_btnC),
        .i_PS2Clk(i_PS2Clk),
        .i_PS2Data(i_PS2Data),
        .o_balls(balls),
        .o_score(score),
        .o_HS(o_Hsync),
        .o_VS(o_Vsync),
        .o_vgaRed(o_vgaRed),
        .o_vgaGreen(o_vgaGreen),
        .o_vgaBlue(o_vgaBlue)
    );
    
    // Module that takes in the number of lives remaining (i_balls / balls)
    // and outputs the enables for the on-board LEDs.
    breakout_display_lives livesDisplay(
        .i_balls(balls),
        .o_led(o_led)
    );
    
    // Module that takes in the number of bricks broken in the current game (i_num / score)
    // and displays that number on the on-board 7-segment display.
    displayNum scoreDisplay(
        .i_num(score),
        .i_clk(i_clk),
        .o_an(o_an),
        .o_seg(o_seg),
        .o_dp(o_dp)
    );
    
endmodule
