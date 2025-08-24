/*（注：各参数的位宽按配置的实际参数进行填写。
如：由于演示工程字符 Hello FPGA！宽度为 176x32，所
以这里演示为[175:0]的模块位宽*/

module char_extract(
	clk_ctrl		,//模块工作时钟
	rst				,//复位
	char_disp_hbegin	,//图片起始位置的行位置设置
	char_disp_vbegin	,//图片起始位置的列位置设置
	disp_back_color	,//屏幕背景显示颜色
	disp_data_req	,//屏幕可见区标示信号
	visible_hcount	,//图像行扫描地址
	visible_vcount	,//图像列扫描地址
	frame_begin		,//场信号开始标志
	rom_data		,//从ROM读取的数据
	disp_data		,//TFT显示的数据
	rom_addra		 //从ROM读取的数据的地址
);


	//设置待显示字符尺寸，和存储字符 ROM 的地址位宽
	parameter CHAR_WIDTH = 16; //单个字符显示宽度
	parameter CHAR_HEIGHT = 32; //单个字符显示高度
	parameter ROW_DISP_CHAR_NUM = 11; //一行显示字符个数
	parameter COL_DISP_CHAR_NUM = 1 ; //显示字符行数
	parameter CHAR_ROM_ADDR_W = 5 ; /* 存储字符 ROM 地址位宽，
	log2(CHAR_HEIGHT * COL_DISP_CHAR_NUM) */
	parameter DISP_BACK_COLOR = 16'hFFFF; //背景白色
	parameter DISP_CHAR_COLOR = 16'h0000; //显示字符黑色
	//设置 TFT 屏幕尺寸
	parameter TFT_WIDTH = 800;
	parameter TFT_HEIGHT = 480;
	//显示字符串的总的像素点宽度和高度
	localparam DISP_CHAR_TOTAL_W = CHAR_WIDTH * ROW_DISP_CHAR_NUM;
	localparam DISP_CHAR_TOTAL_H = CHAR_HEIGHT * COL_DISP_CHAR_NUM;
	//字符显示在屏幕中间位置
	localparam DISP_HBEGIN = (TFT_WIDTH - DISP_CHAR_TOTAL_W)/2;
	localparam DISP_VBEGIN = (TFT_HEIGHT - DISP_CHAR_TOTAL_H)/2;


	input clk_ctrl; //时钟输入，与 TFT 屏时钟保持一致
	input reset_n; //复位信号，低电平有效
	input [15:0] char_disp_hbegin; //待显示图片左上角第一个像素点在 TFT 屏的行向坐标
	input [15:0] char_disp_vbegin; //待显示图片左上角第一个像素点在 TFT 屏的场向坐标
	input [DISP_DATA_W-1:0] disp_back_color; //显示的背景颜色
	input [DISP_DATA_W-1:0] disp_char_color; //显示字符的颜色
	input Frame_Begin;//一帧图像起始标识信号，clk_ctrl 时钟域
	output [CHAR_ROM_ADDR_W-1:0]rom_addra; //读字符数据 rom 地址
	input [DISP_CHAR_TOTAL_W-1:0] rom_data; //读出字符数据
	input disp_data_req; //
	input [11:0] visible_hcount; //TFT 可见区域行扫描计数器
	input [11:0] visible_vcount; //TFT 可见区域场扫描计数器
	output [DISP_DATA_W-1:0] disp_data; //待显示数据
	
	//判断设置的显示的起始位置是否会导致显示超出范围
	assign h_exceed = char_disp_hbegin + DISP_CHAR_TOTAL_W >H_Visible_area - 1'b1;
	assign v_exceed = char_disp_vbegin + DISP_CHAR_TOTAL_H >V_Visible_area - 1'b1;
	
	//判断设置的显示的起始位置是否会导致显示超出范围
	assign h_exceed = char_disp_hbegin + DISP_CHAR_TOTAL_W >H_Visible_area - 1'b1;
	assign v_exceed = char_disp_vbegin + DISP_CHAR_TOTAL_H >V_Visible_area - 1'b1;
	
	//不同的设置情况，显示区域做不同的处理
	assign char_h_disp = h_exceed ? (visible_hcount >=char_disp_hbegin&&visible_hcount<H_Visible_area):(visible_hcount >= char_disp_hbegin && visible_hcount <char_disp_hbegin + DISP_CHAR_TOTAL_W); 
	assign char_v_disp = v_exceed ? (visible_vcount >=char_disp_vbegin&&visible_vcount<V_Visible_area):(visible_vcount >= char_disp_vbegin && visible_vcount <char_disp_vbegin + DISP_CHAR_TOTAL_H);
	assign char_disp = disp_data_req && char_h_disp && char_v_disp;

	assign hcount_max = h_exceed ?(H_Visible_area-1'b1):(char_disp_hbegin + DISP_CHAR_TOTAL_W -1'b1);
	
	always@(posedge clk_ctrl or negedge reset_n)begin
		if(!reset_n)
			rom_addra <= 'd0;
		else if(Frame_Begin)
			rom_addra <= 'd0; 
		else if((visible_hcount == hcount_max) && char_disp)
			rom_addra <= rom_addra + 1'b1;
		else
			rom_addra <= rom_addra;
	end

	/*为什么会有这一步，char_flag作用是什么？
	1.这个是显示文字，不是图片
	2.导致文字中间的空就是背景
	3.所以就有char_flag的出现*/
	always@(posedge clk_ctrl or negedge reset_n)begin
		if(!reset_n)
			char_flag <= 'd0;
		else if(char_disp)
			char_flag <= {char_flag[DISP_CHAR_TOTAL_W-2:0],1'b0};
		else
			char_flag <= rom_data;
	end
	
	assign disp_data = (char_disp && char_flag[DISP_CHAR_TOTAL_W-1]) ? disp_char_color : disp_back_color;
endmodule