`timescale 1ns / 1ps

module I2C_Master(
    input clk, 
    input reset,
    inout SDA,              // bi-directional register
    output SDA_dir,
    output SCL,
    output [7:0] Temp_data
    );
    
    // generate 10kHz clk from 200kHz clock
    // 200_000/(2*10_000) = 10
    reg [3:0] counter;
    reg clk_reg = 1'b1;
    
    always@(posedge clk, posedge reset)
    if(reset) begin
        counter = 1'b0;
        clk_reg = 1'b0;
    end
    else 
        if(counter == 9) begin
            counter <= 1'b0;
            clk_reg <= ~clk_reg;
        end
        else counter <= counter + 1;
    
    // set value of i2c SCL signal to the temp sensor
    assign SCL = clk_reg;
    
    // signal declarations
    parameter [7:0] sensor_address_plus_read = 8'b1001_0111;    // 0x97 (0x4B + 1-bit)
    reg [7:0] tMSB = 8'b0;
    reg [7:0] tLSB = 8'b0;
    //wire i_bit;
    reg o_bit = 1'b1;                                           // output bit to SDA
    reg [11:0] count = 12'b0;                                   // state machine synchronizing counter
    reg [7:0] Temp_data_reg;
    
    // state declarations - need 28 states
    localparam [4:0] POWER_UP   = 5'h00,
                     START      = 5'h01,
                     SEND_ADDR6 = 5'h02,
                     SEND_ADDR5 = 5'h03,
                     SEND_ADDR4 = 5'h04,
                     SEND_ADDR3 = 5'h05,
                     SEND_ADDR2 = 5'h06,
                     SEND_ADDR1 = 5'h07,
                     SEND_ADDR0 = 5'h08,
                     SEND_RW    = 5'h09,
                     REC_ACK    = 5'h0A,
                     REC_MSB7   = 5'h0B,
                     REC_MSB6   = 5'h0C,
                     REC_MSB5   = 5'h0D,
                     REC_MSB4   = 5'h0E,
                     REC_MSB3   = 5'h0F,
                     REC_MSB2   = 5'h10,
                     REC_MSB1   = 5'h11,
                     REC_MSB0   = 5'h12,
                     SEND_ACK   = 5'h13,
                     REC_LSB7   = 5'h14,
                     REC_LSB6   = 5'h15,
                     REC_LSB5   = 5'h16,
                     REC_LSB4   = 5'h17,
                     REC_LSB3   = 5'h18,
                     REC_LSB2   = 5'h19,
                     REC_LSB1   = 5'h1A,
                     REC_LSB0   = 5'h1B,
                     NACK       = 5'h1C;

    // state register
    reg [4:0] state_reg = POWER_UP;
     
    //state machine logic
    always@(posedge clk, posedge reset)
    begin
        if(reset) begin
            state_reg <= START;
            count <= 12'd2000;
        end
        else begin
            count <= count + 1;
            case(state_reg) 
                POWER_UP    : begin
                                if(count == 12'd1999)
                                    state_reg <= START;
                end
                START       : begin
                                if(count == 12'd2004)
                                    o_bit <= 1'b0;
                                if(count == 12'd2013)
                                    state_reg <= SEND_ADDR6;
                end 
                SEND_ADDR6  : begin
                                o_bit <= sensor_address_plus_read[7];
                                if(count == 12'd2033)
                                    state_reg <= SEND_ADDR5;
                end
                SEND_ADDR5  : begin
                                o_bit <= sensor_address_plus_read[6];
                                if(count == 12'd2053)
                                    state_reg <= SEND_ADDR4;
                end
                SEND_ADDR4  : begin
                                o_bit <= sensor_address_plus_read[5];
                                if(count == 12'd2073)
                                    state_reg <= SEND_ADDR3;
                end
                SEND_ADDR3  : begin
                                o_bit <= sensor_address_plus_read[4];
                                if(count == 12'd2093)
                                    state_reg <= SEND_ADDR2;
                end
                SEND_ADDR2  : begin
                                o_bit <= sensor_address_plus_read[3];
                                if(count == 12'd2113)
                                    state_reg <= SEND_ADDR1;
                end
                SEND_ADDR1  : begin
                                o_bit <= sensor_address_plus_read[2];
                                if(count == 12'd2133)
                                    state_reg <= SEND_ADDR0;
                end
                SEND_ADDR0  : begin
                                o_bit <= sensor_address_plus_read[1];
                                if(count == 12'd2153)
                                    state_reg <= SEND_RW;
                end
                SEND_RW     : begin
                                o_bit <= sensor_address_plus_read[0];
                                if(count == 12'd2164)
                                    state_reg <= REC_ACK;
                end
                REC_ACK     : begin
                                if(count == 12'd2189)
                                    state_reg <= REC_MSB7;
                end
                REC_MSB7    : begin
                                tMSB[7] <= i_bit;
                                if(count == 12'd2209)
                                    state_reg <= REC_MSB6;
                end
                REC_MSB6    : begin
                                tMSB[6] <= i_bit;
                                if(count == 12'd2229)
                                    state_reg <= REC_MSB5;
                end
                REC_MSB5    : begin
                                tMSB[5] <= i_bit;
                                if(count == 12'd2249)
                                    state_reg <= REC_MSB4;
                end
                REC_MSB4    : begin
                                tMSB[4] <= i_bit;
                                if(count == 12'd2269)
                                    state_reg <= REC_MSB3;
                end
                REC_MSB3    : begin
                                tMSB[3] <= i_bit;
                                if(count == 12'd2289)
                                    state_reg <= REC_MSB2;
                end
                REC_MSB2    : begin
                                tMSB[2] <= i_bit;
                                if(count == 12'd2309)
                                    state_reg <= REC_MSB1;
                end
                REC_MSB1    : begin
                                tMSB[1] <= i_bit;
                                if(count == 12'd2329)
                                    state_reg <= REC_MSB0;
                end
                REC_MSB0    : begin
                                o_bit <= 1'b1;
                                tMSB[0] <= i_bit;
                                if(count == 12'd2349)
                                    state_reg <= SEND_ACK;
                end
                SEND_ACK    : begin
                                if(count == 12'd2369)
                                    state_reg <= REC_LSB7;
                end
                REC_LSB7    : begin
                                tLSB[7] <= i_bit;
                                if(count == 12'd2389)
                                    state_reg <= REC_LSB6;
                end
                REC_LSB6    : begin
                                tLSB[6] <= i_bit;
                                if(count == 12'd2409)
                                    state_reg <= REC_LSB5;
                end
                REC_LSB5    : begin
                                tLSB[5] <= i_bit;
                                if(count == 12'd2429)
                                    state_reg <= REC_LSB4;
                end
                REC_LSB4    : begin
                                tLSB[4] <= i_bit;
                                if(count == 12'd2449)
                                    state_reg <= REC_LSB3;
                end
                REC_LSB3    : begin
                                tLSB[3] <= i_bit;
                                if(count == 12'd2469)
                                    state_reg <= REC_LSB2;
                end
                REC_LSB2    : begin
                                tLSB[2] <= i_bit;
                                if(count == 12'd2489)
                                    state_reg <= REC_LSB1;
                end
                REC_LSB1    : begin
                                tLSB[1] <= i_bit;
                                if(count == 12'd2509)
                                    state_reg <= REC_LSB0;
                end
                REC_LSB0    : begin
                                o_bit <= 1'b1;
                                tLSB[0] <= i_bit;
                                if(count == 12'd2529)
                                    state_reg <= NACK;
                end
                NACK        : begin
                                if(count == 12'd2559) begin
                                    count <= 12'd0000;
                                    state_reg <= START;
                                end
                end
                default: state_reg <= START;
            endcase
        end
    end  
    
    // buffer for temp data
    always@(posedge clk)
    if(state_reg == NACK) 
        Temp_data_reg <= { tMSB[6:0], tLSB[7] };
    
    // control direction of SDA bidirection inout signal
    assign SDA_dir = (state_reg == POWER_UP || state_reg == START || state_reg == SEND_ADDR6
                      || state_reg == SEND_ADDR5 || state_reg == SEND_ADDR4 || state_reg == SEND_ADDR3
                      || state_reg == SEND_ADDR2 || state_reg == SEND_ADDR1 || state_reg == SEND_ADDR0
                      || state_reg == SEND_RW || state_reg == SEND_ACK || state_reg == NACK) ? 1 : 0;
   
   // set the value of SDA for output - master to sensor
   assign SDA = SDA_dir ? o_bit : 1'bz;       
   
   // set the value of SDA for input - sensor to master
   assign i_bit = SDA; 
   
   // output temp_data
   assign Temp_data = Temp_data_reg;          
                     
endmodule
