`timescale 1ns / 1ps

module adc_to_uart (
    input wire clk_adc,     // ADC时钟输入，频率为35MHz
    input wire reset_n,     // 系统复位信号，低电平有效
    input wire [7:0] adc_data,   // ADC数据输入，8位
    output reg uart_tx      // UART发送数据输出
);

// 定义FIFO的深度参数，这里设定为128个字节
parameter FIFO_DEPTH = 128;

// UART波特率时钟分频器
reg [23:0] clk_div;
always @(posedge clk_adc or negedge reset_n) begin
    if (!reset_n) clk_div <= 0;
    else if (clk_div == (CLK_ADC / UART_BAUD - 1)) clk_div <= 0;
    else clk_div <= clk_div + 1;
end

// 从分频器得到的时钟作为UART时钟
reg uart_clk;
assign uart_clk = (clk_div == (CLK_ADC / UART_BAUD - 1));

// 定义FIFO存储器
reg [7:0] fifo_mem[FIFO_DEPTH-1:0];
reg [6:0] fifo_wr_ptr, fifo_rd_ptr;
reg fifo_wr_en, fifo_rd_en;

// FIFO写入逻辑
always @(posedge clk_adc or negedge reset_n) begin
    if (!reset_n) begin
        fifo_wr_ptr <= 0;
        fifo_wr_en <= 0;
    end else begin
        if (fifo_wr_en && fifo_wr_ptr == FIFO_DEPTH - 1) fifo_wr_en <= 0; // FIFO写满时停止写入
        else if (fifo_wr_en) fifo_wr_ptr <= fifo_wr_ptr + 1;
    end
end

// FIFO数据写入
always @(posedge clk_adc or negedge reset_n) begin
    if (!reset_n) fifo_mem[fifo_wr_ptr] <= 8'h00;
    else if (fifo_wr_en) fifo_mem[fifo_wr_ptr] <= adc_data;
end

// FIFO读取逻辑
always @(posedge uart_clk or negedge reset_n) begin
    if (!reset_n) begin
        fifo_rd_ptr <= 0;
        fifo_rd_en <= 0;
    end else begin
        if (fifo_rd_en && fifo_wr_ptr != fifo_rd_ptr) fifo_rd_ptr <= fifo_rd_ptr + 1;
        else fifo_rd_en <= 0;
    end
end

// FIFO数据读取
reg [7:0] fifo_data_out;
always @(posedge uart_clk or negedge reset_n) begin
    if (!reset_n) fifo_data_out <= 8'h00;
    else if (fifo_rd_en) fifo_data_out <= fifo_mem[fifo_rd_ptr];
end

// UART发送逻辑
reg [3:0] bit_counter;
reg [7:0] data_to_send;

always @(posedge uart_clk or negedge reset_n) begin
    if (!reset_n) begin
        bit_counter <= 0;
        data_to_send <= 8'h00;
        uart_tx <= 1'b1; // UART空闲状态
    end else begin
        if (bit_counter == 8) begin
            bit_counter <= 0;
            data_to_send <= fifo_data_out;
            uart_tx <= data_to_send[7]; // 发送最高位
        end else if (bit_counter < 8) begin
            bit_counter <= bit_counter + 1;
            uart_tx <= data_to_send[7 - bit_counter]; // 发送剩余位
        end else if (bit_counter == 9) begin
            uart_tx <= 1'b0; // 发送停止位
        end else if (bit_counter == 10) begin
            bit_counter <= 0;
            uart_tx <= 1'b1; // 返回空闲状态
            fifo_rd_en <= 1; // 准备读取下一个数据
        end
    end
end

// 参数定义，用于计算UART波特率
localparam CLK_ADC = 35_000_000; // ADC时钟频率
localparam UART_BAUD = 115200; // UART波特率

endmodule