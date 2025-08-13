`timescale 1ns/1ps
module Noise_variance_16_streams #(
   
  parameter DW_DMRS = 2 ,
  parameter DW_REAL = 16 ,
  parameter DW_IN = DW_REAL * 2 ,
  parameter DATA_WIDTH = 32,
  parameter AXB_IN_A = 4,
  parameter AXB_IN_REAL = 16,
  parameter AXB_IN_B = 1 ,
  parameter A_SQ_IN_A = 5,
  parameter A_SQ_IN_OUT = 8 ,
  parameter A_SQ_OUT_WIDTH = 21,
  parameter IN_ACC = 8,
  parameter OUT_WIDTH = 24 ,
  parameter OUT_ACC = 11,
  parameter  MAX_ACC = 24,
  parameter NOISE_AVG_OUT = 21 ,  
  parameter NUM_STRMS = 16 
)
(
    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,
    input [2:0] num_layers ,
    input   [NUM_STRMS-1 :0] [DW_DMRS -1 :0]  dmrs_data,
    input   [NUM_STRMS-1 :0]                  dmrs_valid,
    input   [NUM_STRMS-1 :0]                  dmrs_last,
    output  [NUM_STRMS-1 :0]                  dmrs_ready,

    input  [NUM_STRMS-1 :0] [DATA_WIDTH -1 :0]rx_dmrs_data,
    input  [NUM_STRMS-1 :0]                   rx_dmrs_valid,
    input  [NUM_STRMS-1 :0]                   rx_dmrs_last,
    output [NUM_STRMS-1 :0]                   rx_dmrs_ready,

    input   [NUM_STRMS-1 :0] [DW_IN - 1:0]    h_tdata,
    input   [NUM_STRMS-1 :0]                  h_tvalid,
    input   [NUM_STRMS-1 :0]                  h_tlast ,
    output  [NUM_STRMS-1 :0]                  h_tready, 
    
    output  logic  [OUT_WIDTH -1 :0 ] noise_stream_data,
    output  logic                     noise_stream_valid,
    input   logic                     noise_stream_ready,
    output  logic                     noise_stream_last

) ;

logic  [OUT_WIDTH -1 :0 ] noise_stream_data_i ;
logic   noise_stream_valid_i ; 
logic   noise_stream_ready_i ; 
logic   noise_stream_last_i ; 

logic [NUM_STRMS-1 :0]  [NOISE_AVG_OUT -1 :0 ] avg_noise_data ; 
logic [NUM_STRMS-1 :0]   avg_noise_valid ; 
logic [NUM_STRMS-1 :0]   avg_noise_ready  ; //noise_stream_ready;
logic [NUM_STRMS-1 :0]   avg_noise_last  ; 
logic [OUT_WIDTH  :0] noise_sum[8],noise_sum_1[4],noise_sum_2[2],noise_sum_3,noise_var_d_i ; 

logic [NUM_STRMS -1 :0] noise_var_valid_i,noise_valid_temp_1,noise_valid_temp_2,noise_valid_temp_3; 
logic [NUM_STRMS -1 :0] noise_var_last_i, noise_last_temp_1,noise_last_temp_2,noise_last_temp_3; 

assign avg_noise_ready = {16{noise_stream_ready || !noise_stream_valid}} ;

skidbuffer #(
    .DW(OUT_WIDTH + 1 )
) inst_mul 
(
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(noise_stream_valid_i),
    .input_tready(noise_stream_ready_i),
    .input_tdata({noise_stream_data_i,noise_stream_last_i}),
    .output_tvalid(noise_stream_valid),
    .output_tready(noise_stream_ready),
    .output_tdata({noise_stream_data, noise_stream_last})
);

genvar i ; 
generate 
    for( i = 0 ; i< NUM_STRMS ; i++ ) begin : noise_stream
    Noise_variance_stream_top  #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_A (AXB_IN_A),
      . AXB_IN_REAL(AXB_IN_REAL),
      . AXB_IN_B (AXB_IN_B),
      . A_SQ_IN_A(A_SQ_IN_A),
      . A_SQ_IN_OUT(A_SQ_IN_OUT),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . IN_ACC (IN_ACC),
      . OUT_WIDTH(OUT_WIDTH),
      . OUT_ACC ( OUT_ACC),
      .  MAX_ACC (MAX_ACC)
      ) dut(
        .clk(clk),
        .reset_n(reset_n),
        .dmrs_data(dmrs_data[i]),
       .dmrs_valid(dmrs_valid[i]),
       .dmrs_last(dmrs_last[i]),
       .dmrs_ready(dmrs_ready[i]),
       .rx_dmrs_data(rx_dmrs_data[i]),
       .rx_dmrs_valid(rx_dmrs_valid[i]),
       .rx_dmrs_last(rx_dmrs_last[i]),
       .rx_dmrs_ready(rx_dmrs_ready[i]),
       .h_tdata(h_tdata[i]),
       .h_tvalid(h_tvalid[i]),
       .h_tlast(h_tlast[i]),
       .h_tready(h_tready[i]),
       .avg_noise_data(avg_noise_data[i]),
       .avg_noise_valid(avg_noise_valid[i]),
       .avg_noise_ready(avg_noise_ready[i]),
       .avg_noise_last(avg_noise_last[i])   ,
       .TAF(TAF)
    ) ;
    end 
endgenerate


integer j ;

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_sum[0] <= 0 ; 
        noise_sum[1] <= 0 ; 
        noise_sum[2] <= 0 ; 
        noise_sum[3] <= 0 ; 
        noise_sum[4] <= 0 ; 
        noise_sum[5] <= 0 ; 
        noise_sum[6] <= 0 ; 
        noise_sum[7] <= 0 ; 
        noise_valid_temp_1 <= 16'd0 ; 
        noise_last_temp_1 <= 16'd0; 
    end 
    else if((avg_noise_valid  && avg_noise_ready ) ) begin 
          noise_sum[0] <= avg_noise_data[0] + avg_noise_data[1] ; 
          noise_sum[1] <= avg_noise_data[2] + avg_noise_data[3];
          noise_sum[2] <= avg_noise_data[4] + avg_noise_data[5];
          noise_sum[3] <= avg_noise_data[6] + avg_noise_data[7];
          noise_sum[4] <= avg_noise_data[8] + avg_noise_data[9] ;
          noise_sum[5] <= avg_noise_data[10]+ avg_noise_data[11];
          noise_sum[6] <= avg_noise_data[12] +  avg_noise_data[13] ; 
          noise_sum[7] <= avg_noise_data[14] + avg_noise_data[15] ; 
          noise_valid_temp_1 <= avg_noise_valid ; 
          noise_last_temp_1 <= avg_noise_last ; 
    end  
    else if(noise_valid_temp_1 && avg_noise_ready )  begin
        noise_valid_temp_1 <= 16'd0; 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_sum_1[0] <= 0 ; 
        noise_sum_1[1] <= 0 ; 
        noise_sum_1[2] <= 0 ; 
        noise_sum_1[3] <= 0 ; 
        noise_valid_temp_2 <= 0 ; 
    end 
    else if( noise_valid_temp_1  && avg_noise_ready ) begin 
        noise_sum_1[0] <= noise_sum[0] + noise_sum[1] ; 
        noise_sum_1[1] <= noise_sum[2] + noise_sum[3] ; 
        noise_sum_1[2] <= noise_sum[4] + noise_sum[5] ;
        noise_sum_1[3] <= noise_sum[6] + noise_sum[7] ; 
        noise_valid_temp_2  <=  noise_valid_temp_1 ; 
        noise_last_temp_2 <= noise_last_temp_1 ; 
    end 
    else if(noise_valid_temp_2 && avg_noise_ready)begin 
        noise_valid_temp_2 <= 0 ; 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_sum_2[0] <= 0 ; 
        noise_sum_2[1] <= 0 ; 
        noise_valid_temp_3 <= 0 ; 
    end 
    else if( noise_valid_temp_2  && avg_noise_ready  ) begin 
        noise_sum_2[0] <= noise_sum_1[0] + noise_sum_1[1]; 
        noise_sum_2[1] <= noise_sum_1[2] + noise_sum_1[3];
        noise_valid_temp_3  <= noise_valid_temp_2 ; 
        noise_last_temp_3   <= noise_last_temp_2 ; 

    end 
     else if(noise_valid_temp_3 && avg_noise_ready)begin  
        noise_valid_temp_3 <= 0 ; 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_var_d_i <= 0 ; 
        noise_var_valid_i   <= 0 ;

    end 
    else if( noise_valid_temp_3 && avg_noise_ready ) begin 
        noise_var_d_i <=  noise_sum_2[0] + noise_sum_2[1] ;  
        noise_var_valid_i   <= noise_valid_temp_3 ;
        noise_var_last_i <= noise_last_temp_3 ; 

    end 
    else if(noise_var_valid_i && avg_noise_ready)begin  
      noise_var_valid_i <= 0 ; 
  end 
end  


assign noise_stream_data_i = noise_var_d_i >> 4; 
assign noise_stream_valid_i = &noise_var_valid_i ; 
assign noise_stream_last_i = &noise_var_last_i ; 
endmodule 

