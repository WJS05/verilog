module DDS_top(
	input  clk,
	input  rst,
	input  [3:0]key,
	input  [1:0]Model_sel_A,
	input  [1:0]Model_sel_B,
	output clk_A,
	output clk_B,
	output WRT_A,
	output WRT_B,
	output [13:0]Data_A,
	output [13:0]Data_B
);

	//利用pll生成125M的时钟，这里用到2个，A和B；
	wire clk_125;
	
	  MMCM MMCM (
        .clk_out1(clk_125),     // output clk_out1
        .resetn(rst), // input resetn
        .locked(),       // output locked
        .clk_in1(clk)
    ); 
	
	assign clk_A=clk_125;
	assign clk_B=clk_125;
	assign WRT_A=clk_125;
	assign WRT_B=clk_125;
	
	//使用按键消抖，需要四个按键,其中(key_flag && (key_state==0))代表按键按下
	wire [3:0]key_state;
	wire [3:0]key_flag;
    key key1(
	.clk      (clk_125)          ,
	.rst_n    (rst)              ,
	.key_in   (key[0])           ,
	.key_flag (key_flag[0])      ,
	.key_state(key_state[0])
    );
    
    key key2(
	.clk      (clk_125)          ,
	.rst_n    (rst)              ,
	.key_in   (key[1])           ,
	.key_flag (key_flag[1])      ,
	.key_state(key_state[1])
    );
    
    key key3(
	.clk      (clk_125)          ,
	.rst_n    (rst)              ,
	.key_in   (key[2])           ,
	.key_flag (key_flag[2])      ,
	.key_state(key_state[2])
    );
    
    key key4(
	.clk      (clk_125)          ,
	.rst_n    (rst)              ,
	.key_in   (key[3])           ,
	.key_flag (key_flag[3])      ,
	.key_state(key_state[3])
    );

	//频率控制选择,自己设定8种频率，A和B双通道
	reg [2:0]Fword_Sel_A;
	reg [2:0]Fword_Sel_B;
	always@(posedge clk_125 or negedge rst)
		if(!rst)
			Fword_Sel_A<=0;//板级验证启用
			//Fword_Sel_A<=3;//仿真启用
		else if(key_flag[0] && (key_state[0]==0))
			Fword_Sel_A<=Fword_Sel_A+1;
		else
			Fword_Sel_A<=Fword_Sel_A;
	
	always@(posedge clk_125 or negedge rst)
		if(!rst)
			Fword_Sel_B<=0;//板级验证启用
			//Fword_Sel_B<=3;//仿真启用
		else if(key_flag[1] && (key_state[1]==0))
			Fword_Sel_B<=Fword_Sel_B+1;
		else
			Fword_Sel_B<=Fword_Sel_B;
	
	
	reg [31:0]Fword_A,Fword_B;
	
	
	always@(*)
		case(Fword_Sel_A)
		0:Fword_A = 34;//2**32 / 1250000000; 34.35 
		1:Fword_A = 344;//2**32 / 125000000;
		2:Fword_A = 3436;//2**32 / 12500000;
		3:Fword_A = 34360;//2**32 / 1250000;
		4:Fword_A = 343597;//2**32 / 125000;
		5:Fword_A = 3435974;//2**32 / 12500;
		6:Fword_A = 34359738;//2**32 / 1250;
		7:Fword_A = 343597384;//2**32 / 125;
		endcase
		
	always@(*)
		case(Fword_Sel_B)
		0:Fword_B = 34;//2**32 / 1250000000; 34.35 
		1:Fword_B = 344;//2**32 / 125000000;
		2:Fword_B = 3436;//2**32 / 12500000;
		3:Fword_B = 34360;//2**32 / 1250000;
		4:Fword_B = 343597;//2**32 / 125000;
		5:Fword_B = 3435974;//2**32 / 12500;
		6:Fword_B = 34359738;//2**32 / 1250;
		7:Fword_B = 343597384;//2**32 / 125;
		endcase
	//相位控制字，主要看.coe文件设定的深度
	
	reg [11:0]Pword_A,Pword_B;
	reg [3:0]Pword_Sel_A;
	reg [3:0]Pword_Sel_B;
	
	always@(posedge clk_125 or negedge rst)
		if(!rst)
			Pword_Sel_A<=0;
		else if(key_flag[2] && (key_state[2]==0))
			Pword_Sel_A<=Pword_Sel_A+1;
		else
			Pword_Sel_A<=Pword_Sel_A;
	
	always@(posedge clk_125 or negedge rst)
		if(!rst)
			Pword_Sel_B<=0;//板级验证启用
			//Pword_Sel_B<=9;//仿真启用
		else if(key_flag[3] && (key_state[3]==0))
			Pword_Sel_B<=Pword_Sel_B+1;
		else
			Pword_Sel_B<=Pword_Sel_B;
	
	always@(*)
		case(Pword_Sel_A)
		0: Pword_A = 0;
		1: Pword_A = 128;//11.25
		2: Pword_A = 256;
		3: Pword_A = 384;
		4: Pword_A = 512;
		5: Pword_A = 640;
		6: Pword_A = 768;
		7: Pword_A = 896;
		8: Pword_A = 1024;
		9: Pword_A = 1152;
		10:Pword_A = 1280;
		11:Pword_A = 1408;
		12:Pword_A = 1536;
		13:Pword_A = 1664;
		14:Pword_A = 1792;
		15:Pword_A = 1920;//180-11.25;
		endcase
		
	always@(*)
		case(Pword_Sel_B)
		0: Pword_B = 0;
		1: Pword_B = 128;//11.25
		2: Pword_B = 256;
		3: Pword_B = 384;
		4: Pword_B = 512;
		5: Pword_B = 640;
		6: Pword_B = 768;
		7: Pword_B = 896;
		8: Pword_B = 1024;
		9: Pword_B = 1152;
		10:Pword_B = 1280;
		11:Pword_B = 1408;
		12:Pword_B = 1536;
		13:Pword_B = 1664;
		14:Pword_B = 1792;
		15:Pword_B = 1920;//180-11.25;
		endcase
		
		
		    //调用DDS
    DDS_ACM DDS_ACM_A(
	.clk       (clk_125)     ,
	.Model_sel (Model_sel_A)     ,		    //对波形的选择，00为正弦、01为三角、10为方波。在以后可以尝试加上任意波
	.rst       (rst)     ,
	.Fword     (Fword_A)     ,			//频率控制字
	.Pword     (Pword_A)     ,			//相位控制字
	.Data	   (Data_A)	            //数据输出
    );
    
    DDS_ACM DDS_ACM_B(
	.clk       (clk_125)     ,
	.Model_sel (Model_sel_B)     ,		    //对波形的选择，00为正弦、01为三角、10为方波。在以后可以尝试加上任意波
	.rst       (rst)     ,
	.Fword     (Fword_B)     ,			//频率控制字
	.Pword     (Pword_B)     ,			//相位控制字
	.Data	   (Data_B)	            //数据输出
    );
	
endmodule