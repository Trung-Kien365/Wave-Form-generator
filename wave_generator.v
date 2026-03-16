module wave_generator(
  input  wire         clk,
  input  wire         rst_n,          // KEY[0]
  input  wire         enable_i2c,     // KEY[1]
	input  wire  [ 1:0] freq_turn,      // SW[8:7]
  input  wire  [ 2:0] i_select_wave,  // SW[5:3]
  input  wire         i_noise,				// SW[6]
	input  wire  [ 2:0] sw_gain,        // SW[2:0]
	output wire         aud_mclk,
  output wire         aud_bclk,
	output wire  [23:0] digital_value,
	output wire  [11:0] o_phase,
  output wire         daclrc,
	output wire         o_scl,
  inout  wire         o_sda,
  output wire         dacdat
);
 
 
	wire clk_12M;
	wire clk_3M;
	wire pll_locked;
	
	assign aud_mclk = clk_12M;
  assign aud_bclk = clk_3M;
	
	pll_ip u_pll_inst (
    .refclk   (clk),   
    .rst      (1'b0),       
    .outclk_0 (clk_12M),   
    .outclk_1 (clk_3M),     
    .locked   (pll_locked)
);

  fsm_i2c_controller i2c_inst (
    .enable (enable_i2c),
    .rst_n  (rst_n),
    .clk    (clk),
    .o_scl  (o_scl),
    .o_sda  (o_sda)
  );

  i2s_transmitter i2s_inst (
    .bclk          (clk_3M),
    .rst_n         (rst_n),
    .digital_value (digital_value),
    .daclrc        (daclrc),
    .dacdat        (dacdat)
  );
	
	dds dds_dut(
		.clk           (clk_3M),
		.o_phase       (o_phase),
		.rst_n         (rst_n),
		.i_noise       (i_noise),
		.daclrc        (daclrc),
		.sw_gain       (sw_gain),
		.i_select_wave (i_select_wave),
		.digital_value (digital_value),
		.freq_turn     (freq_turn)
	);
		
	
endmodule
