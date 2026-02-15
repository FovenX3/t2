
module video_top
(
    input             I_clk           , //27Mhz
    input             I_rst           ,
    //input             I_key           ,
    input             I_pix_clk       ,
    input             I_vs_in         ,
    input             I_hs_in         ,
    input             I_de_in         ,
    input      [7:0]  I_data_r        ,
    input      [7:0]  I_data_g        ,
    input      [7:0]  I_data_b        ,

   // output     [4:0]  O_led           ,
    output            running         ,
    output            O_tmds_clk_p    ,
    output            O_tmds_clk_n    ,
    output     [2:0]  O_tmds_data_p   ,//{r,g,b}
    output     [2:0]  O_tmds_data_n   
);

//==================================================
assign      I_rst_n = ~I_rst;

//reg  [1:0]  KEY_sync;

reg  [31:0] run_cnt;
//wire        running;
//wire        I_rst_n;
wire        pix_clk;

wire        hdmi4_rst_n;


reg         vs_r;
reg  [9:0]  cnt_vs;

//------------------------------------
//HDMI4 TX
wire serial_clk;
wire pll_lock;

//===================================================
//LED test
always @(posedge I_clk or negedge I_rst_n) //I_clk
begin
    if(!I_rst_n)
        run_cnt <= 32'd0;
    else if(run_cnt >= 32'd27_000_000)
        run_cnt <= 32'd0;
    else
        run_cnt <= run_cnt + 1'b1;
end

assign  running = (run_cnt < 32'd14_000_000) ? 1'b1 : 1'b0;


//==============================================================================
//TMDS TX(HDMI4)
TMDS_rPLL u_tmds_rpll
(.clkin     (I_clk     )     //input clk 
,.clkout    (serial_clk)     //output clk 
,.lock      (pll_lock  )     //output lock
);

assign hdmi4_rst_n = I_rst_n & pll_lock;


/*
CLKDIV u_clkdiv
(.RESETN(hdmi4_rst_n)
,.HCLKIN(serial_clk) //clk  x5
,.CLKOUT(pix_clk)    //clk  x1
,.CALIB (1'b1)
);
defparam u_clkdiv.DIV_MODE="5";
defparam u_clkdiv.GSREN="false";
*/



DVI_TX_Top U0_DVI_TX_Top
(
    .I_rst_n       (hdmi4_rst_n   ),  //asynchronous reset, low active
    .I_serial_clk  (serial_clk    ),
    .I_rgb_clk     (I_pix_clk     ),  //pixel clock
    .I_rgb_vs      (I_vs_in       ), 
    .I_rgb_hs      (I_hs_in       ),    
    .I_rgb_de      (I_de_in       ), 
    .I_rgb_r       (I_data_r      ),  
    .I_rgb_g       (I_data_g      ),  
    .I_rgb_b       (I_data_b      ),  
    .O_tmds_clk_p  (O_tmds_clk_p  ),
    .O_tmds_clk_n  (O_tmds_clk_n  ),
    .O_tmds_data_p (O_tmds_data_p ),  //{r,g,b}
    .O_tmds_data_n (O_tmds_data_n )
);



  



endmodule