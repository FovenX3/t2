`timescale 1ns/1ps  // 时间单位1ns，精度1ps

module tb_video_top();

// ==============================================
// 1. 定义测试平台信号
// ==============================================
reg             I_clk           ; // 27MHz输入时钟
reg             I_rst           ; // 复位信号（高有效）
reg             I_key           ; // 按键输入

wire    [4:0]   O_led           ; // LED输出
wire            running         ; // 运行状态指示
wire            O_tmds_clk_p    ; // TMDS时钟+
wire            O_tmds_clk_n    ; // TMDS时钟-
wire    [2:0]   O_tmds_data_p   ; // TMDS数据+ {r,g,b}
wire    [2:0]   O_tmds_data_n   ; // TMDS数据-

// ==============================================
// 2. 生成27MHz时钟
// ==============================================
initial begin
    I_clk = 1'b0;
    forever #18.5185 I_clk = ~I_clk;  // 27MHz = 1/37.037ns，半周期约18.5185ns
end

// ==============================================
// 3. 生成复位和按键激励
// ==============================================
initial begin
    // 初始化信号
    I_rst   = 1'b1;  // 初始复位有效
    I_key   = 1'b0;  // 按键初始未按下
    
    // 复位释放
    #1000;          // 1us后释放复位
    I_rst   = 1'b0;
    
    // 模拟按键按下
    #5000000;       // 5ms后按下按键
    I_key   = 1'b1;
    #20000;         // 20us后松开
    I_key   = 1'b0;
    
    // 再次模拟按键按下（切换模式）
    #5000000;
    I_key   = 1'b1;
    #20000;
    I_key   = 1'b0;
    
    // 仿真运行足够长时间后停止
    #100000000;     // 100ms
    $stop;
end

// ==============================================
// 4. 例化被测模块（DUT）
// ==============================================
video_top u_video_top
(
    .I_clk          (I_clk          ), //27Mhz
    .I_rst          (I_rst          ),
    .I_key          (I_key          ),

    .O_led          (O_led          ),
    .running        (running        ),
    .O_tmds_clk_p   (O_tmds_clk_p   ),
    .O_tmds_clk_n   (O_tmds_clk_n   ),
    .O_tmds_data_p  (O_tmds_data_p  ),//{r,g,b}
    .O_tmds_data_n  (O_tmds_data_n  )
);


GSR GSR(.GSRI(1'b1));


// ==============================================
// 5. 波形记录（可选，用于仿真工具查看）
// ==============================================
initial begin
    // 创建波形文件（VCS/Verilog仿真器）
    $dumpfile("tb_video_top.vcd");
    $dumpvars(0, tb_video_top);
    
    // 打印关键信息
    $display("Simulation start time: %t", $time);
end

endmodule