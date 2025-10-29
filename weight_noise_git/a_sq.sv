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
*	This module will compute absolute square of input data.
*
*  I/O ports       : 
*  ---------------
*   a_data   = output of y_minus_hx module (input through slave axis data channel)
*	mul_data = sum of squares of real and imaginary values of a_data (Out through master axis data channel) 
* 
*  Q formats 
*------------------
*	1. Q 32 bit  input 
*	2. Q 32 bit  output 
* --------------
* Date (dd/mm/yy)         Author              Description of Change
* ------------------------------------------------------------------
*                         Vijaya K             Initial Version
*/
//************************************************************************************************//
module a_sq #(
    parameter DATA_WIDTH = 32 ,
    parameter IN_REAL = 16,
    parameter OUT_DATA_WIDTH = 21
)
(
    input clk,
    input reset_n,
  // input data - AXI stream 
    input  logic [DATA_WIDTH -1 :0] a_data, 
    input  logic a_valid,
    output logic a_ready, 
    input  logic a_last,
  // output data - AXI stream 
    output logic [OUT_DATA_WIDTH -1 :0] mul_data,
    output logic mul_valid,
    input  logic mul_ready,
    output logic mul_last

) ; 
//internal registers 

 logic [DATA_WIDTH -1 :0] a_data_i ; 
 logic a_valid_i ; 
 logic a_ready_i ;  
 logic a_last_i ; 

 logic [OUT_DATA_WIDTH -1 :0] mul_data_i ; 
 logic mul_valid_i ; 
 logic mul_ready_i ;
 logic mul_last_i ; 

 logic valid_pipe[6];
 logic last_pipe[6] ;  
 logic a_valid_1 ; 
 logic a_last_1 ; 

 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 : 0] a_real,a_imag;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 : 0] a_real_reg,a_imag_reg;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 : 0] a_real_reg_1,a_imag_reg_1;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 : 0] a_real_reg_2,a_imag_reg_2 ; 

 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH  :0 ]   ab_mul_real_reg,ab_mul_imag_reg  ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH : 0 ]   ab_mul_real_reg_1 ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH : 0 ]   ab_real_sum ;    
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH : 0 ]   out_real ;           
// skid buffer for input data 
skidbuffer #(
    .DW(DATA_WIDTH + 1)
) inst_a (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(a_valid),
    .input_tready(a_ready),
    .input_tdata({a_data, a_last}),
    .output_tvalid(a_valid_i),
    .output_tready(a_ready_i),
    .output_tdata({a_data_i,a_last_i})
);
// skid buffer for output data 
skidbuffer #(
    .DW(OUT_DATA_WIDTH + 1 )
) inst_mul 
(
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(mul_valid_i),
    .input_tready(mul_ready_i),
    .input_tdata({mul_data_i,mul_last_i}),
    .output_tvalid(mul_valid),
    .output_tready(mul_ready),
    .output_tdata({mul_data, mul_last})
);

  
// output ready assignment 
assign a_ready_i =  (!mul_valid_i || mul_ready_i); 

// splitting input data into real and imaginary 
always_ff@(posedge clk) begin 
    if(!reset_n)begin 
        a_real    <= 0 ;
        a_imag    <= 0 ; 
        a_valid_1 <= 0 ; 
        a_last_1  <= 0 ; 
    end 
 else if(a_ready_i && a_valid_i)begin 
        a_real    <= a_data_i[IN_REAL -1  :0]          ; 
        a_imag    <= a_data_i[DATA_WIDTH -1 : IN_REAL] ; 
        a_valid_1 <= a_valid_i                         ; 
        a_last_1  <= a_last_i                          ; 
 end   
 else if(a_valid_1 && a_ready_i)begin 
         a_valid_1  <= 0 ; 
         a_last_1   <= 0 ; 
 end
end 

// stage 1 pipelining of input data 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg    <= 0 ; 
        a_imag_reg    <= 0 ; 
        valid_pipe[0] <= 0 ; 
        last_pipe[0]  <= 0 ; 
    end 
    else if(mul_ready_i)begin 
        a_real_reg    <= a_real ; 
        a_imag_reg    <= a_imag ; 
        valid_pipe[0] <= a_valid_1 ; 
        last_pipe[0]  <= a_last_1 ;
    end 
end 

// stage 2 pipelining 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg_1  <= 0 ; 
        a_imag_reg_1  <= 0 ;     
        valid_pipe[1] <= 0 ; 
        last_pipe[1]  <= 0 ; 
    end 
    else if(mul_ready_i )begin 
        a_real_reg_1  <=  a_real_reg   ;  
        a_imag_reg_1  <=  a_imag_reg   ; 
        valid_pipe[1] <= valid_pipe[0] ; 
        last_pipe[1]  <= last_pipe[0]  ; 
    end 
end 
// stage 3 pipeling 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg_2  <= 0 ; 
        a_imag_reg_2  <= 0 ; 
        valid_pipe[2] <= 0 ;  
         last_pipe[2] <= 0 ;  
    end 
    else if(mul_ready_i)begin 
        a_real_reg_2  <=  a_real_reg_1  ; 
        a_imag_reg_2  <=  a_imag_reg_1  ; 
        valid_pipe[2] <=  valid_pipe[1] ; 
        last_pipe[2]  <=  last_pipe[1]  ;
    end 
end 

//  computing real^2 and imaginary^2 of input data 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
          ab_mul_real_reg   <= 0 ; 
          ab_mul_real_reg_1 <= 0 ; 
          valid_pipe[3]     <= 0 ; 
          last_pipe[3]      <= 0 ; 
    end 
    else if(mul_ready_i) begin 
        ab_mul_real_reg   <= a_real_reg_2 * a_real_reg_2 ; 
        ab_mul_real_reg_1 <= a_imag_reg_2 * a_imag_reg_2 ;         
        valid_pipe[3]     <= valid_pipe[2]               ; 
        last_pipe[3]      <= last_pipe[2]                ;      
    end 
end 
// summing the computed result 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        ab_real_sum       <= 0 ; 
        valid_pipe[4]     <= 0 ; 
        last_pipe[4]      <= 0 ; 
    end 
    else if(mul_ready_i ) begin 
        ab_real_sum       <= ab_mul_real_reg + ab_mul_real_reg_1 ; 
        valid_pipe[4]     <=  valid_pipe[3] ;      
        last_pipe[4]      <=  last_pipe[3]  ; 
    end     
end 
// registering the output 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        out_real      <= 0 ; 
        valid_pipe[5] <= 0 ; 
         last_pipe[5] <= 0 ;   
    end 
    else if(mul_ready_i) begin 
        out_real          <= ab_real_sum    ; 
        valid_pipe[5]     <=  valid_pipe[4] ;   
        last_pipe[5]      <=  last_pipe[4]  ;    
    end 
end 
// assigning the output 
assign mul_data_i   = out_real[38:12] ; //11.16
assign mul_valid_i  = valid_pipe[5] ; 
assign mul_last_i   = last_pipe[5]  ; 

endmodule 