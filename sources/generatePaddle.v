// Takes the current horizontal and vertical pixel and outputs whether the 
// current pixel lies on the paddle.
// Takes horizontal mouse movement to calculate paddle position.
module generatePaddle(
    input           i_clk,
    input [9:0]     i_horizontalPixel,
    input [9:0]     i_verticalPixel,
    input [8:0]     i_mouseXmovement,
    input [9:0]     i_leftBorderX,          // Left edge of paddle should stay to the right of this value
    input [9:0]     i_rightBorderX,         // Right edge of paddle should stay to the left of this value
    input [9:0]     i_paddleWidth,
    input           i_PS2Valid,
    input           i_PS2Ready,
    input           i_reset,
    output [9:0]    o_paddleX,
    output [9:0]    o_paddleY,
    output [9:0]    o_paddleHeight,
    output          o_paddlePresent
    );
    
    // ------------------------------------------------------------------------------------
    // Reset logic
    reg internal_reset = 1'b1;
    wire reset = internal_reset || i_reset;
    
    // ------------------------------------------------------------------------------------
    // Registers and wires used in this module
    reg [9:0]   paddleX         = 10'd289;  // Horizontal coordinate of left edge of paddle
    reg [9:0]   paddleY         = 10'd419;  // Vertical coordinate of top of paddle
    reg [9:0]   paddleHeight    = 10'd7;   // Height in pixels of the paddle
    reg         paddleMoved     = 1'b0;     // == 1'b1 if paddle has already moved as a result of the current PS/2 packet
    wire        isPaddleWide    = i_paddleWidth[5]; // i_paddleWidth[5] == 1 when paddle is wide, == 0 when paddle is narrow
    reg [1:0]   paddleWidthState = 2'b11;   // Tracks paddle width between clock cycles to detect a change in width
    localparam  narrowToWide = 2'b01;
    
    assign o_paddleX = paddleX;
    assign o_paddleY = paddleY;
    assign o_paddleHeight = paddleHeight;
    // Combinational logic to determine if current pixel lies on paddle
    assign o_paddlePresent =    i_horizontalPixel >= paddleX && i_horizontalPixel < paddleX + i_paddleWidth
                                && i_verticalPixel >= paddleY && i_verticalPixel < paddleY + paddleHeight;
    
    // i_mouseXmovement is in a signed 2's complement format
    // Concatenation sign-extends i_mouseXmovement so it's the same length as paddleX
    wire [9:0] newPaddleX = paddleX + {i_mouseXmovement[8], i_mouseXmovement}; 
    
    // ------------------------------------------------------------------------------------
    // Logic for moving paddle
    
    always @ (posedge i_clk) begin
        paddleWidthState <= {paddleWidthState[0], isPaddleWide};
        
        // Paddle has gone from narrow to wide.
        // Signals that the ball has gone off screen.
        if (paddleWidthState == narrowToWide && paddleX > i_rightBorderX - i_paddleWidth)
            paddleX <= i_rightBorderX - i_paddleWidth;  // Paddle is at least partially off screen
    
        if (reset) begin    // Re-initialize all values in this module
            internal_reset  <= 1'b0;
            paddleX         <= 10'd289;
            paddleY         <= 10'd419;
            paddleHeight    <= 10'd7; 
            paddleMoved     <= 1'b0;
        end
        
        
        else begin  // reset == 0          
            if (i_PS2Valid && i_PS2Ready && !paddleMoved) begin // Paddle is ready to be moved according to current i_mouseXmovement
                paddleMoved <= 1'b1;
                if (newPaddleX <= i_leftBorderX || newPaddleX > i_rightBorderX - i_paddleWidth) // New paddle position is out of bounds
                    // If i_mouseXmovement is negative, paddle out of bounds to left. Otherwise, paddle is out of bounds to right.
                    paddleX <= (i_mouseXmovement[8]) ? i_leftBorderX + 10'd1 : i_rightBorderX - i_paddleWidth;
                else    // New paddle position is in bounds
                    paddleX <= newPaddleX;
            end
            
            else if (!i_PS2Ready)   // If i_PS2Ready goes low, a new PS/2 packet is incoming
                paddleMoved <= 1'b0;
        end
    end
endmodule
