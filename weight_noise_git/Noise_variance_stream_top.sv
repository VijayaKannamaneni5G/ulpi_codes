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
*	This is the top module for single stream noise power calculation 
* 
* I/O ports           : 
*--------------------
*   dmrs_data      =  input dmrs bits from dmrs buffer(input through slave axis data channel)
*	 rx_dmrs_data   =  input dmrs data from dmrs stage2 rx buffer (input through slave axis data channel)
*	 h_tdata        =  input h_datra from stage2 channel estimation (input through slave axis data channel)
*   avg_noise_data =  output of noise_avg module (Out through master axis data channel) 
* Q Formats          :
*------------------
*	1. Q 32 bit  s_data
*	2. Q 64 bit  m_data 
*	3. Q 32 bit  output  
* --------------
* Date (dd/mm/yy)         Author              Description of Change
* ------------------------------------------------------------------
*                         Vijaya K             Initial Version
*/
//************************************************************************************************//
module Noise_variance_stream_top #(
  parameter DW_DMRS = 2 ,
  parameter DW_REAL = 16 ,
  parameter DW_IN = DW_REAL * 2 ,
  parameter DATA_WIDTH = 32,
  parameter AXB_IN_REAL = 16,
  parameter A_SQ_OUT_WIDTH = 27,
  parameter OUT_WIDTH = 30 ,
  parameter NOISE_AVG_OUT = 27,
  parameter C_OUT_REAL = 24,
  parameter C_OUT_WIDTH = 48

)
(
    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,

    input  logic  [DW_DMRS -1 :0]  dmrs_data,
    input  logic                   dmrs_valid,
    input  logic                   dmrs_last,
    output logic                   dmrs_ready,

    input  logic [DATA_WIDTH -1 :0] rx_dmrs_data,
    input  logic                    rx_dmrs_valid,
    input  logic                    rx_dmrs_last,
    output logic                    rx_dmrs_ready,

    input  logic  [DW_IN - 1:0] h_tdata,
    input  logic                h_tvalid,
    input  logic                h_tlast ,
    output logic                h_tready, 

    input  logic  [DW_IN - 1:0] phasor_tdata,
    input  logic                phasor_tvalid,
    input  logic                phasor_tlast ,
    output logic                phasor_tready, 
    
     output  logic [NOISE_AVG_OUT -1 :0 ] avg_noise_data,
     output  logic                        avg_noise_valid,
     input   logic                        avg_noise_ready,
     output  logic                        avg_noise_last

) ;

     logic [OUT_WIDTH -1 :0 ] noise_data;
     logic  noise_valid;
      logic  noise_ready;
     logic  noise_last ; 

    noise_stream #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_REAL(AXB_IN_REAL),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . OUT_WIDTH(OUT_WIDTH),
      . C_OUT_REAL(C_OUT_REAL),
      . C_OUT_WIDTH(C_OUT_WIDTH)
   
    ) noise_stream(
        .clk(clk),
        .reset_n(reset_n),
        .dmrs_data(dmrs_data),
       .dmrs_valid(dmrs_valid),
       .dmrs_last(dmrs_last),
       .dmrs_ready(dmrs_ready),
       .rx_dmrs_data(rx_dmrs_data),
       .rx_dmrs_valid(rx_dmrs_valid),
       .rx_dmrs_last(rx_dmrs_last),
       .rx_dmrs_ready(rx_dmrs_ready),
       .h_tdata(h_tdata),
       .h_tvalid(h_tvalid),
       .h_tlast(h_tlast),
       .h_tready(h_tready),
       .phasor_tdata(phasor_tdata),
       .phasor_tvalid(phasor_tvalid),
       .phasor_tlast(phasor_tlast) ,
       .phasor_tready(phasor_tready), 
       .noise_data(noise_data),
       .noise_valid(noise_valid),
       .noise_ready(noise_ready),
       .noise_last(noise_last),
       .TAF(TAF)
    ) ;


     noise_avg #(
        .IN_WIDTH(OUT_WIDTH),
        .OUT_WIDTH(NOISE_AVG_OUT)
     )
     noise_avg 
     (
        .clk(clk),
        .reset_n(reset_n),
        .m_data(noise_data),
        .m_valid(noise_valid),
        .m_ready(noise_ready),
        .m_last(noise_last),
        .noise_data(avg_noise_data),
        .noise_valid(avg_noise_valid),
        .noise_ready(avg_noise_ready),
        .noise_last(avg_noise_last),
        .TAF(TAF)

     ) ; 

endmodule 