// Provide the VGA output signal for the game.
// Most of the game "code" is contained within this module and its submodules.
module breakout_videogen(
    input               i_clk,              // 100 MHz system clock
    input               i_reset,            // Manual reset
    input               i_PS2Clk,           // PS/2 clock signal
    input               i_PS2Data,          // PS/2 data signal. Used for mouse to control paddle
    output [2:0]        o_balls,            // Number of lives remaining
    output [13:0]       o_score,            // Number of bricks broken in current game
    output              o_HS,               // Horizontal sync signal for VGA video output
    output              o_VS,               // Vertical sync signal for VGA video output
    output reg [3:0]    o_vgaRed    = 4'b0, // Intensity of color red for current pixel. == 4'b0000 during porches and retrace
    output reg [3:0]    o_vgaGreen  = 4'b0, // Intensity of color green for current pixel. == 4'b0000 during porches and retrace
    output reg [3:0]    o_vgaBlue   = 4'b0  // Intensity of color blue for current pixel. == 4'b0000 during porches and retrace
    );
    
    // ------------------------------------------------------------------------------------
    // Wires and registers used in this module
    wire borderPresent, ballPresent, paddlePresent;
    
    // brickPresent == 4'b0000 : no brick present
    // brickPresent == 4'b0001 : brick should be red
    // brickPresent == 4'b0010 : brick should be orange
    // brickPresent == 4'b0100 : brick should be green
    // brickPresent == 4'b1000 : brick should be yellow
    // default (unused)        : brick should be white
    wire [3:0] brickPresent;
    wire gapPresent;                    // == 1 if current pixel lies on gap between bricks. == 0 otherwise
    
    wire [8:0] mouseXmovement;          // Horizontal movement in pixels by the mouse since the last PS/2 packet 
    wire leftClick;                     // Indicated whether the left mouse button was depressed in the last PS/2 packet
    wire PS2Valid, PS2Ready;            // Indicates the current mouseXmovement value is validated and ready to use
    
    reg [9:0] leftBorderX   = 10'd38;   // Horizontal coordinate of right edge of left screen border
    reg [9:0] rightBorderX  = 10'd601;  // Horizontal coordinate of left edge of right screen border
    reg [9:0] topBorderY    = 10'd14;   // Vertical coordinate of bottom edge of top screen border
    
    wire [9:0] paddleX;                 // Horizontal coordinate of left edge of paddle
    wire [9:0] paddleY;                 // Vertical coordinate of top of paddle
    wire [9:0] paddleWidth;             // Width in pixels of the paddle
    wire [9:0] paddleHeight;            // Height in pixels of the paddle
    
    wire [9:0] ballY;                   // Vertical coordinate of top of ball
    wire [9:0] ballX;                   // Horizontal coordinate of left edge of ball
    wire [9:0] ballSize;                // Edge length in pixels of the (square) ball
    
    reg [9:0] bricksLeftX    = 10'd40;   // Horizontal coordinate of left edge of leftmost column of bricks
    reg [9:0] bricksRightX   = 10'd599;  // Horizontal coordinate of right edge of rightmost column of bricks
    reg [9:0] bricksTopY     = 10'd80;   // Vertical coordinate of top edge of top row of bricks
    reg [9:0] bricksBottomY  = 10'd159;  // Vertical coordinate of bottom edge of bottom row of bricks
    
    // bricksPresent represents the 8 row x 14 column array of bricks. We can directly index a brick
    // as brickPresent[BBBBAAA], where the 4'BBBB represents the column and 3'bAAA represent the row.
    // This allows us to check which bricks have been broken and which are still present.
    wire [127:0] bricksPresent;
    
    // ------------------------------------------------------------------------------------
    // Generate Hsync, and Vsync signals for a 640 x 480 59Hz resolution.
    // Generate displayEnable signal.
    // Increment horizontalPixel and verticalPixel counters on the rising edge of the pixel clock
    wire displayEnable;             // Bit is high during display time. Low during porches or retrace.
    wire [9:0] horizontalPixel;     // Current horizontal pixel from 0 - 799. Pixels 0 - 639 (inclusive) get displayed.
    wire [9:0] verticalPixel;       // Current vertical pixel from 0 - 524. Pixels 0 - 479 (inclusive) get displayed.
    
    VGA_controller VGAcontroller(
        .i_clk(i_clk),
        .i_reset(i_reset),
        .o_HS(o_HS),
        .o_VS(o_VS),
        .o_displayEnable(displayEnable),
        .o_horizontalPixel(horizontalPixel),
        .o_verticalPixel(verticalPixel)
    );
    
    // ------------------------------------------------------------------------------------
    // Convert serial PS/2 input into usable mouse input values
    
    // I created this mouse controller as a module I could add to any project that needs mouse
    // input, so some outputs (vertical movement and right click) are not used in this project.
    PS2_mouse_controller_top PS2MouseController(
        .i_clk(i_clk),
        .i_PS2Clk(i_PS2Clk),
        .i_PS2Data(i_PS2Data),
        .i_reset(i_reset),
        .o_mouseXmovement(mouseXmovement),
        .o_mouseYmovement(),                // Not used in this project
        .o_mouseLeftClick(leftClick),
        .o_mouseRightClick(),               // Not used in this project
        .o_valid(PS2Valid),
        .o_ready(PS2Ready)
    );
    
    // ------------------------------------------------------------------------------------
    // Generate video for game
   
    // Takes current pixel from VGA controller and outputs o_borderPresent == 1 if
    // the current pixel lies on the screen border and o_borderPresent == 0 otherwise.
    generateBorder borderGen(
        .i_horizontalPixel(horizontalPixel),
        .i_verticalPixel(verticalPixel),
        .i_leftBorderX(leftBorderX),
        .i_rightBorderX(rightBorderX),
        .i_topBorderY(topBorderY),
        .o_borderPresent(borderPresent)
    );
    
    // Uses de-serialized PS/2 mouse movement data to calculate paddle position.
    // Takes current pixel form VGA controller and outputs o_paddlePresent == 1
    // if current pixel lies on paddle and o_paddlePresent == 0 otherwise.
    generatePaddle paddleGen(
        .i_clk(i_clk),
        .i_horizontalPixel(horizontalPixel),
        .i_verticalPixel(verticalPixel),
        .i_mouseXmovement(mouseXmovement),
        .i_leftBorderX(leftBorderX),
        .i_rightBorderX(rightBorderX),
        .i_paddleWidth(paddleWidth),
        .i_PS2Valid(PS2Valid),
        .i_PS2Ready(PS2Ready),
        .i_reset(i_reset),
        .o_paddleX(paddleX),
        .o_paddleY(paddleY),
        .o_paddleHeight(paddleHeight),
        .o_paddlePresent(paddlePresent)
    );
    
    // Takes current pixel from VGA controller and outputs o_ballPresent == 1
    // if the current pixel lies on the ball and o_ballPresent == 0 otherwise.
    generateBall ballGen(
        .i_ballX(ballX),
        .i_ballY(ballY),
        .i_ballSize(ballSize),
        .i_horizontalPixel(horizontalPixel),
        .i_verticalPixel(verticalPixel),
        .o_ballPresent(ballPresent)
    );
    
    // Takes current pixel from VGA controller as well as memory containing the bricks
    // and outputs whether the current pixel lies on a brick and what color that brick should be.
    generateBrick brickGen(
        .i_horizontalPixel(horizontalPixel),
        .i_verticalPixel(verticalPixel),
        .i_bricksLeftX(bricksLeftX),
        .i_bricksRightX(bricksRightX),
        .i_bricksTopY(bricksTopY),
        .i_bricksBottomY(bricksBottomY),
        .i_bricksPresent(bricksPresent),
        .o_brickIndex(),                    // This module is also used in collision detection, where this output is used.
        .o_brickPresent(brickPresent),
        .o_gapPresent(gapPresent)
    );
    
    // Detects collision between the ball and the screen border, bricks, or paddle.
    // Handles ball movement and brick destruction.
    // Most of the actual game code is contained in here.
    collisionDetect detectCollision(
        .i_clk(i_clk),
        .i_reset(i_reset),
        .i_leftClick(leftClick),
        .i_PS2Valid(PS2Valid),
        .i_PS2Ready(PS2Ready),
        .i_verticalPixel(verticalPixel),
        .i_leftBorderX(leftBorderX),
        .i_rightBorderX(rightBorderX),
        .i_topBorderY(topBorderY),
        .i_paddleX(paddleX),
        .i_paddleY(paddleY),
        .i_paddleHeight(paddleHeight),
        .i_bricksLeftX(bricksLeftX),
        .i_bricksRightX(bricksRightX),
        .i_bricksBottomY(bricksBottomY),
        .i_bricksTopY(bricksTopY),
        .o_ballX(ballX),
        .o_ballY(ballY),
        .o_ballSize(ballSize),
        .o_paddleWidth(paddleWidth),
        .o_balls(o_balls),
        .o_score(o_score),
        .o_bricksPresent(bricksPresent)
    );
    
    // Logic for display output
    always @ (posedge i_clk) begin    
        if (displayEnable) begin
        
            if (ballPresent & o_balls > 3'd0) begin   // Ball turns invisible when out of lives
                o_vgaRed    <= 4'b0000;
                o_vgaGreen  <= 4'b1111;
                o_vgaBlue   <= 4'b1111;
            end
            
            else if (paddlePresent) begin
                o_vgaRed    <= 4'b1111;
                o_vgaGreen  <= (o_balls > 3'd0) ? 4'b1111 : 4'b0000;  // Paddle is yellow during game, turns red when out of lives
                o_vgaBlue   <= 4'b0000;
            end
            
            else if (|brickPresent && !gapPresent) begin
                case (brickPresent)
                    4'b0001 : begin // Brick is red
                        o_vgaRed    <= 4'b1111;
                        o_vgaGreen  <= 4'b0000;
                        o_vgaBlue   <= 4'b0000;
                    end
                    
                    4'b0010 : begin // Brick is orange
                        o_vgaRed    <= 4'b1111;
                        o_vgaGreen  <= 4'b1000;
                        o_vgaBlue   <= 4'b0000;
                    end
                    
                    4'b0100 : begin // Brick is green
                        o_vgaRed    <= 4'b0000;
                        o_vgaGreen  <= 4'b1111;
                        o_vgaBlue   <= 4'b0000;
                    end
                    
                    4'b1000 : begin // Brick is yellow
                        o_vgaRed    <= 4'b1111;
                        o_vgaGreen  <= 4'b1111;
                        o_vgaBlue   <= 4'b0000;
                    end
                    
                    default : begin // Brick is white (unused -- for debugging only)
                        o_vgaRed    <= 4'b1111;
                        o_vgaGreen  <= 4'b1111;
                        o_vgaBlue   <= 4'b1111;
                    end
                endcase
            end
            
            else if (borderPresent) begin
                o_vgaRed    <= 4'b1111;
                o_vgaGreen  <= 4'b1111;
                o_vgaBlue   <= 4'b1111;
            end
            
            else begin // No game element present. Display black background.
                o_vgaRed    <= 4'b0000;
                o_vgaGreen  <= 4'b0000;
                o_vgaBlue   <= 4'b0000;
            end
        end
        
        else begin // displayEnable == 0 -- Retrace or porch
            o_vgaRed    <= 4'b0000;
            o_vgaGreen  <= 4'b0000;
            o_vgaBlue   <= 4'b0000;
        end
    end
    
    // ------------------------------------------------------------------------------------
    // Reset logic
    reg internal_reset = 1'b1;
    wire reset = internal_reset || i_reset;
    always @ (posedge i_clk, posedge reset) begin
        if (reset) begin
            internal_reset  <= 1'b0;
            leftBorderX     <= 10'd38;
            rightBorderX    <= 10'd601; 
            topBorderY      <= 10'd14;                                
            bricksLeftX     <= 10'd40;
            bricksRightX    <= 10'd599;
            bricksTopY      <= 10'd80;
            bricksBottomY   <= 10'd159;
        end
    end
    
endmodule