// Takes PS/2 clock signal and data line and de-serializes data into 4 11-bit words. 
// Outputs o_ready == 1 when a full 44-bit packet has been received.

module PS2_data_receive(
    input               i_clk,
    input               i_PS2Clk,
    input               i_PS2Data,
    input               i_reset,
    output [10:0]       o_word0,
    output [10:0]       o_word1,
    output [10:0]       o_word2,
    output [10:0]       o_word3,
    output              o_ready
    );
    
    // ----------------------------------------------------------------------------------------
    // De-serialize PS/2 input. When reset is not asserted, the PS/2 data line will be sampled on
    // the falling edge of the PS/2 clock and put into PS2Packet[PS2Index]. PS2Index is initialized
    // to 0, and increments on each falling edge of the PS/2 clock. When PS2Index == 43, all 44 bits
    // have been loaded into PS2Packet, so PS2Index is reset to 0 and ready is asserted.
    reg [5:0]   PS2Index = 6'd0;
    reg [43:0]  PS2Packet = 44'd0;
    reg         ready = 1'b0;   
    
    // We sample PS2Clk on the 100MHz FPGA clock to avoid crossing clock domains.
    // PS2Clk_state[1] == last sampled clk value. PS2Clk_state[0] == current sampled clk value.
    // PS2Clk_state == 2'b10 indicates a falling edge.
    reg [1:0] PS2Clk_state = 2'b11;
    localparam fallingEdge = 2'b10; 
    
    always @ (posedge i_clk) begin
        if (i_reset) begin          // Reset to initialize values
            PS2Clk_state <= 2'b11;
            PS2Index <= 6'd0;
            PS2Packet <= 44'd0;
            ready <= 1'b0;
        end
        
        else begin
            PS2Clk_state <= {PS2Clk_state[0], i_PS2Clk};    // Sample PS/2 clock
            
            if (PS2Clk_state == fallingEdge) begin
                PS2Packet[PS2Index] <= i_PS2Data;
                PS2Index <= (PS2Index == 6'd43) ? 6'd0 : PS2Index + 6'd1;
                ready <= (PS2Index == 6'd43) ? 1'b1 : 1'b0;
            end
        end
    end
    
    // ----------------------------------------------------------------------------------------
    // Assign outputs
    assign o_word0 = PS2Packet[10:0];
    assign o_word1 = PS2Packet[21:11];
    assign o_word2 = PS2Packet[32:22];
    assign o_word3 = PS2Packet[43:33];
    assign o_ready = ready;
    
endmodule
