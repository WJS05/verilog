module digital_io( 
input  clk,   
input  rst_n, 
input  [7:0] io_a_in,      

output  [7:0] io_a_out, 
output  [7:0] io_a_oe, 
input  [7:0] io_b_in,      
output  [7:0] io_b_out, 
output  [7:0] io_b_oe 
);

module TDC(
    clk_50M,
//    clk_48M,
    receive_pulse0,//io_a_in[0]
    send_pulse,//io_a_out[1]
    reset_all,//io_a_out[2]
    test_pulse,//io_a_out[3]
    gate,//io_a_out[4]
    //remote_out,
    clear_flag,//io_a_out[5]
    pwm,//io_a_out[6]
    reset_n,//io_a_in[]
    uart_tx//io_a_out[8]
);
input wire clk_50M;/* synthesis syn_keep=1 */
//input wire clk_48M;
input wire receive_pulse0;
output reg send_pulse;
output reset_all;
output reg test_pulse;
//output reg receive_pulse;
output reg gate;

output  reg clear_flag;
output  reg pwm;
input   reset_n;
output  reg  uart_tx;

wire clk_48M;
  clk_wiz_0 clk
   (
    // Clock out ports
    .clk_48M(clk_48M),     // output clk_48M
    // Status and control signals
    .reset(~reset_n), // input reset
    .locked( ),       // output locked
   // Clock in ports
    .clk_in1(clk_50M));      // input clk_in1
reg [7:0] size=15;








//reg [23:0] remote_out;

wire receive_pulse;
assign receive_pulse = ~receive_pulse0;


reg [15:0]cnt_48M;
//reg gate;
reg flag;
//reg test_pulse;
reg end_flag;
wire reset_all;

reg [9:0] sin_table[0:199];  // 定义查找表数组
reg [10:0] cos_table[0:199];  // 定义查找表数组

initial begin
sin_table[0] =0;
sin_table[1] =16;
sin_table[2] =31;
sin_table[3] =47;
sin_table[4] =63;
sin_table[5] =78;
sin_table[6] =94;
sin_table[7] =110;
sin_table[8] =125;
sin_table[9] =141;
sin_table[10] =156;
sin_table[11] =172;
sin_table[12] =187;
sin_table[13] =203;
sin_table[14] =218;
sin_table[15] =233;
sin_table[16] =249;
sin_table[17] =264;
sin_table[18] =279;
sin_table[19] =294;
sin_table[20] =309;
sin_table[21] =324;
sin_table[22] =339;
sin_table[23] =353;
sin_table[24] =368;
sin_table[25] =383;
sin_table[26] =397;
sin_table[27] =412;
sin_table[28] =426;
sin_table[29] =440;
sin_table[30] =454;
sin_table[31] =468;
sin_table[32] =482;
sin_table[33] =495;
sin_table[34] =509;
sin_table[35] =522;
sin_table[36] =536;
sin_table[37] =549;
sin_table[38] =562;
sin_table[39] =575;
sin_table[40] =588;
sin_table[41] =600;
sin_table[42] =613;
sin_table[43] =625;
sin_table[44] =637;
sin_table[45] =649;
sin_table[46] =661;
sin_table[47] =673;
sin_table[48] =685;
sin_table[49] =696;
sin_table[50] =707;
sin_table[51] =718;
sin_table[52] =729;
sin_table[53] =740;
sin_table[54] =750;
sin_table[55] =760;
sin_table[56] =771;
sin_table[57] =780;
sin_table[58] =790;
sin_table[59] =800;
sin_table[60] =809;
sin_table[61] =818;
sin_table[62] =827;
sin_table[63] =836;
sin_table[64] =844;
sin_table[65] =853;
sin_table[66] =861;
sin_table[67] =869;
sin_table[68] =876;
sin_table[69] =884;
sin_table[70] =891;
sin_table[71] =898;
sin_table[72] =905;
sin_table[73] =911;
sin_table[74] =918;
sin_table[75] =924;
sin_table[76] =930;
sin_table[77] =935;
sin_table[78] =941;
sin_table[79] =946;
sin_table[80] =951;
sin_table[81] =956;
sin_table[82] =960;
sin_table[83] =965;
sin_table[84] =969;
sin_table[85] =972;
sin_table[86] =976;
sin_table[87] =979;
sin_table[88] =982;
sin_table[89] =985;
sin_table[90] =988;
sin_table[91] =990;
sin_table[92] =992;
sin_table[93] =994;
sin_table[94] =996;
sin_table[95] =997;
sin_table[96] =998;
sin_table[97] =999;
sin_table[98] =999;
sin_table[99] =1000;
sin_table[100] =1000;
sin_table[101] =1000;
sin_table[102] =999;
sin_table[103] =999;
sin_table[104] =998;
sin_table[105] =997;
sin_table[106] =996;
sin_table[107] =994;
sin_table[108] =992;
sin_table[109] =990;
sin_table[110] =988;
sin_table[111] =985;
sin_table[112] =982;
sin_table[113] =979;
sin_table[114] =976;
sin_table[115] =972;
sin_table[116] =969;
sin_table[117] =965;
sin_table[118] =960;
sin_table[119] =956;
sin_table[120] =951;
sin_table[121] =946;
sin_table[122] =941;
sin_table[123] =935;
sin_table[124] =930;
sin_table[125] =924;
sin_table[126] =918;
sin_table[127] =911;
sin_table[128] =905;
sin_table[129] =898;
sin_table[130] =891;
sin_table[131] =884;
sin_table[132] =876;
sin_table[133] =869;
sin_table[134] =861;
sin_table[135] =853;
sin_table[136] =844;
sin_table[137] =836;
sin_table[138] =827;
sin_table[139] =818;
sin_table[140] =809;
sin_table[141] =800;
sin_table[142] =790;
sin_table[143] =780;
sin_table[144] =771;
sin_table[145] =760;
sin_table[146] =750;
sin_table[147] =740;
sin_table[148] =729;
sin_table[149] =718;
sin_table[150] =707;
sin_table[151] =696;
sin_table[152] =685;
sin_table[153] =673;
sin_table[154] =661;
sin_table[155] =649;
sin_table[156] =637;
sin_table[157] =625;
sin_table[158] =613;
sin_table[159] =600;
sin_table[160] =588;
sin_table[161] =575;
sin_table[162] =562;
sin_table[163] =549;
sin_table[164] =536;
sin_table[165] =522;
sin_table[166] =509;
sin_table[167] =495;
sin_table[168] =482;
sin_table[169] =468;
sin_table[170] =454;
sin_table[171] =440;
sin_table[172] =426;
sin_table[173] =412;
sin_table[174] =397;
sin_table[175] =383;
sin_table[176] =368;
sin_table[177] =353;
sin_table[178] =339;
sin_table[179] =324;
sin_table[180] =309;
sin_table[181] =294;
sin_table[182] =279;
sin_table[183] =264;
sin_table[184] =249;
sin_table[185] =233;
sin_table[186] =218;
sin_table[187] =203;
sin_table[188] =187;
sin_table[189] =172;
sin_table[190] =156;
sin_table[191] =141;
sin_table[192] =125;
sin_table[193] =110;
sin_table[194] =94;
sin_table[195] =78;
sin_table[196] =63;
sin_table[197] =47;
sin_table[198] =31;
sin_table[199] =16;

