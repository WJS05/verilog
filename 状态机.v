module keshe_No1
 (
input clk0,
input key,
input serial_in,
input reset,
input [3:0]row,
output reg [3:0]col,
output reg [6:0]display,
output reg [1:0] Wx,
output reg serial_out, //码型输出
output reg [7:0]led,
output reg buzzer
 );

 wire clk_1Mhz;

//数据
reg [7:0]data=8'b11001101;
reg [7:0]delay_data;
reg [7:0]led0;
//数码管显示
parameter zero =7'b1000000; //'0'
parameter one =7'b1111001; //'1'
parameter two =7'b0100100; //'2'
parameter three =7'b0110000; //'3'
parameter four =7'b0011001; //'4'
parameter five =7'b0010010; //'5'
parameter six =7'b0000010; //'6'
parameter seven =7'b1111000; //'7'
parameter eight =7'b0000000; //'8'
parameter nine =7'b0010000; //'9'

parameter S0=4'b0001;
parameter S1=4'b0010;
parameter S2=4'b0100;
parameter S3=4'b1000;


reg [31:0]cnt0;
always @(posedge clk0 or negedge reset)  
begin  
    if (!reset)
        cnt0=0;
    else
        cnt0 = cnt0 + 1; 
end 

assign clk_1Mhz=cnt0[3];//27M/2^4 is 1Mhz

reg [13:0]cnt_2s;
reg [31:0]cnt_5s;

wire [3:0]cur;
reg [3:0]next=S0;

assign cur=next;

reg [2:0]output_index;
reg [2:0]output_delay_index;
reg [1:0]preamble_count;
reg [1:0]preamble_count_delay;

always@(posedge clk_1Mhz or negedge reset)
    case (cur)
        S0:begin //准备阶段
            led<=8'b00000000;
            output_index <= 3'd0; // 重置输出索引
            output_delay_index<=3'd0;// 重置延迟输出索引
            preamble_count <= 2'd0; // 重置前导位计数
            preamble_count_delay<=2'd0;// 重置延迟前导位计数
            if(key)
                next<=S1;
        end
        S1:begin
            if(preamble_count<2)begin
                serial_out<=1;
                preamble_count<=preamble_count+1;
                cnt_2s<=0;
            end
            else begin
                serial_out <= data[output_index]; // 输出当前索引的位
                led0[output_index]<= data[output_index];
                output_index <= output_index + 1; // 递增输出索引
                
                if(output_index==7)begin
                    //延迟2s进入下一个状态
                    if(cnt_2s==19)
                        next<=S2;
                    else
                        cnt_2s<=cnt_2s+1;
                end

            end
        end
        S2:begin
            if(preamble_count_delay<2)begin
                serial_out<=1;
                preamble_count_delay<=preamble_count_delay+1;
                cnt_2s<=0;
            end
            else begin
                serial_out <= data[output_delay_index]; // 输出当前索引的位
                delay_data[output_delay_index]<=data[output_delay_index];
                output_delay_index <= output_delay_index + 1; // 递增输出索引
                
                if(output_delay_index==7)begin
                    next<=S3;
                    cnt_5s<=0;
                end

            end
        end
        S3:begin
            if(delay_data==led)begin
                display<=two;
                led<=led0;
            end
            else begin
                display<=nine;
                led<=8'b11111111;
            end
            //发送结束在S3待5s
            if(cnt_5s==19)
                next<=S0;
            else
                cnt_5s<=cnt_5s+1;
        end
        default: begin
            
        end
    endcase
endmodule