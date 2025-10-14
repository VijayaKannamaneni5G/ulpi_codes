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
*  This module will do complex multiplication of HX_data(a) with phasor data(b)
* 
* I/O Ports           : 
* ---------------------
*	a_data = input  HX data from gen_HX module (through slave axis data channel)
*	b_data = input  phasor data (e^(j*theta)) from channel estimation (through slave axis data channel)
*	mul_data = complex multiplication of a and b (Out through master axis data channel) 
* 
* Q formats
*------------------
*	1. Q 32 bit hx_data 
*	2. Q 32 bit phasordata 
*	3. Q 64 bit output data 
* --------------
* Date (dd/mm/yy)         Author              Description of Change
* ------------------------------------------------------------------
*                         Vijaya K             Initial Version
*/
//************************************************************************************************//

module axb_mul #(
    parameter DATA_WIDTH = 32 ,
    parameter IN_REAL = 16
)
(
    input clk,
    input reset_n,
  //input 32 bit hx data - AXIS Channel
    input  logic [DATA_WIDTH -1 :0] a_data, 
    input  logic a_valid,
    output logic a_ready, 
    input  logic a_last,
  //input 32 bit phasor data - AXIS Channel
    input  logic [DATA_WIDTH -1 :0] b_data, 
    input  logic b_valid,
    output logic b_ready, 
    input logic b_last,
  //output 64 bit data - AXIS Channel 
    output logic [DATA_WIDTH*2 -1 :0] mul_data,
    output logic mul_valid,
    input  logic mul_ready,
    output logic mul_last

) ; 
//internal registers 
logic a_valid_1 ; 
logic b_valid_1 ; 
logic a_last_1 ,b_last_1; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 :    0] a_real,a_imag,b_real,b_imag;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 :    0] a_real_reg,a_imag_reg,b_real_reg,b_imag_reg;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 :    0] a_real_reg_1,a_imag_reg_1,b_real_reg_1,b_imag_reg_1;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [IN_REAL -1 :    0] a_real_reg_2,a_imag_reg_2,b_real_reg_2,b_imag_reg_2;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH - 1 :0] ab_mul_real_reg,ab_mul_imag_reg  ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH - 1 :0] ab_mul_real_reg_1,ab_mul_imag_reg_1 ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH - 1 :0] ab_real_sum, ab_imag_sum ,out_real,out_imag;     
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH - 1 :0] out_real_final,out_imag_final;          
 logic valid_pipe[6];
 logic last_pipe[6] ;  
// internal registes for skid buffer
 logic [DATA_WIDTH -1 :0] a_data_i ; 
 logic a_valid_i ; 
 logic a_ready_i ;  
 logic a_last_i ; 

 logic [DATA_WIDTH -1 :0] b_data_i ; 
 logic b_valid_i ; 
 logic b_ready_i ;  
 logic b_last_i ; 

 logic [DATA_WIDTH*2 -1 :0] mul_data_i ; 
 logic mul_valid_i ; 
 logic mul_ready_i ;
 logic mul_last_i ; 

 // hx_data input skid buffer 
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
// phasor_data for input  skid buffer 
skidbuffer #(
    .DW(DATA_WIDTH + 1 )
) inst_b (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(b_valid),
    .input_tready(b_ready),
    .input_tdata({b_data,b_last}),
    .output_tvalid(b_valid_i),
    .output_tready(b_ready_i),
    .output_tdata({b_data_i,b_last_i})
);
// output data skid buffer  
skidbuffer #(
    .DW(DATA_WIDTH*2 +1 )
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
assign a_ready_i =  (!a_valid_i) || (mul_ready_i && b_valid_i) ; 
assign b_ready_i =  (!b_valid_i) || (mul_ready_i && a_valid_i); 

// splitting a_data into real and imaginary
always_ff@(posedge clk) begin 
    if(!reset_n)begin 
        a_real    <= 0 ;
        a_imag    <= 0 ; 
        a_valid_1 <= 0 ; 
        a_last_1  <= 0 ; 
    end 
 else if(a_ready_i && a_valid_i)begin 
        a_real    <= a_data_i[IN_REAL -1  :0] ; 
        a_imag    <= a_data_i[DATA_WIDTH -1 : IN_REAL] ; 
        a_valid_1 <= a_valid_i ; 
        a_last_1  <= a_last_i ; 
 end   
 else if(a_ready_i)begin 
         a_valid_1  <= 0; 
         a_last_1   <= 0 ; 
 end
end 

// splitting b_data into real and imaginary 
always_ff@(posedge clk) begin 
    if(!reset_n)begin 
        b_real    <= 0 ;
        b_imag    <= 0 ; 
        b_valid_1 <= 0 ; 
        b_last_1 <= 0 ; 
    end 
 else if(b_ready_i && b_valid_i)begin 
        b_real    <= b_data_i[IN_REAL -1  :0] ; 
        b_imag    <= b_data_i[DATA_WIDTH -1 : IN_REAL] ; 
        b_valid_1 <= b_valid_i ; 
        b_last_1  <= b_last_i ; 
 end   
 else if( b_ready_i)begin 
       b_valid_1 <= 0 ;    
       b_last_1  <= 0 ;    
 end
