module bit8_trans_bit24(
  input            clk,
  input            reset_p,

  input      [7:0] bit8_in,
  input            bit8_in_valid,

  output reg [23:0]bit24_out,
  output reg       bit24_out_valid
);

  reg bit8_cnt;
  reg [15:0]bit16_out_reg;
  always@(posedge clk or negedge reset_p)
  begin
    if(!reset_p)
      bit8_cnt <= 1'b0;
    else if(bit8_in_valid)
      bit8_cnt <= bit8_cnt + 1'b1;
    else
      bit8_cnt <= bit8_cnt;
  end

  always@(posedge clk or negedge reset_p)
  begin
    if(!reset_p)
      bit16_out_reg <= 16'h0000;
    else if(bit8_in_valid)begin
      bit16_out_reg <= {bit16_out_reg[7:0],bit8_in};
	    bit24_out={bit16_out_reg,bit8_in};	
	end
    else
      bit24_out <= bit24_out;
  end
  
  
  always@(posedge clk or negedge reset_p)
  begin
    if(!reset_p)
      bit24_out_valid <= 1'b0;
    else if(bit8_in_valid && bit8_cnt)
      bit24_out_valid <= 1'b1;
    else
      bit24_out_valid <= 1'b0;
  end

endmodule 