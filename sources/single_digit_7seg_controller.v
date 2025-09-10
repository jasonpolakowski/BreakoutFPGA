// Takes in a number (i_num) and outputs the array of enables
// to display that number on a digit of the 7-segment display.
// If i_num > 9, the digit is fully off.
module single_digit_7seg_controller(
    input wire [3:0]    i_num,     // Number to display on 7 segment digit
    output reg [6:0]    o_seg
    );
    
    always @ (*)
    begin
        case(i_num)
            4'd0:       o_seg <= 7'b1000000;
            4'd1:       o_seg <= 7'b1111001;
            4'd2:       o_seg <= 7'b0100100;
            4'd3:       o_seg <= 7'b0110000;
            4'd4:       o_seg <= 7'b0011001;
            4'd5:       o_seg <= 7'b0010010;
            4'd6:       o_seg <= 7'b0000010;
            4'd7:       o_seg <= 7'b1111000;
            4'd8:       o_seg <= 7'b0000000;
            4'd9:       o_seg <= 7'b0011000;
            default:    o_seg <= 7'b1111111;
        endcase
    end    
    
endmodule
