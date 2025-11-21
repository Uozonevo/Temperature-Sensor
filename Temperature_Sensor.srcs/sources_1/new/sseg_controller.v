`timescale 1ns / 1ps

module sseg_controller(
    input clk,
    input [7:0] Temp_data,
    output reg [6:0] sseg,
    output reg [3:0] AN
    );
    
    parameter zero  = 7'b1000000;   
    parameter one   = 7'b1111001;   
    parameter two   = 7'b0100100;
    parameter three = 7'b0110000;
    parameter four  = 7'b0011001;
    parameter five  = 7'b0010010;
    parameter six   = 7'b0000010;
    parameter seven = 7'b1111000;
    parameter eight = 7'b0000000;
    parameter nine  = 7'b0010000;
    parameter deg   = 7'b0011100;   // degree symbol
    parameter C     = 7'b1000110;
    
    // binary to BCD conversion
    wire [3:0] tens, ones;
    assign tens = Temp_data / 10;   // upper digit
    assign ones = Temp_data % 10;    // lower digit
    
    // to select each digit in turn
    reg [1:0] anode_select;
    reg [16:0] anode_timer;
    
    always@(posedge clk)
    begin
        if(anode_timer == 99_999)
        begin
            anode_timer <= 0;
            anode_select <= anode_select + 1;
        end
        else anode_timer <= anode_timer + 1;
    end
    
    always@(anode_select)
    begin
        case(anode_select)
            2'b00:  AN = 4'b1110;
            2'b01:  AN = 4'b1101;
            2'b10:  AN = 4'b1011;
            2'b11:  AN = 4'b0111;
        endcase
    end
    
    always@(*)
    begin
        case(anode_select)
            2'b00:  sseg = C;
            2'b01:  sseg = deg;
            2'b10: begin
                    case(ones)
                        4'b0000: sseg = zero;
                        4'b0001: sseg = one;
                        4'b0010: sseg = two;
                        4'b0011: sseg = three;
                        4'b0100: sseg = four;
                        4'b0101: sseg = five;
                        4'b0110: sseg = six;
                        4'b0111: sseg = seven;
                        4'b1000: sseg = eight;
                        4'b1001: sseg = nine;
                   endcase
                   end
            2'b11: begin
                    case(tens)
                        4'b0000: sseg = zero;
                        4'b0001: sseg = one;
                        4'b0010: sseg = two;
                        4'b0011: sseg = three;
                        4'b0100: sseg = four;
                        4'b0101: sseg = five;
                        4'b0110: sseg = six;
                        4'b0111: sseg = seven;
                        4'b1000: sseg = eight;
                        4'b1001: sseg = nine;
                   endcase
                   end
        endcase
    end

endmodule
