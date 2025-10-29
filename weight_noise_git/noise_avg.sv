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
*	This module will divide the accumulated samples with TAF factor.  
* 
* I/O ports           : 
*--------------------
*   m_data     = input data from the noise_acc module (input through slave axis data channel)
*	noise_data = output of noise_avg module (Out through master axis data channel) 
*	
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
module noise_avg #(
    parameter IN_WIDTH = 24,
    parameter OUT_WIDTH = 21
)
(
    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,

    input   logic [IN_WIDTH -1 :0 ] m_data,
    input   logic  m_valid,
    output  logic  m_ready,
    input   logic  m_last,

    output  logic [OUT_WIDTH -1 :0 ] noise_data,
    output  logic  noise_valid,
    input   logic  noise_ready,
    output  logic  noise_last
) ; 
 logic [IN_WIDTH -1 :0 ] m_data_i ; 
 logic  m_valid_i ; 
 logic  m_ready_i ; 
 logic  m_last_i  ; 

 logic [OUT_WIDTH -1 :0 ] noise_data_i ; 
 logic  noise_valid_i ; 
 logic  noise_ready_i ; 
 logic  noise_last_i  ; 

skidbuffer #(
    .DW(IN_WIDTH + 1)
) inst_in (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(m_valid),
    .input_tready(m_ready),
    .input_tdata({m_data, m_last}),
    .output_tvalid(m_valid_i),
    .output_tready(m_ready_i),
    .output_tdata({m_data_i,m_last_i})
);

skidbuffer #(
    .DW(OUT_WIDTH + 1)
) inst_out (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(noise_valid_i),
    .input_tready(noise_ready_i),
    .input_tdata({noise_data_i, noise_last_i}),
    .output_tvalid(noise_valid),
    .output_tready(noise_ready),
    .output_tdata({noise_data,noise_last})
);


  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic valid_1,valid_2,valid_3,valid_4,valid_5 ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic last_1,last_2,last_3,last_4,last_5 ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic [15:0]avg_factor,avg_factor_1,avg_factor_2,avg_factor_3; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [OUT_WIDTH -1 :0 ] noise_reg ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [45:0]noise_reg_1,noise_reg_2,noise_reg_3,noise_reg_4 ; 
always_ff@(posedge clk) begin 
    if(!reset_n) begin 
        avg_factor <= 0; 
    end 
    else if(TAF == 6)begin 
        avg_factor <= 16'h2aab ; 
    end 
    else if(TAF == 12)begin 
        avg_factor <=16'h1556 ; 
    end 
    else if(TAF == 24)begin 
        avg_factor <= 16'h0aab ; 
    end 
    else begin 
        avg_factor <= 0 ; 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin  
        noise_reg <= 0 ; 
        valid_1 <= 0 ; 
        last_1 <= 0 ; 
    end
    else if(m_valid_i && m_ready_i)begin 
        noise_reg <= m_data_i; 
        valid_1 <= 1 ; 
        last_1 <= m_last_i ; 
		avg_factor_1 <= avg_factor ; 
    end 
    else if(valid_1 && m_ready_i) begin 
        valid_1 <= 0 ; 
    end 
    else begin 
        noise_reg <= noise_reg ; 
        valid_1 <= valid_1 ; 
    end 
end 


always_ff@(posedge clk)begin 
    if(!reset_n)begin  
          noise_reg_1  <= 0 ; 
          noise_reg_2  <= 0 ; 
          noise_reg_3  <= 0 ; 
          noise_reg_4  <= 0 ; 
          valid_2 <= 0 ; 
          valid_3 <= 0 ; 
          valid_4 <= 0 ; 
          valid_5 <= 0 ; 
          last_2 <=  0 ; 
          last_3 <=  0 ; 
          last_4 <=  0 ; 
          last_5 <=  0 ; 
    end
    else if(m_ready_i)begin 
        noise_reg_1 <= noise_reg * avg_factor_1; 
        noise_reg_2 <= noise_reg_1 ; 
        noise_reg_3 <= noise_reg_2 ; 
        noise_reg_4 <= noise_reg_3 ; 
        valid_2 <= valid_1 ;  
        valid_3 <= valid_2 ; 
        valid_4 <= valid_3 ; 
        valid_5 <= valid_4 ; 
        last_2 <= last_1 ; 
        last_3 <= last_2 ; 
        last_4 <= last_3 ; 
        last_5 <= last_4 ; 

    end 
    // else if(valid_2 && m_ready_i) begin 
    //     valid_2 <= 0 ; 
    // end 
    // else begin 
    //     noise_reg_1 <= noise_reg_1 ; 
    //     valid_2 <= valid_2 ; 
    // end 
end 


// always_ff@(posedge clk)begin 
//     if(!reset_n)begin  
//         noise_reg_2 <= 0 ; 
//         valid_3 <= 0 ; 
//     end
//     else if(valid_2 && m_ready_i)begin 
//         noise_reg_2 <= noise_reg_1; 
//         valid_3 <= valid_2 ;  
//         last_3 <= last_2 ; 
// 		    avg_factor_3 <= avg_factor_2 ; 
//     end 
//     else if(valid_3 && m_ready_i) begin 
//         valid_3 <= 0 ; 
//     end 
//     else begin 
//         noise_reg_2 <= noise_reg_2 ; 
//         valid_3 <= valid_3 ; 
//     end 
// end 

// always_ff@(posedge clk)begin 
//     if(!reset_n)begin  
//         noise_reg_3 <= 0 ; 
//         valid_4 <= 0 ; 
//     end
//     else if(valid_3 && m_ready_i)begin 
//         noise_reg_3 <= noise_reg_2  ; //* avg_factor_3 ; 
//         valid_4 <= valid_3 ;  
//         last_4 <= last_3 ; 
//     end 
//     else if(valid_4 && m_ready_i) begin 
//         valid_4 <= 0 ; 
//     end 
//     else begin 
//         noise_reg_3 <= noise_reg_3 ; 
//         valid_4 <= valid_4 ; 
//     end 
// end 
// always_ff@(posedge clk)begin 
//     if(!reset_n)begin 
//         noise_reg_4 <= 0 ; 
//         valid_5 <= 0 ; 
//     end 
//     else if(noise_ready_i)begin 
//         noise_reg_4  <= noise_reg_3 ; 
//         valid_5  <= valid_4 ; 
//         last_5 <= last_4 ; 
//     end
// end 

assign noise_data_i = noise_reg_4[43:16] ; 
assign noise_valid_i = valid_5 ; 
assign noise_last_i = last_5 ; 
assign m_ready_i = !noise_valid_i || noise_ready_i ; 
endmodule