// Detects collision between the ball and the screen border, bricks, or paddle.
// Handles ball movement and brick destruction.
module collisionDetect(
    input           i_clk,
    input           i_reset,
    input           i_leftClick,
    input           i_PS2Valid,
    input           i_PS2Ready,
    input  [9:0]    i_verticalPixel,
    input  [9:0]    i_leftBorderX,
    input  [9:0]    i_rightBorderX,
    input  [9:0]    i_topBorderY,
    input  [9:0]    i_paddleX,
    input  [9:0]    i_paddleY,
    input  [9:0]    i_paddleHeight,
    input  [9:0]    i_bricksLeftX,
    input  [9:0]    i_bricksRightX,
    input  [9:0]    i_bricksBottomY,
    input  [9:0]    i_bricksTopY,
    output [9:0]    o_ballX,
    output [9:0]    o_ballY,
    output [9:0]    o_ballSize,
    output [9:0]    o_paddleWidth,
    output [2:0]    o_balls,
    output [13:0]   o_score,
    output [127:0]  o_bricksPresent
    );

    // ------------------------------------------------------------------------------------
    // Ball direction and speed params
    localparam left     = 1'b0;
    localparam right    = 1'b1;
    localparam up       = 1'b0;
    localparam down     = 1'b1;
    localparam fast     = 1'b1;
    localparam slow     = 1'b0;
    
    // ------------------------------------------------------------------------------------
    // Reset logic
    reg internal_reset = 1'b1;
    wire reset = internal_reset || i_reset;
    
    // ------------------------------------------------------------------------------------
    // 50 MHz clock enable for random ball direction
    reg clk_en_50MHz = 1'b1;
    always @ (posedge i_clk) clk_en_50MHz <= ~clk_en_50MHz;
    
    // ------------------------------------------------------------------------------------
    // Registers and wires used in this module
    reg [9:0] ballX             = 10'd317;  // Initial X position for the ball
    reg [9:0] ballY             = 10'd403;  // Initial Y position for the ball
    reg [9:0] ballSize          = 10'd6;    // Side length of the ball in pixels
    reg [9:0] ballXvelocity     = 10'd2;    // Ball velocity on horizontal axis in pixels per frame
    reg [9:0] ballYvelocity     = 10'd2;    // Ball velocity on vertical axis in pixels per frame
    reg       ballSpeed         = slow;
    reg       ballXdirection    = left;
    reg       ballYdirection    = up;
    reg [9:0] newBallX          = 10'd0;         // Potential new ball position. Used in calculations for ball movement
    reg [9:0] newBallY          = 10'd0;         // Potential new ball position. Used in calculations for ball movement
    
    reg [9:0] paddleWidth   = 10'd60;           // Width in pixels of the paddle
    reg [3:0] paddleCollisionCounter = 4'b0;    // Every 8 collision with the paddle, ball angle changes. Every 16, ball speed changes.
    
    reg [13:0] score            = 14'd0;        // Number of bricks broken in current game
    reg [2:0]  balls            = 3'd5;         // Number of lives remaining
    
    // Represents which bricks have and haven't been broken.
    // Indexed as bricksPresent[CCCCRRR], where 3'bRRR = the row number of the brick, 4'bCCCC = the column number of the brick
    reg [127:0] bricksPresent = 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF;
    wire [3:0] brickPresent_;           // For brick detection; output from generateBrick module
    wire brickPresent = |brickPresent_; // == 1 if the newBall position lies on a brick, == 0 otherwise
    wire [6:0] brickIndex;              // Used for indexing bricksPresent
    wire gapPresent;                    // == 1 if current collision detection pixel lies on a gap between bricks. == 0 otherwise
    reg brickBroken = 1'b0;
    
    // gameInProgress == 0 --> ball hovers above paddle. Left click will set gameInProgress == 1.
    // gameInProgress == 1 --> Ball moves and collides with objects. Ball touching bottom of screen
    // will set gameInProgress == 0.
    reg gameInProgress = 1'b0;
    
    // paddleCollisionEn == 0 indicates that collision with the paddle is not enabled.
    // This is so that if the ball collides with the side of the paddle, it will clip
    // through the rest of the paddle instead of colliding multiple times.
    reg paddleCollisionEn = 1'b0;
    reg brickCollisionEn = 1'b1;        // Works same as paddleCollisionEn, but for bricks
    
    assign o_ballX = ballX;
    assign o_ballY = ballY;
    assign o_ballSize = ballSize;
    assign o_bricksPresent = bricksPresent;
    assign o_paddleWidth = paddleWidth;
    assign o_balls = balls;
    assign o_score = score;

    // ------------------------------------------------------------------------------------
    // State variables used for calculation of new ball position
    localparam state_calcPotentialPos = 2'b00;
    localparam state_collisionCheck = 2'b01;
    localparam state_calcNewPos = 2'b10;
    localparam state_ballMoved = 2'b11;
    reg [1:0] ballState = state_calcPotentialPos;
    reg [1:0] nextBallState = state_collisionCheck;
    
    localparam topLeft =    2'b00;
    localparam topRight =   2'b01;
    localparam botLeft =    2'b10;
    localparam botRight =   2'b11;
    reg [1:0] ballCorner = topLeft;
    wire [9:0] brickCollisionX;
    wire [9:0] brickCollisionY;
    assign brickCollisionX = (ballCorner == topLeft || ballCorner == botLeft) ? newBallX : newBallX + ballSize - 10'd1;
    assign brickCollisionY = (ballCorner == topLeft || ballCorner == topRight) ? newBallY : newBallY + ballSize - 10'd1;
    
    // ------------------------------------------------------------------------------------
    // Logic for ball movement, collisions, and brick destruction

    // Takes in pixel coordinate, outputs whether given pixel lies on a brick (and gives the index of the brick)
    generateBrick brickDetect(
        .i_horizontalPixel(brickCollisionX),
        .i_verticalPixel(brickCollisionY),
        .i_bricksLeftX(i_bricksLeftX),
        .i_bricksRightX(i_bricksRightX),
        .i_bricksTopY(i_bricksTopY),
        .i_bricksBottomY(i_bricksBottomY),
        .i_bricksPresent(bricksPresent),
        .o_brickIndex(brickIndex),
        .o_brickPresent(brickPresent_),
        .o_gapPresent(gapPresent)
    );

    always @ (posedge i_clk, posedge reset) begin
        if (reset) begin    // Re-initialize values
            internal_reset <= 1'b0;
            ballX <= 10'd317;
            ballY <= 10'd403;
            ballSize <= 10'd6;
            bricksPresent <= 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF;
            gameInProgress <= 1'b0;
            ballXvelocity <= 10'd2;
            ballYvelocity <= 10'd2;
            ballSpeed <= slow;
            ballXdirection <= left;
            ballYdirection <= up;
            ballState <= state_calcPotentialPos;
            nextBallState <= state_collisionCheck;
            newBallX <= 10'd0;
            newBallY <= 10'd0;
            paddleCollisionEn <= 1'b0;
            brickCollisionEn <= 1'b1;
            ballCorner <= topLeft;
            paddleCollisionCounter <= 4'b0;
            paddleWidth <= 10'd60;
            score <= 14'd0;
            balls <= 3'd5;
            brickBroken <= 1'b0;
        end
        
        else begin  // reset == 0
            if (gameInProgress) begin
                if (i_verticalPixel == 10'd524) begin  // Once-per-frame collision detection
                    case (ballState)
                        state_calcPotentialPos : begin
                            newBallX <= (ballXdirection) ? ballX + ballXvelocity : ballX - ballXvelocity;
                            newBallY <= (ballYdirection) ? ballY + ballYvelocity : ballY - ballYvelocity;
                            ballState <= nextBallState;
                        end

                        state_collisionCheck : begin
                            // Collision with left or right border
                            if ((newBallX <= i_leftBorderX || newBallX > i_rightBorderX - ballSize) && ballCorner == topLeft)
                                ballXdirection <= ~ballXdirection;

                            // Collision with top border
                            if (newBallY <= i_topBorderY && ballCorner == topLeft) begin
                                ballYdirection <= ~ballYdirection;
                                paddleCollisionEn <= 1'b1;
                                brickCollisionEn <= 1'b1;
                                paddleWidth <= 10'd30;  // Cut paddle width in half
                                ballSpeed <= fast;      // Double ball speed (if it is not already doubled)
                                if (ballSpeed == slow) begin
                                    ballXvelocity <= ballXvelocity * 10'd2;
                                    ballYvelocity <= ballYvelocity * 10'd2;
                                end
                            end

                            // Collision with paddle
                            if (newBallX > i_paddleX - ballSize && newBallX < i_paddleX + paddleWidth &&
                            newBallY >= i_paddleY - ballSize && newBallY < i_paddleY + i_paddleHeight &&
                            paddleCollisionEn && ballCorner == topLeft) begin
                                ballYdirection <= ~ballYdirection;
                                paddleCollisionEn <= 1'b0;
                                brickCollisionEn <= 1'b1;
                                paddleCollisionCounter <= paddleCollisionCounter + 3'b1;
                                // Ball goes left if it hits the left side of the paddle. Goes right if it hits the right side.
                                ballXdirection <= (newBallX + ballSize / 10'd2 - 1 <= i_paddleX + paddleWidth / 10'd2 - 1) ? left : right;
                                
                                if (paddleCollisionCounter == 4'd15) begin // change ball angle to wide
                                    ballXvelocity <= (ballSpeed == slow) ? 10'd3 : 10'd6;
                                    ballYvelocity <= (ballSpeed == slow) ? 10'd1 : 10'd2;
                                end
                                
                                else if (paddleCollisionCounter == 4'd5) begin  // Change ball angle to normal
                                    ballXvelocity <= (ballSpeed == slow) ? 10'd2 : 10'd4;
                                    ballYvelocity <= (ballSpeed == slow) ? 10'd2 : 10'd4;
                                end
                            end

                            // Collision with brick
                            if (brickPresent && brickCollisionEn) begin
                                brickCollisionEn <= 1'b0;
                                paddleCollisionEn <= 1'b1;
                                ballYdirection <= ~ballYdirection;
                                bricksPresent[brickIndex] <= 1'b0;
                                brickBroken <= 1'b1;
                                
                                if (brickPresent_ == 4'b0010 || brickPresent_ == 4'b0001) begin  // If brick is red or orange, double ball speed
                                    ballSpeed <= fast;
                                    if (ballSpeed == slow) begin
                                        ballXvelocity <= ballXvelocity * 10'd2;
                                        ballYvelocity <= ballYvelocity * 10'd2;
                                    end
                                end
                                    
                            end
                            
                            // Once we've checked all 4 corners of the ball for collision with a brick, we're ready to calculate the new ball position
                            if (ballCorner == botRight) begin
                                ballState <= state_calcPotentialPos;
                                nextBallState <= state_calcNewPos;
                                ballCorner <= topLeft;
                            end
                            
                            else begin
                                ballCorner <= ballCorner + 2'b01;
                            end
                        end     // state_collisionCheck

                        state_calcNewPos : begin
                            ballX <= newBallX;
                            ballY <= newBallY;
                            ballState <= state_ballMoved;
                        end
                        
                        state_ballMoved : begin
                            if (brickBroken) begin
                                score <= (score < 14'd9999) ? score + 14'd1 : 14'd0;
                                brickBroken <= 1'b0;
                            end
                            
                            if (bricksPresent == 128'hFFFF_0000_0000_0000_0000_0000_0000_0000) begin    // All bricks broken. Reset screen.
                                gameInProgress <= 1'b0;
                                ballY <= 10'd403;
                                bricksPresent <= 128'hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF;    
                                paddleWidth <= 10'd60;
                            end
                            
                            if (ballY >= 10'd500) begin    // Ball off bottom of screen. Reset ball.
                                gameInProgress <= 1'b0;
                                ballY <= 10'd403;
                                ballXvelocity <= 10'd2;
                                ballYvelocity <= 10'd2;
                                paddleCollisionCounter <= 4'b0;
                                paddleWidth <= 10'd60;
                                if (balls > 0)
                                    balls <= balls - 3'd1;
                            end
                        end
                    endcase
                end // if (i_verticalPixel == 10'd524)

                else if (i_verticalPixel == 10'd0) begin
                    ballState <= state_calcPotentialPos;
                    nextBallState <= state_collisionCheck;
                end
            end // if (gameInProgress)
            
            else begin // gameInProgress == 0
                if (i_leftClick && i_PS2Valid && i_PS2Ready && balls > 3'd0) begin  // Left mouse click; launch ball
                    gameInProgress <= 1'b1;
                    brickCollisionEn <= 1'b1;
                    ballYdirection <= up;
                    ballXdirection <= (clk_en_50MHz) ? left : right; // 50% chance for ball to go either left or right from launch
                    ballCorner <= topLeft;
                    ballXvelocity <= 10'd2;
                    ballYvelocity <= 10'd2;
                    ballSpeed <= slow;
                    paddleCollisionCounter <= 4'd0;
                    ballState <= state_calcPotentialPos;
                    nextBallState <= state_collisionCheck;
                    brickBroken <= 1'b0;
                end
                
                else
                    ballX <= i_paddleX + paddleWidth / 10'd2 - ballSize / 10'd2;
            end
        end
    end
    
endmodule