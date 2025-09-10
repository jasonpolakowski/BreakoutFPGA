// Checks for start bits, stop bits, overflow bits, and parity bits.
// Outputs o_valid == 1 if all are correct.
// Also appends sign bit to X and Y direction data bytes.

module PS2_data_validate(
    input [10:0]    i_word0,
    input [10:0]    i_word1,
    input [10:0]    i_word2,
    input [10:0]    i_word3,
    output          o_valid,
    output [8:0]    o_mouseXmovement,
    output [8:0]    o_mouseYmovement,
    output          o_mouseLeftClick,
    output          o_mouseRightClick
    );
    
    // For each 11-bit word, bit 0 == 0 is the start bit, bit 10 == 1 is the stop bit, 
    // and bit 9 is the odd parity bit. The parity bit is low if there is an odd number
    // of ones in the data byte (bits 1 through 8 ) and high if there is an even number of ones.
    // X-overflow bit is i_word0[7] and Y-overflow bit is is i_word[8].
    
    // ----------------------------------------------------------------------------------------
    // Breakout 11-bit words into start bits, stop bits, parity bits, overflow bits, and data bytes 
    wire start_word0, start_word1, start_word2, start_word3;
    wire stop_word0, stop_word1, stop_word2, stop_word3;
    wire parity_word0, parity_word1, parity_word2, parity_word3;
    wire [7:0] data_word0, data_word1, data_word2, data_word3;
    wire x_overflow, y_overflow;
    wire x_sign, y_sign;
    
    assign start_word0 = i_word0[0]; 
    assign start_word1 = i_word1[0]; 
    assign start_word2 = i_word2[0];
    assign start_word3 = i_word3[0];
    
    assign stop_word0 = i_word0[10];
    assign stop_word1 = i_word1[10];
    assign stop_word2 = i_word2[10];
    assign stop_word3 = i_word3[10];
    
    assign parity_word0 = i_word0[9];
    assign parity_word1 = i_word1[9];
    assign parity_word2 = i_word2[9];
    assign parity_word3 = i_word3[9];
    
    assign data_word0 = i_word0[8:1];
    assign data_word1 = i_word1[8:1];
    assign data_word2 = i_word2[8:1];
    assign data_word3 = i_word3[8:1];
    
    assign x_overflow = i_word0[7];
    assign y_overflow = i_word0[8];
    
    assign x_sign = i_word0[5];
    assign y_sign = i_word0[6];
    
    // ----------------------------------------------------------------------------------------
    // Check parity bits are correct
    // The xnor reduction of the data byte will be high if there is an even number
    // of ones and low if there is an odd number of ones.
    wire parity_correct0, parity_correct1, parity_correct2, parity_correct3;
    assign parity_correct0 = parity_word0 == ~^data_word0;
    assign parity_correct1 = parity_word1 == ~^data_word1;
    assign parity_correct2 = parity_word2 == ~^data_word2;
    assign parity_correct3 = parity_word3 == ~^data_word3;
    
    // ----------------------------------------------------------------------------------------
    // Check validity of start bits, stop bits, overflow bits, and parity bits.
    wire start, stop, parity, overflow;
    assign start = !(start_word0 || start_word1 || start_word2 || start_word3);                 // All three start bits should be 0
    assign stop = stop_word0 && stop_word1 && stop_word2 && stop_word3;                         // All three stop bits should be 1
    assign parity = parity_correct0 && parity_correct1 && parity_correct2 && parity_correct3;   // All three parity bits should be correct
    assign overflow = !(x_overflow || y_overflow);                                              // Neither overflow bit should be 1
    
    // ----------------------------------------------------------------------------------------
    // Assign outputs
    assign o_valid = start && stop && parity && overflow;
    assign o_mouseXmovement = {x_sign, data_word1};
    assign o_mouseYmovement = {y_sign, data_word2};
    assign o_mouseLeftClick = i_word0[1];
    assign o_mouseRightClick = i_word0[2];
    
endmodule
