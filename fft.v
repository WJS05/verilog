module fft(
    input clk,
    input rst,
    input key_in
    );
  parameter PLL=25;//pll分频使用 
  parameter HIGH=1; 
  parameter CNT=1024;//FFT变换的深度
  parameter WITH=8;
  reg clk_pll;
  reg clk_high;
  reg enb;
  reg [31:0]cnt_clk;
  reg [31:0]cnt_high;
  reg [31:0]cnt_rom;
  wire [7:0]addra_rom;
  wire [7:0]data_in;
  wire [7:0]data0;  
  reg [31:0]Fword_ACC;

    always@(posedge clk or negedge rst)
		if(!rst)
			Fword_ACC<=0;
		else
			Fword_ACC<=Fword_ACC+858993;//1m 85899346
	
	//波形数据地址
	assign addra_rom=Fword_ACC[31:24];
  
    ROM ROM_sine (
       .clka(clk),    // input wire clka
       .ena(1),      // input wire ena
       .addra(addra_rom),  // input wire [7 : 0] addra
       .douta(data_in)  // output wire [7 : 0] douta
     );
    assign data0=data_in;//(data_in>>1);  
  
        
    //分频模块
    always@(posedge clk or negedge rst)
        if(!rst)
            cnt_clk<=0;
        else if(cnt_clk==PLL-1)
            cnt_clk<=0;
        else
            cnt_clk<=cnt_clk+1;
        
    always@(posedge clk or negedge rst)
        if(!rst)
            clk_pll<=0;
        else if(cnt_clk==PLL-1)
            clk_pll<=~clk_pll;
        else
            clk_pll<=clk_pll;
            
    always@(posedge clk or negedge rst)
        if(!rst)
            cnt_high<=0;
        else if(cnt_high==HIGH-1)
            cnt_high<=0;
        else
            cnt_high<=cnt_high+1;
            
    always@(posedge clk or negedge rst)
        if(!rst)
            clk_high<=0;
        else if(cnt_high==HIGH-1)
            clk_high<=~clk_high;
        else
            clk_high<=clk_high;
            
    
    //实现低速采数据高速出数据
    reg [9:0]addra_ram;
    reg wea;
    reg [9:0]addrb_ram;
    wire [7:0]data_ram;
    RAM_256 RAM_256 (
      .clka(clk_pll),    // input wire clka
      .wea(wea),      // input wire [0 : 0] wea
      .addra(addra_ram),  // input wire [9 : 0] addra
      .dina(data0),    // input wire [7 : 0] dina
      .clkb(clk_high),    // input wire clkb
      .enb(enb),      // input wire enb
      .addrb(addrb_ram),  // input wire [9 : 0] addrb
      .doutb(data_ram)  // output wire [7 : 0] doutb
    );  
    
    always@(posedge clk_pll or negedge rst)
        if(!rst)
            addra_ram<=0;
        else if(wea)
            addra_ram<=addra_ram+1;
        else 
            addra_ram<=addra_ram;
            
    always@(posedge clk or negedge rst)
        if(!rst)begin
            wea<=0;
            enb<=0;
        end
        else if(key_in)
            wea<=1;
        else if(addra_ram==1023)begin
            wea<=0;
            enb<=1;
        end   
    always@(posedge clk_high or negedge rst)
        if(!rst)
            addrb_ram<=0;
        else if(enb)
            addrb_ram<=addrb_ram+1;
        else
            addrb_ram<=addrb_ram;
            
            
    //FFT部分
    wire event_frame_started;
    wire event_tlast_unexpected;
    wire event_tlast_missing;
    wire event_status_channel_halt;
    wire event_data_in_channel_halt;
    wire event_data_out_channel_halt;
    wire s_axis_config_tready;
    wire s_axis_data_tready;
    reg s_axis_data_tlast=0;
    reg s_axis_data_tvalid=0;
    reg [31:0]s_axis_data_tdata;
    reg [9:0]data_cnt;
    //输入信号的设置
    always@(posedge clk or negedge rst)
        if(!rst)begin
            data_cnt<=0;
            s_axis_data_tlast<=0;
            s_axis_data_tvalid<=0;
            s_axis_data_tdata<=32'd0;
        end
        else if(s_axis_data_tready)begin
            if(data_cnt==CNT-1)begin
                s_axis_data_tlast<=1;
                s_axis_data_tvalid<=1;
                s_axis_data_tdata<={24'd0,data0};
            end
            else begin
                data_cnt<=data_cnt+1;
                s_axis_data_tlast<=0;
                s_axis_data_tvalid<=1;
                s_axis_data_tdata<={24'd0,data0};
            end
        end
        else begin
            s_axis_data_tlast<=0;
            s_axis_data_tvalid<=0;
            s_axis_data_tdata<=s_axis_data_tdata;
        end
    //一些暂时直接拉高的信号，以后按照要求可配置
    wire s_axis_config_tvalid;
    wire m_axis_data_tready;
    assign s_axis_config_tvalid=1; 
    assign m_axis_data_tready=1;
    //输出信号的设置
    wire [31:0]m_axis_data_tdata;
    wire m_axis_data_tlast;
    wire m_axis_data_tvalid;
    wire [23:0]m_axis_data_tuser;
    wire [15:0]RE,IM;
    wire [9:0]XK_INDEX;
    assign RE=m_axis_data_tdata[15:0];
    assign IM=m_axis_data_tdata[31:16];
    assign XK_INDEX=m_axis_data_tuser[9:0];
        
    
    xfft_0 fft_1 (
          .aclk(clk),                                                // input wire aclk
          .aresetn(rst),                                          // input wire aresetn
          //设置正向傅里叶变换，8'd0是逆向傅里叶变换
          .s_axis_config_tdata(8'd1),                  // input wire [7 : 0] s_axis_config_tdata
          .s_axis_config_tvalid(s_axis_config_tvalid),                // input wire s_axis_config_tvalid
          .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready
          .s_axis_data_tdata(s_axis_data_tdata),                      // input wire [31 : 0] s_axis_data_tdata
          .s_axis_data_tvalid(s_axis_data_tvalid),                    // input wire s_axis_data_tvalid
          .s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
          .s_axis_data_tlast(s_axis_data_tlast),                      // input wire s_axis_data_tlast
          .m_axis_data_tdata(m_axis_data_tdata),                      // output wire 31 : 0] m_axis_data_tdata
          .m_axis_data_tuser(m_axis_data_tuser),                      // output wire [23 : 0] m_axis_data_tuser
          .m_axis_data_tvalid(m_axis_data_tvalid),                    // output wire m_axis_data_tvalid
          .m_axis_data_tready(m_axis_data_tready),                    // input wire m_axis_data_tready
          .m_axis_data_tlast(m_axis_data_tlast),                      // output wire m_axis_data_tlast
          .m_axis_status_tdata( ),                  // output wire [7 : 0] m_axis_status_tdata
          .m_axis_status_tvalid( ),                // output wire m_axis_status_tvalid
          .m_axis_status_tready(1'd1),                // input wire m_axis_status_tready
          .event_frame_started(event_frame_started),                  // output wire event_frame_started
          .event_tlast_unexpected(event_tlast_unexpected),            // output wire event_tlast_unexpected
          .event_tlast_missing(event_tlast_missing),                  // output wire event_tlast_missing
          .event_status_channel_halt(event_status_channel_halt),      // output wire event_status_channel_halt
          .event_data_in_channel_halt(event_data_in_channel_halt),    // output wire event_data_in_channel_halt
          .event_data_out_channel_halt(event_data_out_channel_halt)  // output wire event_data_out_channel_halt
        );
    /*
    xfft_0 your_instance_name (
  .aclk(aclk),                                                // input wire aclk
  .aresetn(aresetn),                                          // input wire aresetn
  .s_axis_config_tdata(s_axis_config_tdata),                  // input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid(s_axis_config_tvalid),                // input wire s_axis_config_tvalid
  .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready
  .s_axis_data_tdata(s_axis_data_tdata),                      // input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid(s_axis_data_tvalid),                    // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
  .s_axis_data_tlast(s_axis_data_tlast),                      // input wire s_axis_data_tlast
  .m_axis_data_tdata(m_axis_data_tdata),                      // output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser(m_axis_data_tuser),                      // output wire [23 : 0] m_axis_data_tuser
  .m_axis_data_tvalid(m_axis_data_tvalid),                    // output wire m_axis_data_tvalid
  .m_axis_data_tready(m_axis_data_tready),                    // input wire m_axis_data_tready
  .m_axis_data_tlast(m_axis_data_tlast),                      // output wire m_axis_data_tlast
  .m_axis_status_tdata(m_axis_status_tdata),                  // output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid(m_axis_status_tvalid),                // output wire m_axis_status_tvalid
  .m_axis_status_tready(m_axis_status_tready),                // input wire m_axis_status_tready
  .event_frame_started(event_frame_started),                  // output wire event_frame_started
  .event_tlast_unexpected(event_tlast_unexpected),            // output wire event_tlast_unexpected
  .event_tlast_missing(event_tlast_missing),                  // output wire event_tlast_missing
  .event_status_channel_halt(event_status_channel_halt),      // output wire event_status_channel_halt
  .event_data_in_channel_halt(event_data_in_channel_halt),    // output wire event_data_in_channel_halt
  .event_data_out_channel_halt(event_data_out_channel_halt)  // output wire event_data_out_channel_halt
);
    */
    
    wire [31:0]top;
    wire [15:0]P;
    wire [15:0]Q;
    mult_gen_0 mult0 (
      .CLK(clk),  // input wire CLK
      .A(RE),      // input wire [15 : 0] A
      .B(RE),      // input wire [15 : 0] B
      .P(P)      // output wire [31 : 0] P
    );
    mult_gen_1 your_instance_name (
      .CLK(clk),  // input wire CLK
      .A(IM),      // input wire [15 : 0] A
      .B(IM),      // input wire [15 : 0] B
      .P(Q)      // output wire [31 : 0] P
    );
    
    assign top=P+Q;

endmodule
  