end 

// stage1  pipelining of a and b data
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg    <= 0 ; 
        b_real_reg    <= 0 ; 
        a_imag_reg    <= 0 ; 
        valid_pipe[0] <= 0 ; 
        b_imag_reg    <= 0 ; 
        last_pipe[0]  <= 0 ; 
    end 
    else if(mul_ready_i)begin 
        a_real_reg    <= a_real ; 
        b_real_reg    <= b_real ; 
        a_imag_reg    <= a_imag ; 
        b_imag_reg    <= -b_imag ; 
        valid_pipe[0] <= b_valid_1 && a_valid_1 ; 
        last_pipe[0]  <= a_last_1 && b_last_1;
    end 
end 

// stage2 pipelining 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg_1   <= 0 ; 
        b_real_reg_1   <= 0 ; 
        a_imag_reg_1   <= 0 ; 
        b_imag_reg_1   <= 0 ;         
        valid_pipe[1]  <= 0 ; 
        last_pipe[1]   <= 0 ; 
    end   
    else if(mul_ready_i)begin 
        a_real_reg_1  <=  a_real_reg    ; 
        b_real_reg_1  <=  b_real_reg    ; 
        a_imag_reg_1  <=  a_imag_reg    ; 
        b_imag_reg_1  <=  b_imag_reg    ; 
        valid_pipe[1] <=  valid_pipe[0] ; 
        last_pipe[1]  <=  last_pipe[0]  ; 
    end 
end 
// stage3 pipelining 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg_2 <= 0 ; 
        b_real_reg_2 <= 0 ; 
        a_imag_reg_2 <= 0 ; 
        b_imag_reg_2 <= 0 ;       
        valid_pipe[2]<= 0 ;  
         last_pipe[2] <= 0;  
    end 
    else if(mul_ready_i)begin 
        a_real_reg_2  <=  a_real_reg_1 ; 
        b_real_reg_2  <=  b_real_reg_1 ; 
        a_imag_reg_2  <=  a_imag_reg_1 ; 
        b_imag_reg_2  <=  b_imag_reg_1 ; 
        valid_pipe[2] <=  valid_pipe[1]; 
        last_pipe[2]  <= last_pipe[1]  ;
    end 
end 

// muliplication in stage 4
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
          ab_mul_real_reg   <= 0 ; 
          ab_mul_real_reg_1 <= 0 ; 
          ab_mul_imag_reg   <= 0 ; 
          ab_mul_imag_reg_1 <= 0 ; 
          valid_pipe[3]     <= 0 ; 
          last_pipe[3]      <= 0 ;  
    end  
    else if(mul_ready_i) begin 
        ab_mul_real_reg   <= a_real_reg_2 * b_real_reg_2 ; 
        ab_mul_real_reg_1 <= a_imag_reg_2 * b_imag_reg_2 ;       
        ab_mul_imag_reg   <= a_real_reg_2 * b_imag_reg_2 ; 
        ab_mul_imag_reg_1 <= a_imag_reg_2 * b_real_reg_2 ;       
        valid_pipe[3]     <= valid_pipe[2]               ; 
        last_pipe[3]      <= last_pipe[2]                ;      
    end 
end 

//  addition and subtraction for real and imaginary outputs
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        ab_real_sum       <= 0 ; 
        ab_imag_sum       <= 0 ;   
        valid_pipe[4]     <= 0 ; 
        last_pipe[4]      <= 0 ; 
    end 
    else if(mul_ready_i) begin 
        ab_real_sum       <= ab_mul_real_reg - ab_mul_real_reg_1 ; 
        ab_imag_sum       <= ab_mul_imag_reg + ab_mul_imag_reg_1 ;        
        valid_pipe[4]     <=  valid_pipe[3]                      ;      
        last_pipe[4]      <=  last_pipe[3]                       ; 
    end     
end 
// pipelining the output 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        out_real      <= 0 ; 
        out_imag      <= 0 ; 
        valid_pipe[5] <= 0 ; 
        last_pipe[5]  <= 0 ;   
    end 
    else if(mul_ready_i) begin 
        out_real      <=  ab_real_sum    ; 
        out_imag      <=  ab_imag_sum    ; 
        valid_pipe[5] <=  valid_pipe[4]  ;   
        last_pipe[5]  <=  last_pipe[4]   ;    
    end 
end 
// output data,valid and last assignments
assign mul_data_i   = {out_imag ,out_real} ; 
assign mul_valid_i  = valid_pipe[5]        ; 
assign mul_last_i   = last_pipe[5]         ; 

endmodule 