`timescale 1ns / 1ps

module Top_Mod(
    input clk, BTNC,
    inout TMP_SDA,
    output TMP_SCL,
    output [6:0] sseg,
    output [7:0] AN
    );
    
    // wires
    wire newClk;
    wire sda_dir;
    wire [7:0] t_data;
    
    // slow clock generation: 200kHz
    ClkGen200kHz slowClk(.clk(clk),
                         .resetSW(BTNC),
                         .outsignal(newClk));
    
    // i2c Master module
    I2C_Master i2cBus(.clk(newClk),
                      .reset(BTNC),
                      .SDA(TMP_SDA),
                      .SDA_dir(sda_dir),
                      .SCL(TMP_SCL),
                      .Temp_data(t_data));       
    
    // sseg controller
    assign AN[7:4] = 4'b1111;
    sseg_controller sseg_display(.clk(clk),
                                 .Temp_data(t_data),
                                 .sseg(sseg),
                                 .AN(AN[3:0]));                                
endmodule
