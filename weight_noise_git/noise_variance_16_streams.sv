/*
* Copyright (c) 2016-2022, WiSig Networks Pvt Ltd. All rights reserved.
* www.wisig.com
*
* All information containedin is property of WiSig Networks Pvt Ltd.
* unless otherwise explicitly mentioned.
*
* The intellectual and technical concepts in this file are proprietary
* to WiSig Networks and may be covered by granted or in process national
* and international patents and are protect by trade secrets and
* copyright law.
*
* Redistribution and use in source and binary forms of the content in
* this file, with or without modification are not permitted unless
* permission is explicitly granted by WiSig Networks.
*	
* General Information:
*----------------------
*	This is the top most module. 
*   The noise computed across different streams are averaged here to get single stream of noise
*  
* I/O ports           : 
*--------------------
*   dmrs_data          = 16 streams  input dmrs bits from dmrs buffer(input through slave axis data channel)
*	rx_dmrs_data       = 16 streams  input dmrs data from dmrs stage2 rx buffer (input through slave axis data channel)
*	h_tdata            = 16 streams  input h_datra from stage2 channel estimation (input through slave axis data channel)
*   noise_stream_data  = noise power averaged across all streams  (Out through master axis data channel) 
* Q Formats          :
*------------------
*	1. Q 
*	2. Q 
*	3. Q 
* --------------
* Date (dd/mm/yy)         Author              Description of Change
* ------------------------------------------------------------------
*                         Vijaya K             Initial Version
*/
//************************************************************************************************//
`timescale 1ns/1ps
module noise_variance_16_streams #(
   
  parameter DW_DMRS = 2 ,
  parameter DW_REAL = 16 ,
  parameter DW_IN = DW_REAL * 2 ,
  parameter DATA_WIDTH = 32,
  parameter AXB_IN_REAL = 16,
  parameter A_SQ_OUT_WIDTH = 27,
  parameter OUT_WIDTH = 30 ,
  parameter NOISE_AVG_OUT = 27 ,  
  parameter NUM_STRMS = 16 ,
  parameter C_OUT_REAL = 24,
  parameter C_OUT_WIDTH = 48,
  parameter NOISE_OUT = 32
)
(
    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,
    input [2:0] num_layers ,
    // 16 streams of reference dmrs data 
    input  logic  [NUM_STRMS-1 :0] [DW_DMRS -1 :0]  dmrs_data,
    input  logic  [NUM_STRMS-1 :0]                  dmrs_valid,
    input  logic  [NUM_STRMS-1 :0]                  dmrs_last,
    output logic  [NUM_STRMS-1 :0]                  dmrs_ready,
   // 16 streams of received dmrs data 
    input  logic [NUM_STRMS-1 :0] [DATA_WIDTH -1 :0]rx_dmrs_data,
    input  logic [NUM_STRMS-1 :0]                   rx_dmrs_valid,
    input  logic [NUM_STRMS-1 :0]                   rx_dmrs_last,
    output logic [NUM_STRMS-1 :0]                   rx_dmrs_ready,
   // 16 streams of h_data 
    input  logic  [NUM_STRMS-1 :0] [DW_IN - 1:0]    h_tdata,
    input  logic  [NUM_STRMS-1 :0]                  h_tvalid,
    input  logic  [NUM_STRMS-1 :0]                  h_tlast ,
    output logic  [NUM_STRMS-1 :0]                  h_tready, 
  // 16 streams of phasor data    
    input  logic  [NUM_STRMS-1 :0] [DW_IN - 1:0]    phasor_tdata,
    input  logic  [NUM_STRMS-1 :0]                  phasor_tvalid,
    input  logic  [NUM_STRMS-1 :0]                  phasor_tlast ,
    output logic  [NUM_STRMS-1 :0]                  phasor_tready, 
  // output data 
    output  logic  [NOISE_OUT -1 :0 ] noise_stream_data,
    output  logic                     noise_stream_valid,
    input   logic                     noise_stream_ready,
    output  logic                     noise_stream_last
) ;

// internal registers 
logic  [NOISE_OUT -1 :0 ] noise_stream_data_i ;
logic   noise_stream_valid_i ; 
logic   noise_stream_ready_i ; 
logic   noise_stream_last_i ; 

logic [NUM_STRMS-1 :0]  [NOISE_AVG_OUT -1 :0 ] avg_noise_data ; 
logic [NUM_STRMS-1 :0]   avg_noise_valid ; 
logic [NUM_STRMS-1 :0]   avg_noise_ready  ; 
logic [NUM_STRMS-1 :0]   avg_noise_last  ; 
logic [NOISE_OUT   :0]   noise_sum[8],noise_sum_1[4],noise_sum_2[2],noise_var_d_i ; 

logic [NUM_STRMS -1 :0] noise_var_valid_i,noise_valid_temp_1,noise_valid_temp_2,noise_valid_temp_3; 
logic [NUM_STRMS -1 :0] noise_var_last_i, noise_last_temp_1,noise_last_temp_2,noise_last_temp_3; 

// assign output ready 
assign avg_noise_ready = {16{noise_stream_ready || !noise_stream_valid}} ;

// skid buffer for output data 
skidbuffer #(
    .DW(NOISE_OUT + 1 )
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

// 16 instantiations of noise_variance single stream 
genvar i ; 
generate 
    for( i = 0 ; i< NUM_STRMS ; i++ ) begin : noise_stream
    Noise_variance_stream_top  #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_REAL(AXB_IN_REAL),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . OUT_WIDTH(OUT_WIDTH),
      . C_OUT_REAL(C_OUT_REAL),
      . C_OUT_WIDTH(C_OUT_WIDTH),
      . NOISE_AVG_OUT(NOISE_AVG_OUT)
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
       .phasor_tdata(phasor_tdata[i]),
       .phasor_tvalid(phasor_tvalid[i]),
       .phasor_tlast(phasor_tlast[i]) ,
       .phasor_tready(phasor_tready[i]), 
       .avg_noise_data(avg_noise_data[i]),
       .avg_noise_valid(avg_noise_valid[i]),
       .avg_noise_ready(avg_noise_ready[i]),
       .avg_noise_last(avg_noise_last[i])   ,
       .TAF(TAF)
    ) ;
    end 
endgenerate


// output computation 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_sum[0]       <= 0 ; 
        noise_sum[1]       <= 0 ; 
        noise_sum[2]       <= 0 ; 
        noise_sum[3]       <= 0 ; 
        noise_sum[4]       <= 0 ; 
        noise_sum[5]       <= 0 ; 
        noise_sum[6]       <= 0 ; 
        noise_sum[7]       <= 0 ; 
        noise_valid_temp_1 <= 16'd0 ; 
        noise_last_temp_1  <= 16'd0; 
    end 
    else if((avg_noise_valid  && avg_noise_ready ) ) begin 
          noise_sum[0]       <= avg_noise_data[0]  + avg_noise_data[1]   ; 
          noise_sum[1]       <= avg_noise_data[2]  + avg_noise_data[3]   ;
          noise_sum[2]       <= avg_noise_data[4]  + avg_noise_data[5]   ;
          noise_sum[3]       <= avg_noise_data[6]  + avg_noise_data[7]   ;
          noise_sum[4]       <= avg_noise_data[8]  + avg_noise_data[9]   ;
          noise_sum[5]       <= avg_noise_data[10] + avg_noise_data[11]  ;
          noise_sum[6]       <= avg_noise_data[12] + avg_noise_data[13]  ; 
          noise_sum[7]       <= avg_noise_data[14] + avg_noise_data[15]  ; 
          noise_valid_temp_1 <= avg_noise_valid  ; 
          noise_last_temp_1  <= avg_noise_last   ; 
    end  
    else if(noise_valid_temp_1 && avg_noise_ready )  begin
        noise_valid_temp_1 <= 16'd0; 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_sum_1[0]     <= 0 ; 
        noise_sum_1[1]     <= 0 ; 
        noise_sum_1[2]     <= 0 ; 
        noise_sum_1[3]     <= 0 ; 
        noise_valid_temp_2 <= 0 ; 
        noise_last_temp_2  <= 0 ; 
    end 
    else if( noise_valid_temp_1  && avg_noise_ready ) begin 
        noise_sum_1[0]      <= noise_sum[0] + noise_sum[1] ; 
        noise_sum_1[1]      <= noise_sum[2] + noise_sum[3] ; 
        noise_sum_1[2]      <= noise_sum[4] + noise_sum[5] ;
        noise_sum_1[3]      <= noise_sum[6] + noise_sum[7] ; 
        noise_valid_temp_2  <=  noise_valid_temp_1 ; 
        noise_last_temp_2   <= noise_last_temp_1 ; 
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
        noise_last_temp_3 <= 0 ; 
    end 
    else if( noise_valid_temp_2  && avg_noise_ready  ) begin 
        noise_sum_2[0]      <= noise_sum_1[0] + noise_sum_1[1]; 
        noise_sum_2[1]      <= noise_sum_1[2] + noise_sum_1[3];
        noise_valid_temp_3  <= noise_valid_temp_2 ; 
        noise_last_temp_3   <= noise_last_temp_2 ; 

    end 
     else if(noise_valid_temp_3 && avg_noise_ready)begin  
        noise_valid_temp_3 <= 0 ; 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        noise_var_d_i       <= 0 ; 
        noise_var_valid_i   <= 0 ;
        noise_var_last_i    <= 0 ; 

    end 
    else if( noise_valid_temp_3 && avg_noise_ready ) begin 
        noise_var_d_i       <=  noise_sum_2[0] + noise_sum_2[1] ;  
        noise_var_valid_i   <= noise_valid_temp_3 ;
        noise_var_last_i    <= noise_last_temp_3 ; 

    end 
    else if(noise_var_valid_i && avg_noise_ready)begin  
      noise_var_valid_i <= 0 ; 
  end 
end  

// assigning output 
assign noise_stream_data_i  = (num_layers == 2) ? noise_var_d_i >> 4 : noise_var_d_i >> 4; 
assign noise_stream_valid_i = &noise_var_valid_i ; 
assign noise_stream_last_i  = &noise_var_last_i ; 
endmodule 

