// Generates horizontal and vertical sync pulses for a 640x480p 59Hz resolution
module VGA_controller( 
    input               i_clk,
    input               i_reset,
    output reg          o_HS               = 1'b1,
    output reg          o_VS               = 1'b1,
    output              o_displayEnable,                // Bit is high during display time. Low during porches or retrace.
    output reg [9:0]    o_horizontalPixel  = 10'd0,     // Current horizontal pixel from 0 - 799. Pixels 0 - 639 (inclusive) get displayed.
    output reg [9:0]    o_verticalPixel    = 10'd0      // Current vertical pixel from 0 - 524. Pixels 0 - 479 (inclusive) get displayed.
    );
    
    // ------------------------------------------------------------------------------------
    // Reset logic. Internal reset starts high and gets set low on first rising edge of i_clk
    reg internal_reset = 1'b1;
    wire reset;
    assign reset = internal_reset || i_reset;
    
    // ------------------------------------------------------------------------------------
    // Generate 25 MHz pixel clock from 100 MHz input clock
    reg [1:0] counter_25MHz = 2'b00;
    reg clock_en_25MHz = 1'b0;
    wire pixelClk = clock_en_25MHz;
    always @ (posedge i_clk, posedge reset) begin 
        if (reset) begin
            counter_25MHz <= 2'b00;
            clock_en_25MHz <= 1'b0;
            internal_reset <= 1'b0;
            end
        else begin
            counter_25MHz <= counter_25MHz + 2'b01;
            clock_en_25MHz <= counter_25MHz == 2'b11;
        end
    end
    
    // ------------------------------------------------------------------------------------
    // Logic for controlling VGA signals
    reg horizontalEnable = 1'b1;
    reg verticalEnable = 1'b1;
    assign o_displayEnable = horizontalEnable && verticalEnable;
    
    // localparams based on 640x480p 59Hz resolution
    localparam displayWindow        = 10'd0;
    localparam horizontalFrontPorch = 10'd639;
    localparam horizontalRetrace    = 10'd655;
    localparam horizontalBackPorch  = 10'd751;
    localparam horizontalMax        = 10'd799;
    localparam verticalFrontPorch   = 10'd479;
    localparam verticalRetrace      = 10'd489;
    localparam verticalBackPorch    = 10'd491;
    localparam verticalMax          = 10'd524;
    
    reg [1:0] pixelClk_state = 2'b11;       // State variable for pixelClk to avoid crossing clock domains
    localparam risingEdge = 2'b01;          // pixelClk_state == 2'b01 indicates rising edge of the pixel clock
    
    always @ (posedge i_clk, posedge reset) begin
        pixelClk_state <= (reset) ? 2'b11 : {pixelClk_state[0], pixelClk};
    
        if (reset) begin
            o_horizontalPixel   <= 10'd0;
            o_verticalPixel     <= 10'd0;
            horizontalEnable    <= 1'b1;
            verticalEnable      <= 1'b1;
            o_HS                <= 1'b1;
            o_VS                <= 1'b1;
        end
        
        else if (pixelClk_state == risingEdge) begin 
            o_horizontalPixel <= (o_horizontalPixel == horizontalMax) ? 10'd0 : o_horizontalPixel + 10'd1;
            case (o_horizontalPixel)
                horizontalMax        :  horizontalEnable    <= 1'b1;
                horizontalFrontPorch :  horizontalEnable    <= 1'b0;
                horizontalRetrace    :  o_HS                <= 1'b0;
                horizontalBackPorch  :  o_HS                <= 1'b1;
            endcase
            
            if (o_horizontalPixel == horizontalMax) begin // Executes once per line
                o_verticalPixel <= (o_verticalPixel == verticalMax) ? 10'd0 : o_verticalPixel + 10'd1;
                case (o_verticalPixel) 
                    verticalMax        :    verticalEnable  <= 1'b1;
                    verticalFrontPorch :    verticalEnable  <= 1'b0;
                    verticalRetrace    :    o_VS            <= 1'b0;
                    verticalBackPorch  :    o_VS            <= 1'b1;
                endcase 
            end
        end
    end
    
endmodule