cos_table[0] =0;
cos_table[1] =0;
cos_table[2] =0;
cos_table[3] =1;
cos_table[4] =1;
cos_table[5] =3;
cos_table[6] =4;
cos_table[7] =6;
cos_table[8] =7;
cos_table[9] =9;
cos_table[10] =12;
cos_table[11] =14;
cos_table[12] =17;
cos_table[13] =20;
cos_table[14] =24;
cos_table[15] =27;
cos_table[16] =31;
cos_table[17] =35;
cos_table[18] =39;
cos_table[19] =44;
cos_table[20] =48;
cos_table[21] =53;
cos_table[22] =59;
cos_table[23] =64;
cos_table[24] =70;
cos_table[25] =76;
cos_table[26] =82;
cos_table[27] =88;
cos_table[28] =95;
cos_table[29] =101;
cos_table[30] =108;
cos_table[31] =116;
cos_table[32] =123;
cos_table[33] =131;
cos_table[34] =139;
cos_table[35] =147;
cos_table[36] =155;
cos_table[37] =164;
cos_table[38] =172;
cos_table[39] =181;
cos_table[40] =190;
cos_table[41] =200;
cos_table[42] =209;
cos_table[43] =219;
cos_table[44] =229;
cos_table[45] =239;
cos_table[46] =249;
cos_table[47] =260;
cos_table[48] =271;
cos_table[49] =281;
cos_table[50] =292;
cos_table[51] =304;
cos_table[52] =315;
cos_table[53] =326;
cos_table[54] =338;
cos_table[55] =350;
cos_table[56] =362;
cos_table[57] =374;
cos_table[58] =387;
cos_table[59] =399;
cos_table[60] =412;
cos_table[61] =424;
cos_table[62] =437;
cos_table[63] =450;
cos_table[64] =464;
cos_table[65] =477;
cos_table[66] =490;
cos_table[67] =504;
cos_table[68] =518;
cos_table[69] =532;
cos_table[70] =546;
cos_table[71] =560;
cos_table[72] =574;
cos_table[73] =588;
cos_table[74] =602;
cos_table[75] =617;
cos_table[76] =631;
cos_table[77] =646;
cos_table[78] =661;
cos_table[79] =676;
cos_table[80] =690;
cos_table[81] =705;
cos_table[82] =721;
cos_table[83] =736;
cos_table[84] =751;
cos_table[85] =766;
cos_table[86] =781;
cos_table[87] =797;
cos_table[88] =812;
cos_table[89] =828;
cos_table[90] =843;
cos_table[91] =859;
cos_table[92] =874;
cos_table[93] =890;
cos_table[94] =905;
cos_table[95] =921;
cos_table[96] =937;
cos_table[97] =952;
cos_table[98] =968;
cos_table[99] =984;
cos_table[100] =1000;
cos_table[101] =1015;
cos_table[102] =1031;
cos_table[103] =1047;
cos_table[104] =1062;
cos_table[105] =1078;
cos_table[106] =1094;
cos_table[107] =1109;
cos_table[108] =1125;
cos_table[109] =1140;
cos_table[110] =1156;
cos_table[111] =1171;
cos_table[112] =1187;
cos_table[113] =1202;
cos_table[114] =1218;
cos_table[115] =1233;
cos_table[116] =1248;
cos_table[117] =1263;
cos_table[118] =1278;
cos_table[119] =1294;
cos_table[120] =1309;
cos_table[121] =1323;
cos_table[122] =1338;
cos_table[123] =1353;
cos_table[124] =1368;
cos_table[125] =1382;
cos_table[126] =1397;
cos_table[127] =1411;
cos_table[128] =1425;
cos_table[129] =1439;
cos_table[130] =1453;
cos_table[131] =1467;
cos_table[132] =1481;
cos_table[133] =1495;
cos_table[134] =1509;
cos_table[135] =1522;
cos_table[136] =1535;
cos_table[137] =1549;
cos_table[138] =1562;
cos_table[139] =1575;
cos_table[140] =1587;
cos_table[141] =1600;
cos_table[142] =1612;
cos_table[143] =1625;
cos_table[144] =1637;
cos_table[145] =1649;
cos_table[146] =1661;
cos_table[147] =1673;
cos_table[148] =1684;
cos_table[149] =1695;
cos_table[150] =1707;
cos_table[151] =1718;
cos_table[152] =1728;
cos_table[153] =1739;
cos_table[154] =1750;
cos_table[155] =1760;
cos_table[156] =1770;
cos_table[157] =1780;
cos_table[158] =1790;
cos_table[159] =1799;
cos_table[160] =1809;
cos_table[161] =1818;
cos_table[162] =1827;
cos_table[163] =1835;
cos_table[164] =1844;
cos_table[165] =1852;
cos_table[166] =1860;
cos_table[167] =1868;
cos_table[168] =1876;
cos_table[169] =1883;
cos_table[170] =1891;
cos_table[171] =1898;
cos_table[172] =1904;
cos_table[173] =1911;
cos_table[174] =1917;
cos_table[175] =1923;
cos_table[176] =1929;
cos_table[177] =1935;
cos_table[178] =1940;
cos_table[179] =1946;
cos_table[180] =1951;
cos_table[181] =1955;
cos_table[182] =1960;
cos_table[183] =1964;
cos_table[184] =1968;
cos_table[185] =1972;
cos_table[186] =1975;
cos_table[187] =1979;
cos_table[188] =1982;
cos_table[189] =1985;
cos_table[190] =1987;
cos_table[191] =1990;
cos_table[192] =1992;
cos_table[193] =1993;
cos_table[194] =1995;
cos_table[195] =1996;
cos_table[196] =1998;
cos_table[197] =1998;
cos_table[198] =1999;
cos_table[199] =1999;





