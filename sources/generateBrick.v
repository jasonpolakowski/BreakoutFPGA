// Take current pixel coordinate and output whether there is a brick present.
// If o_brickPresent == 0, there is no brick. Otherwise, the output corresponds
// to which color the brick should be.
module generateBrick(
    input [9:0]     i_horizontalPixel,
    input [9:0]     i_verticalPixel,
    input [9:0]     i_bricksLeftX,
    input [9:0]     i_bricksRightX,
    input [9:0]     i_bricksTopY,
    input [9:0]     i_bricksBottomY,
    input [127:0]   i_bricksPresent,
    output [6:0]    o_brickIndex,
    output [3:0]    o_brickPresent,
    output          o_gapPresent
    );
    
    localparam brickHeight = 10'd10;    // Height in pixels of a single brick
    localparam brickWidth = 10'd40;     // Width in pixels of a single brick
    // ------------------------------------------------------------------------------------
    // Determine row index for bricksPresent using vertical pixel coordinate
    wire [9:0] brickVerticalPixel = i_verticalPixel - i_bricksTopY;
    wire [7:0] curBrickRow;
    assign curBrickRow[0] = brickVerticalPixel >= 10'd0  && brickVerticalPixel < 10'd10;
    assign curBrickRow[1] = brickVerticalPixel >= 10'd10 && brickVerticalPixel < 10'd20;
    assign curBrickRow[2] = brickVerticalPixel >= 10'd20 && brickVerticalPixel < 10'd30;
    assign curBrickRow[3] = brickVerticalPixel >= 10'd30 && brickVerticalPixel < 10'd40;
    assign curBrickRow[4] = brickVerticalPixel >= 10'd40 && brickVerticalPixel < 10'd50;
    assign curBrickRow[5] = brickVerticalPixel >= 10'd50 && brickVerticalPixel < 10'd60;
    assign curBrickRow[6] = brickVerticalPixel >= 10'd60 && brickVerticalPixel < 10'd70;
    assign curBrickRow[7] = brickVerticalPixel >= 10'd70 && brickVerticalPixel < 10'd80;
    
    wire [2:0] brickRowIndex;
    assign brickRowIndex[0] = curBrickRow[1] || curBrickRow[3] || curBrickRow[5] || curBrickRow[7];
    assign brickRowIndex[1] = curBrickRow[2] || curBrickRow[3] || curBrickRow[6] || curBrickRow[7];
    assign brickRowIndex[2] = curBrickRow[4] || curBrickRow[5] || curBrickRow[6] || curBrickRow[7];

    // ------------------------------------------------------------------------------------
    // Determine column index for bricksPresent using horizontal pixel coordinate
    wire [9:0] brickHorizontalPixel = i_horizontalPixel - i_bricksLeftX;
    wire [15:0] curBrickCol;
    assign curBrickCol[0]  = brickHorizontalPixel >= 10'd0   && brickHorizontalPixel < 10'd40;
    assign curBrickCol[1]  = brickHorizontalPixel >= 10'd40  && brickHorizontalPixel < 10'd80;
    assign curBrickCol[2]  = brickHorizontalPixel >= 10'd80  && brickHorizontalPixel < 10'd120;
    assign curBrickCol[3]  = brickHorizontalPixel >= 10'd120 && brickHorizontalPixel < 10'd160;
    assign curBrickCol[4]  = brickHorizontalPixel >= 10'd160 && brickHorizontalPixel < 10'd200;
    assign curBrickCol[5]  = brickHorizontalPixel >= 10'd200 && brickHorizontalPixel < 10'd240;
    assign curBrickCol[6]  = brickHorizontalPixel >= 10'd240 && brickHorizontalPixel < 10'd280;
    assign curBrickCol[7]  = brickHorizontalPixel >= 10'd280 && brickHorizontalPixel < 10'd320;
    assign curBrickCol[8]  = brickHorizontalPixel >= 10'd320 && brickHorizontalPixel < 10'd360;
    assign curBrickCol[9]  = brickHorizontalPixel >= 10'd360 && brickHorizontalPixel < 10'd400;
    assign curBrickCol[10] = brickHorizontalPixel >= 10'd400 && brickHorizontalPixel < 10'd440;
    assign curBrickCol[11] = brickHorizontalPixel >= 10'd440 && brickHorizontalPixel < 10'd480;
    assign curBrickCol[12] = brickHorizontalPixel >= 10'd480 && brickHorizontalPixel < 10'd520;
    assign curBrickCol[13] = brickHorizontalPixel >= 10'd520 && brickHorizontalPixel < 10'd560;
    
    wire [3:0] brickColIndex;
    assign brickColIndex[0] = curBrickCol[1] || curBrickCol[3] || curBrickCol[5] || curBrickCol[7]
                           || curBrickCol[9] || curBrickCol[11] || curBrickCol[13] || curBrickCol[15];
                           
    assign brickColIndex[1] = curBrickCol[2] || curBrickCol[3] || curBrickCol[6] || curBrickCol[7]
                           || curBrickCol[10] || curBrickCol[11] || curBrickCol[14] || curBrickCol[15];
                           
    assign brickColIndex[2] = curBrickCol[4] || curBrickCol[5] || curBrickCol[6] || curBrickCol[7]
                           || curBrickCol[12] || curBrickCol[13] || curBrickCol[14] || curBrickCol[15];
                           
    assign brickColIndex[3] = curBrickCol[8] || curBrickCol[9] || curBrickCol[10] || curBrickCol[11]
                           || curBrickCol[12] || curBrickCol[13] || curBrickCol[14] || curBrickCol[15];
                           
    wire [6:0] brickIndex;
    assign o_brickIndex = brickIndex;
    assign brickIndex[2:0] = brickRowIndex;
    assign brickIndex[6:3] = brickColIndex;
    
    // ------------------------------------------------------------------------------------
    // Logic to determine if brick is present and in which color  
    wire curBrickPresent = i_bricksPresent[brickIndex]; 
    
    wire displayBrickVertical = i_verticalPixel >= i_bricksTopY && i_verticalPixel <= i_bricksBottomY;
    wire displayBrickHorizontal = i_horizontalPixel >= i_bricksLeftX && i_horizontalPixel <= i_bricksRightX;
    wire displayBrick = displayBrickVertical && displayBrickHorizontal && curBrickPresent;
    
    wire gap_vertical = brickVerticalPixel % brickHeight == 10'd0 || brickVerticalPixel % brickHeight == 10'd9;
    wire gap_horizontal = brickHorizontalPixel % brickWidth == 10'd0 || brickHorizontalPixel % brickWidth == 10'd39;
    assign o_gapPresent = gap_vertical || gap_horizontal;
           
    assign o_brickPresent[0] = (curBrickRow[0] || curBrickRow[1]) && displayBrick;
    assign o_brickPresent[1] = (curBrickRow[2] || curBrickRow[3]) && displayBrick;
    assign o_brickPresent[2] = (curBrickRow[4] || curBrickRow[5]) && displayBrick;
    assign o_brickPresent[3] = (curBrickRow[6] || curBrickRow[7]) && displayBrick;
    
    // o_brickPresent == 4'b0000 : no brick present
    // o_brickPresent == 4'b0001 : brick should be red
    // o_brickPresent == 4'b0010 : brick should be orange
    // o_brickPresent == 4'b0100 : brick should be green
    // o_brickPresent == 4'b1000 : brick should be yellow
    // default (unused)          : brick should be white
endmodule
