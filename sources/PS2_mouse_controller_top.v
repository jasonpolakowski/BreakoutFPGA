// Takes input PS/2 clock and data lines and decodes the PS/2 signal into mouse inputs (movements and clicks).
module PS2_mouse_controller_top(
    input           i_clk,
    input           i_PS2Clk,
    input           i_PS2Data,
    input           i_reset,            // Center button is manual reset
    output [8:0]    o_mouseXmovement,   // Relative horizontal mouse movement. Positive X is right movement, negative X is left
    output [8:0]    o_mouseYmovement,   // Relative vertical mouse movement. Positive Y is upward movement, negative Y is down
    output          o_mouseLeftClick,
    output          o_mouseRightClick,
    output          o_valid,            // Signifies validity of start, stop, and parity bits, and lack of overflow
    output          o_ready             // Signifies entire packet has been received
    );
    
    // ----------------------------------------------------------------------------------------
    // internal_reset is initialized to 1 to start system from a clean state, and is then set to 0
    // on the first rising edge of the clock
    reg internal_reset = 1'b1;  
    wire reset;
    assign reset = internal_reset || i_reset;
    always @ (posedge i_clk) internal_reset <= 1'b0;
    
    // ----------------------------------------------------------------------------------------
    // PS2_data_receive:
    // Takes PS/2 clock signal and data line and de-serializes data into 4 11-bit words. 
    // Outputs o_ready == 1 when a full 44-bit packet has been received. 
    wire [10:0] word0, word1, word2, word3;    // First bit sent is word0[0], last bit sent is word3[10]
    
    PS2_data_receive PS2data(
        .i_clk(i_clk),
        .i_PS2Data(i_PS2Data),
        .i_PS2Clk(i_PS2Clk),
        .i_reset(reset),
        .o_word0(word0),
        .o_word1(word1),
        .o_word2(word2),
        .o_word3(word3),
        .o_ready(o_ready)
    );
     
    // ----------------------------------------------------------------------------------------
    // PS2_data_validate:
    // Checks for start bits, stop bits, overflow bits, and parity bits.
    // Outputs o_valid == 1 if all are correct.
    // Also appends sign bit to X and Y direction data bytes.
    PS2_data_validate PS2validate(
        .i_word0(word0),
        .i_word1(word1),
        .i_word2(word2),
        .i_word3(word3),
        .o_valid(o_valid),
        .o_mouseXmovement(o_mouseXmovement),
        .o_mouseYmovement(o_mouseYmovement),
        .o_mouseLeftClick(o_mouseLeftClick),
        .o_mouseRightClick(o_mouseRightClick)
    );
endmodule
