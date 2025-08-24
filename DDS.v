module DDS_ACM(
	input  clk,
	input  [3:0]key,
	input  [2:0]Model_sel,		//对波形的选择，00为正弦、01为三角、10为方波。在以后可以尝试加上任意波
	input  rst,
	input  [31:0]Fword,			//频率控制字
	input  [11:0]Pword,			//相位控制字
	output [13:0]Data			//数据输出
);

	reg [31:0]Fword_r;
	reg [11:0]Pword_r;
	
	//频率控制字寄存器
	always@(posedge clk)
		Fword_r<=Fword;
		
	//相位控制字寄存器
	always@(posedge clk)
		Pword_r<=Pword;
		
	//累加器
	reg [31:0]Fword_ACC;
	always@(posedge clk or negedge rst)
		if(!rst)
			Fword_ACC<=0;
		else
			Fword_ACC<=Fword_ACC+Fword_r;
	
	//波形数据地址
	wire [11:0]Rom_Addr;
	assign Rom_Addr=Fword_ACC[31:20]+Pword_r;
	
	//波形选择
	always@(*)
		case(Model_sel)
			00:Data=Data_sine;
			01:Data=Data_triangular;
			10:Data=Data_square;
			11:Data=8192;
		endcase
endmodule