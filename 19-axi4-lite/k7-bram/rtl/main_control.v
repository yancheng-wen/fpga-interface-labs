module main_control(
    input   [12:0]      bram_addr       ,
    input               bram_clk        ,
    input   [31:0]      bram_wrdata     ,
    output  [31:0]      bram_rddata     ,
    input               bram_en         ,
    input               bram_rst        ,
    input   [3:0]       bram_we         ,


 	output	reg 		rst_fifo			,//bram_addr == 13'h00
 	output	reg 		rst_xfft			,//bram_addr == 13'h04
	output  reg         rst_ddr3            ,//bram_addr == 13'h38
 	output  reg [9:0]   Nf0_R				,//bram_addr == 13'h08
 	output	reg [9:0]   Nf1_R				,//bram_addr == 13'h0C
 	output  reg [9:0]   Nf2_R				,//bram_addr == 13'h10
 	output	reg [9:0]   Nf0_S				,//bram_addr == 13'h14
 	output  reg [9:0]   Nf1_S				,//bram_addr == 13'h18
 	output  reg [9:0]   Nf2_S				,//bram_addr == 13'h1C
 	output  reg [3:0]   density_ratio_b		,//bram_addr == 13'h20
 	output  reg [15:0]  change_rt			,//bram_addr == 13'h24
 	output  reg         symb_on				,//bram_addr == 13'h28
    output	reg         symbol				,//bram_addr == 13'h2C

 	output  reg [15:0]  sym_time			,//bram_addr == 13'h30
 	output	reg [31:0]  sample_time	,//比如采1ms，上位机实际发100 //bram_addr == 13'h34

    output  reg         freq_1_3_in,     //bram_addr == 13'h3C
	output  reg  		trig_soft		  , //bram_addr == 13'h40
	output  reg   [1:0] trig_mode,  //soft or hard ,back   //bram_addr == 13'h60
    output  reg         rst_AD,

    output             rd_en,
	input   	[31:0]  rd_data_count		,
	input   	[31:0]  fifo_real_dout


);



always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        rst_fifo <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h00)
        rst_fifo <= bram_wrdata[0];
    else
        rst_fifo <= rst_fifo;
end
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        rst_xfft <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h04)
        rst_xfft <= bram_wrdata[0];
    else
        rst_xfft <= rst_xfft;
end


//Nf0_R
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        Nf0_R    <= 10'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h08)
        Nf0_R    <= bram_wrdata[9:0];
    else
        Nf0_R    <= Nf0_R;
end
//Nf1_R
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        Nf1_R    <= 10'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h0c)
        Nf1_R    <= bram_wrdata[9:0];
    else
        Nf1_R    <= Nf1_R;
end
//Nf2_R
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        Nf2_R    <= 10'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h10)
        Nf2_R    <= bram_wrdata[9:0];
    else
        Nf2_R    <= Nf2_R;
end
//Nf0_S
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        Nf0_S    <= 10'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h14)
        Nf0_S    <= bram_wrdata[9:0];
    else
        Nf0_S    <= Nf0_S;
end
//Nf1_S
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        Nf1_S    <= 10'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h18)
        Nf1_S    <= bram_wrdata[9:0];
    else
        Nf1_S    <= Nf1_S;
end
//Nf2_S
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        Nf2_S    <= 10'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h1c)
        Nf2_S    <= bram_wrdata[9:0];
    else
        Nf2_S    <= Nf2_S;
end
//density_ratio_b
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        density_ratio_b    <= 4'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h20)
        density_ratio_b    <= bram_wrdata[3:0];
    else
        density_ratio_b    <= density_ratio_b;
end
//change_rt
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        change_rt    <= 16'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h24)
        change_rt    <= bram_wrdata[15:0];
    else
        change_rt    <= change_rt;
end
//symb_on
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        symb_on    <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h28)
        symb_on    <= bram_wrdata[0];
    else
        symb_on    <= symb_on;
end
//symbol
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        symbol    <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h2c)
        symbol    <= bram_wrdata[0];
    else
        symbol    <= symbol;
end
//sym_time
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        sym_time    <= 16'd0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h30)
        sym_time    <= bram_wrdata[15:0];
    else
        sym_time    <= sym_time;
end

always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)begin
        sample_time    <= 32'b0;

    end
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h34)begin
        sample_time <= bram_wrdata[31:0];

    end
    else begin
        sample_time <= sample_time;

    end
end

//rst_ddr3
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        rst_ddr3 <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h38)
        rst_ddr3 <= bram_wrdata[0];
    else
        rst_ddr3 <= rst_ddr3;
end


//freq_1_3_in 1是三频，0是单频
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        freq_1_3_in <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h3C)
        freq_1_3_in <= bram_wrdata[0];
    else
        freq_1_3_in <= freq_1_3_in;
end

//rst_AD
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        rst_AD <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h44)
        rst_AD <= bram_wrdata[0];
    else
        rst_AD <= rst_AD;
end


//trig_soft 软件触发
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        trig_soft <= 1'b0;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h40)
        trig_soft <= bram_wrdata[0];
    else
        trig_soft <= trig_soft;
end



//trig_mode
always@(posedge bram_clk or posedge bram_rst)begin
    if(bram_rst)
        trig_mode    <= 2'b11;
    else if(bram_en && bram_we == 4'hf && bram_addr == 13'h60)
        trig_mode    <= bram_wrdata[1:0];
    else
        trig_mode    <= trig_mode;
end










assign      rd_en  = (bram_en && (bram_we == 4'd0) && (bram_addr ==13'h4c))?1'b1:1'b0;
assign      bram_rddata = (bram_addr ==13'h4c)?fifo_real_dout:rd_data_count;




endmodule
