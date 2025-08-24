`timescale 1ns/1ns

module Key_Board_tb;

	reg Clk;
	reg Rst_n;
	
	wire [3:0]Key_Row;
	wire [3:0]Key_Col;
	
	wire Key_Flag;
	wire [3:0]Key_Value;
	
	Key_Board Key_Board_inst(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.Key_Board_Row_i(Key_Row),
		.Key_Board_Col_o(Key_Col),
		.Key_Flag(Key_Flag),
		.Key_Value(Key_Value)
	);

	Key_Board_model Key_Board_model_inst(Key_Col,Key_Row);
	
	initial Clk = 1;
	always #10 Clk = ~Clk;
	
	initial begin
		Rst_n = 0;
		#200 Rst_n = 1;
	end
	
	
endmodule
