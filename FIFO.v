module FIFO(
    input rst,
    input [7:0]ADC,
    input AD_clk,
    input DA_clk,
    input wr_en,
    input rd_en,
    output reg [7:0]DAC,
    output reg rd_out_vld
    );


    wire full;
    wire empty;
    wire wr_reg;
    wire rd_reg;
    wire rd_data_count;
    wire wr_data_count;
    wire [7:0]q;
    
    assign wr_reg=(full==0)?wr_en:0;
    assign rd_reg=(empty==0)?rd_en:0;
    
    always @(posedge DA_clk or negedge rst)begin
        if(!rst)begin
         DAC <= 0;
        end
         else begin
         DAC <= q;
        end
     end
     always @(posedge DA_clk or negedge rst)begin
        if(!rst)begin
            rd_out_vld <= 1'b0;
        end
        else begin
            rd_out_vld <= rd_reg;
        end
     end

    fifo_generator_0 FIFO (
  .rst(~rst),                      // input wire rst复位信号
  .wr_clk(AD_clk),                // input wire wr_clk写时钟
  .rd_clk(DA_clk),                // input wire rd_clk读时钟
  .din(ADC),                      // input wire [7 : 0] din写入数据
  .wr_en(wr_reg),                  // input wire wr_en写使能
  .rd_en(rd_reg),                  // input wire rd_en读使能
  .dout(q),                    // output wire [7 : 0] dout输出数据
  .full(full),                    // output wire full满信号标志，满是1
  .empty(empty),                  // output wire empty空信号标志，空是1
  
  .rd_data_count(rd_data_count),  // output wire [8 : 0] rd_data_count读入的数据个数
  .wr_data_count(wr_data_count),  // output wire [8 : 0] wr_data_count读出的数据个数
  .wr_rst_busy( ),      // output wire wr_rst_busy写入重置时为1
  .rd_rst_busy( )      // output wire rd_rst_busy读复位忙信号
);
    
endmodule
