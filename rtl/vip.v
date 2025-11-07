module vip(
    //module clock
    input           clk             ,  // 时钟信号
    input           rst_n           ,  // 复位信号（低有效）
                                    
    input    [3:0]  key             ,
    input           pre_frame_vsync ,
    input           pre_frame_hsync ,
    input           pre_frame_de    ,
    input    [15:0] pre_rgb         ,
    input    [10:0] xpos            ,
    input    [10:0] ypos            ,
                                    

    output          post_frame_vsync,  // 场同步信号
    output          post_frame_hsync,  // 行同步信号
    output          post_frame_de   ,  // 数据输入使能
    output   [15:0] post_rgb        ,  // RGB565颜色数据

    //user interface
	input   [10:0]  h_total_pexel   ,
	input   [10:0]  v_total_pexel   
);

//parameter define
parameter NUM_ROW = 1  ;              
parameter NUM_COL = 4  ;              
parameter DEPBIT  = 11 ;              

//wire define

wire   [DEPBIT-1:0]   row_border_addr;
wire   [DEPBIT-1:0]   row_border_data;
wire   [DEPBIT-1:0]   col_border_addr;
wire   [DEPBIT-1:0]   col_border_data;
wire   [3:0]          num_col;
wire   [3:0]          num_row;

wire   [ 1:0]         frame_cnt;
wire                  project_done_flag;

//*****************************************************
//**                    main code
//*****************************************************




//投影模块
projection #(
    .NUM_ROW(NUM_ROW),
    .NUM_COL(NUM_COL),
    .DEPBIT (DEPBIT)
) u_projection(
    //module clock
    .clk                (clk    ),          // 时钟信号
    .rst_n              (rst_n  ),          // 复位信号（低有效）
    //Image data interface
    .key                (key),
    .frame_vsync        (pre_frame_vsync), // vsync信号
    .frame_hsync        (pre_frame_hsync), // href信号
    .frame_de           (pre_frame_de   ), // data enable信号
    .post_frame_vsync   (post_frame_vsync),
    .post_frame_hsync   (post_frame_hsync),
    .post_frame_de      (post_frame_de   ),
    .img_red            (pre_rgb[15:11]  ),
    .img_green          (pre_rgb[10:5 ]  ),
    .img_blue           (pre_rgb[ 4:0 ]  ),
    .ypos               (ypos),
    .xpos               (xpos),
    //project border ram interface
    .row_border_addr_rd (row_border_addr),
    .row_border_data_rd (row_border_data),
    .col_border_addr_rd (col_border_addr),
    .col_border_data_rd (col_border_data),
    //user interface
	.h_total_pexel      (h_total_pexel),    
	.v_total_pexel      (v_total_pexel),
    .num_col            (num_col),
    .num_row            (num_row),
    .frame_cnt          (frame_cnt),
    .project_done_flag  (project_done_flag)
);

//数字特征识别模块
digital_recognition #(
    .NUM_ROW(NUM_ROW),
    .NUM_COL(NUM_COL)

)u_digital_recognition(
    //module clock
    .clk                (clk       ),        // 时钟信号
    .rst_n              (rst_n     ),        // 复位信号（低有效）
    //image data interface
    .img_red            (pre_rgb[15:11] ),
    .img_green          (pre_rgb[10:5 ] ),
    .img_blue           (pre_rgb[ 4:0 ] ),
    .color_rgb          (post_rgb  ),    
    .xpos               (xpos      ),
    .ypos               (ypos      ),
    //project border ram interface
    .row_border_addr    (row_border_addr),
    .row_border_data    (row_border_data),
    .col_border_addr    (col_border_addr),
    .col_border_data    (col_border_data),
    .num_col            (num_col),
    .num_row            (num_row),
    //user interface
    .project_done_flag  (project_done_flag)
);

endmodule
