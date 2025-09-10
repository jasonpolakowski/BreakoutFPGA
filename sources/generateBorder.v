// Takes the current horizontal and vertical pixel and outputs whether the
// current pixel lies on the screen border.
module generateBorder(
    input [9:0] i_horizontalPixel,
    input [9:0] i_verticalPixel,
    input [9:0] i_leftBorderX,      // == 10'd39. Horizontal coordinate of right edge of left screen border
    input [9:0] i_rightBorderX,     // == 10'd600. Horizontal coordinate of left edge of right screen border
    input [9:0] i_topBorderY,       // == 10'd19. Vertical coordinate of bottom edge of top screen border
    output      o_borderPresent
    );
    
    assign o_borderPresent = i_horizontalPixel <= i_leftBorderX || 
    i_horizontalPixel >= i_rightBorderX || i_verticalPixel <= i_topBorderY;
            
endmodule