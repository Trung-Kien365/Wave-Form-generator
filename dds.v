module dds(
  input wire         clk,
  input wire         rst_n,
  input wire         i_noise,
	input wire 				 daclrc,
	input wire  [ 2:0] sw_gain,
  input wire  [ 2:0] i_select_wave, 
  output wire [23:0] digital_value,
	output wire [11:0] o_phase,
  input wire  [ 1:0] freq_turn
);

  wire [23:0] sine;
  wire [23:0] square;
  wire [23:0] triangle;
  wire [23:0] sawtooth;
  wire [23:0] ecg;
	
	reg  [11:0] freq;
	reg         negedge_daclrc;
	wire 		    neg_edge;

  reg  [11:0] phase_register;
  reg  [23:0] original_wave;
  wire [23:0] noise_wave;
 
  sine_rom_ip sine_rom_dut (
    .address (phase_register), 
    .clock   (neg_edge),
    .q       (sine)
  );
	
  sawtooth_rom sawtooth_dut (
    .address (phase_register), 
    .clock   (neg_edge),
    .q       (sawtooth)
  );
	
  triangle triangle_dut (
    .address (phase_register), 
    .clock   (neg_edge),
    .q       (triangle)
  );
	
  square_rom square_dut (
    .address (phase_register), 
    .clock   (neg_edge),
    .q       (square)
  );
	
  ecg_rom ecg_dut (
    .address (phase_register), 
    .clock   (neg_edge),
    .q       (ecg)
  );

  noise_mixer_top noise_dut(
    .clk(clk),
    .rst_n(rst_n),
    .sw_gain(sw_gain),
    .wave_in(original_wave),
    .mixed_out(noise_wave)
  );
	
  // Phase accumulator
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      phase_register <= 12'b0;
    end else begin
			if(neg_edge) begin
				phase_register <= phase_register + freq;
			end else begin
				phase_register <= phase_register;
			end
    end 
  end
	
	always @(posedge clk or negedge rst_n)begin
    if(!rst_n) begin
      negedge_daclrc <= 1'b0;
    end else begin
      negedge_daclrc <= daclrc;
    end 
	end
	
	assign neg_edge = negedge_daclrc && (~daclrc);
	
	assign o_phase = phase_register;
		
	always @(*) begin
    case(freq_turn)
      2'b00: freq = 12'd1; 
      2'b01: freq = 12'd10; 
      2'b10: freq = 12'd100;
      2'b11: freq = 12'd1000;
      default: freq = 12'd100;
    endcase
  end
	

  always @(*) begin
    case(i_select_wave)
      3'b000: original_wave = sine;
      3'b001: original_wave = square;
      3'b010: original_wave = triangle;
      3'b011: original_wave = sawtooth;
      3'b100: original_wave = ecg;
      default: original_wave = sine;
    endcase 
  end

  assign digital_value = (i_noise) ? noise_wave : original_wave; 


endmodule