end




assign reset_all = flag && test_pulse;
//assign reset_all = 0;

always @(posedge clk_48M or posedge reset_all) 
begin
    if (reset_all) begin
        cnt_48M <= 16'd0;
        //receive_pulse  <= 1'd0;
        send_pulse <= 1'd0;
        test_pulse <= 1'd0;
    end
    else if (cnt_48M == 16'd20876) begin
        cnt_48M <= cnt_48M + 1'd1;
        end_flag <= 1'd1;
    end
    else if (cnt_48M == 16'd20877) begin
        cnt_48M <= cnt_48M + 1'd1;
        end_flag <= 1'd1;
    end
    else if (cnt_48M == 16'd20878) begin
        cnt_48M <= cnt_48M + 1'd1;
        clear_flag <= 1'd1;
    end
    else if (cnt_48M == 16'd20879) begin
        cnt_48M <= cnt_48M + 1'd1;
        clear_flag <= 1'd1;
    end
    else if (cnt_48M == 16'd20880) begin
        cnt_48M <= 16'd0;
        //receive_pulse  <= 1'd0;
        send_pulse <= 1'd0;
        test_pulse <= 1'd0;
        clear_flag <= 1'd0;
    end
    else 
    begin
        end_flag <= 1'd0;
        clear_flag  <= 1'd0;
        cnt_48M <= cnt_48M + 1'd1;
        if (cnt_48M % 145 <= 4)
            send_pulse <= 1'd1;
        else if (cnt_48M % 145 == 120)
            test_pulse <= 1'd1;
        else begin
            //receive_pulse  <= 1'd0;
            send_pulse <= 1'd0;
            test_pulse <= 1'd0;
            end
    end

end



always @(posedge send_pulse or posedge receive_pulse or posedge reset_all) 
begin
    if (reset_all) begin
        gate <= 0;
        flag <= 0;
    end
    else if (receive_pulse) begin
        gate <= 0;
        flag <= 0;
    end
    else if (send_pulse) begin
        gate <= 1;
        flag <= 1;
    end

end 




reg [15:0]cnt_50M;



always @(posedge clk_50M or posedge reset_all) 
begin
    if (reset_all)
        cnt_50M <= 0;
    else if (clear_flag)
        cnt_50M <= 0;
    else if (gate)
        cnt_50M <= cnt_50M + 1;

        
end


reg [11:0]test_key2;


reg [11:0]numb_50M;
reg [11:0]test_numb;

always @(negedge gate or posedge reset_all or posedge clear_flag) 
begin
    if (reset_all)
        numb_50M <= 0;
    else if (clear_flag)
        numb_50M <= 0;
    else 
        numb_50M <= numb_50M + 1;

end





reg [23:0]test_time;
reg [23:0]test_key;
reg [23:0]test_key3;
reg [23:0]numx1x;
reg [23:0]numx2x;
reg [23:0]numx3x;
reg [23:0]numy1y;
reg [23:0]numy2y;
reg [23:0]numy3y;


wire run_flag;
wire [7:0]duty;

always @(posedge end_flag) begin
    test_time <= cnt_50M;    
    test_numb <= numb_50M;

    numx1x <= (cnt_50M * cos_table[duty] / (numb_50M * size) +240 -1000 * cnt_50M / (numb_50M * size))/100 % 10 ;
    numx2x <= (cnt_50M * cos_table[duty] / (numb_50M * size) +240 -1000 * cnt_50M / (numb_50M * size))/10 % 10 ;
    numx3x <= (cnt_50M * cos_table[duty] / (numb_50M * size) +240 -1000 * cnt_50M / (numb_50M * size)) % 10 ;

    numy1y <= cnt_50M * sin_table[duty] / (numb_50M * size * 100) % 10;
    numy2y <= cnt_50M * sin_table[duty] / (numb_50M * size * 10) % 10;
    numy3y <= cnt_50M * sin_table[duty] / (numb_50M * size) % 10;

end


reg [23:0] o_duty = 50_000;
assign duty=o_duty;

reg [23:0]cnt;

reg [23:0]duty1 =  50_000;
reg signal = 0;


always@(posedge clk_50M)
begin

    if (cnt <= duty1) begin
        pwm <= 1;
        cnt <= cnt + 1;
        end
    else if  (cnt == 150_000)begin
        cnt <= 0;
        if (duty1 >= 135_000) begin
            signal <= 1;
            duty1 <= duty1 - 500;
        end
        else if (duty1 <= 15_000) begin
            signal <= 0;
            duty1 <= duty1 + 500;
        end
        else begin
            if (signal)
            duty1 <= duty1 - 500;
            else
            duty1 <= duty1 + 500;
        end

    end
    else begin
        pwm <= 0;
        cnt <= cnt + 1;
    end
end


always@(posedge clk_50M) begin
    if (duty1 <= 125_000 && duty1 >= 25_000 && signal)
        o_duty <= 250-duty1/500;
    else if (duty1 <= 133_500 && duty1 >= 25_000 && ~signal)
        o_duty <= 250-duty1/500 +17;
    else 
        o_duty <= o_duty;
end

        










//uatr


reg [5:0]tx_cnt;
reg [7:0]tx_str;
reg send_en = 1;
wire [3:0]baud_set = 2;
reg tx_done;
reg uart_state;
reg [15:0]bps_DR;//储存波特率时钟
   reg [15:0]div_cnt;
   reg bps_clk;//波特率时钟
   
   //波特率时钟脉冲生成设计
   always@(posedge clk_50M or negedge reset_n)
   if(!reset_n)
      bps_DR<=16'd234;
   else begin
      case(baud_set)
          0:bps_DR<=16'd234;//115200
          1:bps_DR<=16'd117;//230400
          2:bps_DR<=16'd54;//921600
          3:bps_DR<=16'd867;//57600
          4:bps_DR<=16'd234;//115200
          5:bps_DR<=16'd117;//230400
          default:bps_DR<=16'd5207;
      endcase
   end
   
   always@(posedge clk_50M or negedge reset_n)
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
        
   always@(posedge clk_50M or negedge reset_n)
   if(!reset_n)
        bps_clk<=0;
   else if(div_cnt==1)
        bps_clk<=1;
   else
        bps_clk<=0;
        
   //数据输出模块设计
   /*由于一个完整的字节包括起始位、8位数据、停止位，一共十个数据需要11次波特率脉冲，使用bps_cnt来计数11*/
   reg [5:0]bps_cnt;
   
   always@(posedge clk_50M or negedge reset_n)
   if(!reset_n)
        bps_cnt<=0;
   else if(bps_cnt==11)
        bps_cnt<=0;
   else if(bps_clk)
        bps_cnt<=bps_cnt+1;
   else
        bps_cnt<=bps_cnt;
        
   /*一个数据位传输结束后 tx_done 信号输出一个时钟的高电平。*/
   always@(posedge clk_50M or negedge reset_n)
   if(!reset_n)
        tx_done<=0;
   else if(bps_cnt==11)
        tx_done<=1;
   else
        tx_done<=0;
   
   always@(posedge clk_50M or negedge reset_n)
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
   always@(posedge clk_50M or negedge reset_n)
   if(!reset_n)
        date_byte_reg<=8'd0;
   else if(send_en)
        date_byte_reg<=tx_str;
   else
        date_byte_reg<=date_byte_reg;
   
   //数据传输状态控制模块
   parameter START_BIT=0;
   parameter STOP_BIT=1;//停止位设置为1；
   
   always@(posedge clk_50M or negedge reset_n)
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
    

reg [3:0]numx1;
reg [3:0]numx2;
reg [3:0]numx3;
reg [3:0]numy1;
reg [3:0]numy2;
reg [3:0]numy3;




always @(posedge clk_50M)
if (reset_n==0)
 tx_str<=1;
else 
case(tx_cnt)


'd0:tx_str<=8'hff;  // \xff
'd1:tx_str<=8'hff;  // \xff
'd2:tx_str<=8'hff;  // \xff
'd3:tx_str<=8'h66;  // 'f'
'd4:tx_str<=8'h69;  // 'i'
'd5:tx_str<=8'h6c;  // 'l'
'd6:tx_str<=8'h6c;  // 'l'
'd7:tx_str<=8'h20;  // ' ' (space), fill

'd8:tx_str<=numx1+48;
'd9:tx_str<=numx2+48;
'd10:tx_str<=numx3+48;  // 
'd11:tx_str<=8'h2c; // x

'd12:tx_str<=numy1+48;
'd13:tx_str<=numy2+48;
'd14:tx_str<=numy3+48;  // 
'd15:tx_str<=8'h2c; // y

'd16:tx_str<=0+48;
'd17:tx_str<=2+48;
'd18:tx_str<=8'h2C; // x wi

'd19:tx_str<=0+48;
'd20:tx_str<=2+48;
'd21:tx_str<=8'h2C; // y wi

'd22:tx_str<=8'h36; // '1'
'd23:tx_str<=8'h31; // '3'
'd24:tx_str<=8'h31; // '3'
'd25:tx_str<=8'h31; // '9'
'd26:tx_str<=8'h31; // '8', col

'd27:tx_str<=8'hFF; // \xff
'd28:tx_str<=8'hFF; // \xff
'd29:tx_str<=8'hFF; // \xff
'd30:tx_str<=8'h0D; // Carriage return
'd31:tx_str<=8'h0A; // Line feed


  default:tx_str<=0;
endcase




always @(posedge clk_50M)
if (tx_done == 1)begin
  if (tx_cnt == 31)begin
    tx_cnt <= 0;
    numx1 <= numx1x;
    numx2 <= numx2x;
    numx3 <= numx3x;

    numy1 <= numy1y;
    numy2 <= numy2y;
    numy3 <= numy3y;
    //send_en <= 0;
    end
  else
    tx_cnt<=tx_cnt+1;

end



endmodule
