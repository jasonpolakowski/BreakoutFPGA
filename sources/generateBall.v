// Takes current pixel coordinate and ball position and outputs o_ballPresent == 1 
// if current pixel lies on ball and o_ballPresent == 0 otherwise
module generateBall(
    input [9:0] i_ballX,            // Horizontal coordinate of left edge of ball
    input [9:0] i_ballY,            // Vertical coordinate of top of ball
    input [9:0] i_ballSize,         // Edge length in pixels of the (square) ball
    input [9:0] i_horizontalPixel,
    input [9:0] i_verticalPixel,
    output      o_ballPresent       // Indicates that current pixel coordinate lies on ball
    );
    
    assign o_ballPresent =  i_horizontalPixel >= i_ballX && i_horizontalPixel < i_ballX + i_ballSize &&
                            i_verticalPixel >= i_ballY && i_verticalPixel < i_ballY + i_ballSize;
endmodule
