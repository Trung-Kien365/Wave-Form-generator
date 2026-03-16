`timescale 1ns/1ps

module tb_wave_generator;

    // Khai báo tín hiệu Input (dạng reg)
    reg clk;
    reg rst_n;
    reg enable_i2c;
    reg [1:0] freq_turn;
    reg [2:0] i_select_wave;
    reg i_noise;
    reg [2:0] sw_gain;

    // Khai báo tín hiệu Output (dạng wire)
    wire aud_mclk;
    wire aud_bclk;
    wire [23:0] digital_value;
    wire [11:0] o_phase;
    wire daclrc;
    wire o_scl;
    wire dacdat;

    wire o_sda;
    pullup(o_sda);

    wave_generator uut (
        .clk(clk),
        .rst_n(rst_n),
				.o_phase(o_phase),
        .enable_i2c(enable_i2c),
        .freq_turn(freq_turn),
        .i_select_wave(i_select_wave),
        .i_noise(i_noise),
        .sw_gain(sw_gain),
        .aud_mclk(aud_mclk),
        .aud_bclk(aud_bclk),
        .digital_value(digital_value),
        .daclrc(daclrc),
        .o_scl(o_scl),
        .o_sda(o_sda),
        .dacdat(dacdat)
    );

    initial begin
      $dumpfile("waves.vcd");
      $dumpvars(0, tb_wave_generator);    
    end 

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin
        // 1. Khởi tạo
        rst_n = 0;
        enable_i2c = 0;
        freq_turn = 2'b10;
        i_select_wave = 3'b000; 
        i_noise = 0;            
        sw_gain = 3'b000;

        #100;
        rst_n = 1;

        #200;
        enable_i2c = 1;

        
        #1000000; 
        enable_i2c = 0;
				
				#3000000;
				i_select_wave = 3'b001;

        #3000000;
				i_select_wave = 3'b010; 
				
        #3000000;
				i_select_wave = 3'b011; 
				
				#3000000;
				i_select_wave = 3'b100; 


        #3000000;
        i_select_wave = 3'b000; 
				
        i_noise = 1;
				
        sw_gain = 3'b010; 
        #2000000;

        $finish;
    end

endmodule