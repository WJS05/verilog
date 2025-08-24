module test_top(
    input           sys_clk,          //外部50M时钟
    input           sys_rst_n,        //外部复位信号，低有效
	 //ad 输入
	input     [7:0]  ad_data,  
	input            ad_otr,  		 //0:在量程范围 1:超出量程
    output           ad_clk,         //AD(AD9280)驱动时钟,最大支持32Mhz时钟 
    //uart接口
    input           uart_rxd,         //UART接收端口
    output          uart_txd,         //UART发送端口
	 output	reg	[1:0]		led        //开关测试
    );
    
//parameter define
parameter  CLK_FREQ = 50000000;     //定义系统时钟频率
parameter  UART_BPS = 9600;         //定义串口波特率
 
localparam BAUD_CNT_MAX = CLK_FREQ*10'd960/UART_BPS; //多少个脉冲发送一个字节，
//修改可以改变串口向上位机发送数据的频率
//wire define   
wire [7:0] uart_data_w;               //UART发送数据
reg [22:0] baud_cnt;
reg send_flag;
//*****************************************************
//**                    main code
//***************************************************** 
//接收数据并判断开关状态
always @(posedge sys_clk or negedge sys_rst_n) begin
	if (sys_rst_n == 1'b0)
		led <= 2'b0;
	else begin
	case (uart_data_w)
		8'h01 : led[0] <= 1'b1 ;
		8'h02 : led[1] <= 1'b1;
		8'h81 : led[0] <= 1'b0;
		8'h82 : led[1]	<= 1'b0;
		default : led <= led;
	endcase
end
end
//串口发送使能信号计数器  可调节串口发送频率
always@(posedge sys_clk or negedge sys_rst_n)
if(sys_rst_n == 1'b0)
baud_cnt <= 22'b0;
else if(baud_cnt == BAUD_CNT_MAX - 1)
baud_cnt <= 22'b0;
else 
baud_cnt <= baud_cnt + 1'b1;
//发送使能标志
always@(posedge sys_clk or negedge sys_rst_n)
if(sys_rst_n == 1'b0)
send_flag <= 1'b0;
else if(baud_cnt == BAUD_CNT_MAX-1'b1 && led[0]== 1'b1)
send_flag <= 1'b1;
else
send_flag <= 1'b0;
//AD数据接收
ad_wave_rec u_ad_wave_rec(
    .clk         (sys_clk),
    .rst_n       (sys_rst_n),
    .ad_data     (ad_data),
    .ad_otr      (ad_otr),
    .ad_clk      (ad_clk)
    );    
    
	 
	      
uart_recv #(                          //串口接收模块
    .CLK_FREQ       (CLK_FREQ),       //设置系统时钟频率
    .UART_BPS       (UART_BPS))       //设置串口接收波特率
u_uart_recv(                 
    .sys_clk        (sys_clk), 
    .sys_rst_n      (sys_rst_n),
    
    .uart_rxd       (uart_rxd),
    .uart_done      (uart_en_w),
    .uart_data      (uart_data_w)
    );
	 
uart_send #(                          //串口发送模块
    .CLK_FREQ       (CLK_FREQ),       //设置系统时钟频率
    .UART_BPS       (UART_BPS))       //设置串口发送波特率
u_uart_send(                 
    .sys_clk        (sys_clk),
    .sys_rst_n      (sys_rst_n),
     
    .uart_en        (send_flag),
    .uart_din       (ad_data),
    .uart_txd       (uart_txd)
    );
endmodule 
