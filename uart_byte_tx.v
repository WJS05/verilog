module uart_byte_tx(
    input            clk          ,
    input            reset_n      ,
    input   [7:0]    date_byte    ,//传输8bit数
    input            send_en      ,//发送使能信号
    input   [2:0]    baud_set     ,//波特率设置信号
    output  reg      uart_tx      ,//串口信号发送
    output  reg      tx_done      ,//发送结束信号
    output  reg      uart_state    //发送状态，处于发送状态为1
    );
    
   reg [15:0]bps_DR;//储存波特率时钟
   reg [15:0]div_cnt;
   reg bps_clk;//波特率时钟
   
   //波特率时钟脉冲生成设计
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
      bps_DR<=16'd5207;
   else begin
      case(baud_set)
          0:bps_DR<=16'd5207;//9600
          1:bps_DR<=16'd2603;//19200
          2:bps_DR<=16'd1301;//38400
          3:bps_DR<=16'd867;//57600
          4:bps_DR<=16'd433;//115200
          default:bps_DR<=16'd5207;
      endcase
   end
   
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        div_cnt<=0;
   else if(uart_state)begin
        if(div_cnt==bps_DR)
        div_cnt<=0;
        else
        div_cnt<=div_cnt+1;
   end
   else
        div_cnt<=0;
        
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        bps_clk<=0;
   else if(div_cnt==1)
        bps_clk<=1;
   else
        bps_clk<=0;
        
   //数据输出模块设计
   /*由于一个完整的字节包括起始位、8位数据、停止位，一共十个数据需要11次波特率脉冲，使用bps_cnt来计数11*/
   reg [5:0]bps_cnt;
   
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        bps_cnt<=0;
   else if(bps_cnt==11)
        bps_cnt<=0;
   else if(bps_clk)
        bps_cnt<=bps_cnt+1;
   else
        bps_cnt<=bps_cnt;
        
   /*一个数据位传输结束后 tx_done 信号输出一个时钟的高电平。*/
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        tx_done<=0;
   else if(bps_cnt==11)
        tx_done<=1;
   else
        tx_done<=0;
   
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        uart_state<=0;
   else if(send_en)
        uart_state<=1;
   else if(bps_cnt==11)
        uart_state<=0;
   else
        uart_state<=uart_state;
        
   /*由于串口是一个异步的收发器，因此为了保证发送的数据在时钟到来的时候是稳定的，
    这里也需要对输入数据进行寄存。*/
   reg [7:0]date_byte_reg; 
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        date_byte_reg<=8'd0;
   else if(send_en)
        date_byte_reg<=date_byte;
   else
        date_byte_reg<=date_byte_reg;
   
   //数据传输状态控制模块
   parameter START_BIT=0;
   parameter STOP_BIT=1;//停止位设置为1；
   
   always@(posedge clk or negedge reset_n)
   if(!reset_n)
        uart_tx<=1;
   else begin
        case(bps_cnt)
        0:uart_tx<=1;
        1:uart_tx<=START_BIT;
        2:uart_tx<=date_byte_reg[0];
        3:uart_tx<=date_byte_reg[1];
        4:uart_tx<=date_byte_reg[2];
        5:uart_tx<=date_byte_reg[3];
        6:uart_tx<=date_byte_reg[4];
        7:uart_tx<=date_byte_reg[5];
        8:uart_tx<=date_byte_reg[6];
        9:uart_tx<=date_byte_reg[7];
        10:uart_tx<=STOP_BIT;
        default:uart_tx<=1;
        endcase
   end
endmodule
