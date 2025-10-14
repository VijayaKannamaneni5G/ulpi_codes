//! @copyright
//! <p> Copyright (c) 2016-2022, WiSig Networks Pvt Ltd. All rights reserved. www.wisig.com <br>
//! All information contained herein is property of WiSig Networks Pvt Ltd. unless otherwise
//! explicitly mentioned.
//! The intellectual and technical concepts in this file are proprietary to WiSig Networks and
//! may be covered by granted or in process national and international patents and are
//! protect by trade secrets and copyright law.
//! Redistribution and use in source and binary forms of the content in this file, with or
//! without modification are not permitted unless permission is explicitly granted by WiSig Networks. </p>
//!
//! @author @nikhil-wisig
//! @date 12-05-2022
//! @version 1.0
//! @brief module for computing the inverse of [H'H + S^2I] as part of PDSCH's channel estimation 
//! for 2T2R system
//!
//! <p>
//! 
//! </p>
//!
//! the input is of the form:
//! ```
//!      | p     a + ib | 
//! A =  | a - ib    q  |
//! ```
//!
//! det of the input |A| = pq - (a^2 + b^2)
//!
//! inv(in):
//! |    q      -a - ib | 
//! | -a + ib      p    | x (1/det_in)
//! 
//! Fixed point formats in the implementation:
//! ------------------------------------------
//! The input channel estimate for weight computation is assumed to be always in S2.14 and the 
//! computation H'H is found to fit into S5.14 which means the det should fit into S9.15. An additional
//! bit for sign is allocated for determinant as |A| can be a very small -ve value due to fixed point
//! quantisation. The inverse of |A| will need at least 15 bits for integer but the fractional part
//! width can be adjusted based on the accuracy required. 32 bits are being used for the time being 
//! which means Q format is U15.17 which can be reduced later if necessary
//! 
//! packing input data:
//! -------------------
//! (00_imag, 00_real) at the LSB
//! (10_imag, 10_real)
//! (01_imag, 01_real)
//! (11_imag, 11_real) at the MSB
//!
//! Change Log:
//! | Data       | Author | Description     |
//! |------------|--------|-----------------|
//! | 11-05-2022 | Nikhil | Initial Version |
//!
//! Resource Utilisation: 
//!
//! | LUT | FF  | DSPs | FMAX |       CONFIG        |
//! |:---:|:---:|:----:|:----:|:-------------------:|
//! | 634 | 557 |  27  | 443  | 2T2R, 19 IN, 24 OUT | - fmax is limited by the fp_reciprocal block.
//!
//! Fixed point formats:
//! --------------------
//! "det" and "inv_det": 
//! det is computed as pq - (a^2 + b^2) whose max value is determined by "pq". 
//! both p and q are in signed I_IN.F_IN which means pq can fit into 2*(I_IN - 1)
//!
//!
//! A negative det is not possible for the input because of the way it is computed.
//! The computation pq - (a^2 + b^2) comes out to be in the form of (|x - y|^2) where 
//! x and y are complex numbers. But, the value can go -ve because of the fixed point
//! quantisation. Hence, to cover all corner cases, signed is used for det here. It will
//! be rounded to 0 if it is found to be -ve.
//! Fixed point q format:
//! from 100k random simulations, it is found the max value can go up to 16k
//! and min value can go up to 2^-14. It is suggested to use Q16.16 with an
//! overflow detection flag.
//! 
//! inv_out = det_inv * adj
//! = Q16.16 x Q5.14 = Q21.30
//! 
 
module wn_pdschrx_matrixinv #(
    //! number of receiver antennas
    parameter int NRX = 2,
    //! maximum number of layers supported by the system
    parameter int MAX_LAYERS = 2,
    //! width of input - real/imag
    parameter int DW_IN_REAL = 32,
    //! width of integer part. Q format will be (I_IN, DW_IN_REAL - I_IN)
    parameter int I_IN = 8,
    //! total input width. The matrix dimensions are [MAX_LAYERS * MAX_LAYERS]. Additional MAX_LAYER is
    //! for real and imag. When MAX_LAYERS = 1, the input is always real.
    parameter int DW_IN = DW_IN_REAL * MAX_LAYERS * MAX_LAYERS * MAX_LAYERS,
    //! width of output - real/imag
    parameter int DW_OUT_REAL = 32,
    //! width of output integer part. Q format will be (I_OUT, DW_OUT_REAL - I_OUT)
    parameter int I_OUT = 17,
    //! total output width. 
    parameter int DW_OUT = DW_OUT_REAL * MAX_LAYERS * MAX_LAYERS * MAX_LAYERS,
    //! Number of bits for determinant. +8 bits are used for inverse of DET
    parameter int DW_DET = 32
) (
    //! System Clock
    input logic clk,
    //! reset_n
    input logic reset_n,
    //! clock enable
    input logic en,
    //! number of layers.
    input logic [2:0] num_layers,
    //! input H matrix
    input logic signed [DW_IN - 1:0] s_tdata,
    //! input tvalid
    input logic s_tvalid,
    input logic s_tlast,
    //! output H'H + S^2 I matrix
    output logic signed [DW_OUT - 1:0] m_tdata,
    //! output tvalid
    output logic m_tvalid,
    output logic m_tlast    
);
    
    //! number of bits for representing the fractional part
    localparam int F_IN = DW_IN_REAL - I_IN; 
    //! number of bits for representing the fractional part 
    localparam int F_OUT = DW_OUT_REAL - I_OUT;
    //! number of bits for representing the integer part for "det".
    // localparam int I_DET = 2 * (I_IN - 1);
    localparam int I_DET = 18;
    //! number of fractional bits for "det"
    localparam int F_DET = DW_DET - I_DET;
    //! number of integer bits for "inv_det"
    localparam int I_INV_DET = 17; //F_DET;
    //! number of fractional bits for "inv_det"
    localparam int F_INV_DET = 3 ; //F_DET; 
  
    //! bit width of inverse of det
    localparam int DW_INV_DET = 32 ; //I_INV_DET + F_INV_DET ;    // THIS CHANGE IS DOEN TO ENSURE Q32.32 format
    //! number of iterations for NR method
    localparam int NUM_ITERATIONS_NR = $clog2(DW_INV_DET) - 3;    
    //! total latency for NR inversion. 4x + 2 is for fp_reciprocal_nr, + 4 for shiftl, shiftr and lzc
    localparam int INVERSION_LATENCY = NUM_ITERATIONS_NR * 4 + 2 + 4 ;
    //! depth of the pipeline
    localparam int PIPE_DEPTH = 50 ; //INVERSION_LATENCY + 3 + 10 +2 + 2+2 +22 +1; 
    //! total number of bits to shift to assign internal Q format to the output Q format
    localparam int SHIFT = F_INV_DET + F_IN - F_OUT;
    
    localparam int I_INV = I_IN + I_INV_DET;
    localparam int F_INV = F_IN + F_INV_DET;
    
    //! register for determinant    
    logic [DW_DET - 1:0] det;
    //! register for inverse of determinant
   logic [DW_INV_DET - 1:0] inv_det;
    //logic [32 - 1:0] inv_det;

 logic signed [DW_OUT - 1:0] m_tdata_1,m_tdata_2 ; 
    //! separate variables for reciprocal IO as the inputs change with the number of layers    
    logic signed [DW_DET - 1:0] reciprocal_s_tdata;
    reg reciprocal_s_tvalid = 0; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [31:0] reciprocal_m_tdata,reciprocal_m_tdata_1,inv_det_1;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic reciprocal_m_tvalid,reciprocal_m_tvalid_1;

    //! register pipe to buffer the data for PIPE_DEPTH cycles i.e., until inv_det is computed
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)    logic [DW_IN - 1:0] data_pipe[PIPE_DEPTH] = '{default:'0};
     logic data_en[PIPE_DEPTH] ; 

    //! internal variables to convert wide input into a matrix 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_IN_REAL - 1:0] in_real[MAX_LAYERS][MAX_LAYERS];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_IN_REAL - 1:0] in_imag[MAX_LAYERS][MAX_LAYERS];    
    //! internal variables for computing inverse 
    //! q format is (I_IN + I_INV_DET).(F_IN + F_INV_DET)
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed  [65:0] inv_real[MAX_LAYERS][MAX_LAYERS] ; //[DW_IN_REAL + DW_INV_DET :0] inv_real[MAX_LAYERS][MAX_LAYERS];
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed  [65:0] inv_imag[MAX_LAYERS][MAX_LAYERS] ; //[DW_IN_REAL + DW_INV_DET :0] inv_imag[MAX_LAYERS][MAX_LAYERS];
    
    // logic signed [DW_IN_REAL + DW_INV_DET - 1:0] inv_real_d[MAX_LAYERS][MAX_LAYERS];
    // logic signed [DW_IN_REAL + DW_INV_DET - 1:0] inv_imag_d[MAX_LAYERS][MAX_LAYERS];
      (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)    logic signed [DW_IN_REAL -1  :0] inv_real_d[MAX_LAYERS][MAX_LAYERS];
      (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic signed [DW_IN_REAL -1  :0] inv_imag_d[MAX_LAYERS][MAX_LAYERS];
    //! internal variables for converting wide data_pipe variable into a matrix
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_IN_REAL - 1:0] pipeout_real[MAX_LAYERS][MAX_LAYERS];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_IN_REAL - 1:0] pipeout_imag[MAX_LAYERS][MAX_LAYERS];
    //! internal variables for computing adj    
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_IN_REAL - 1:0] adj_real[MAX_LAYERS][MAX_LAYERS];
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_IN_REAL - 1:0] adj_imag[MAX_LAYERS][MAX_LAYERS];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN - 1:0] adj_tdata;
    
    //! intermediate outputs for computing det
    //! q format is (2 * I_IN).2.F_IN
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [2*DW_IN_REAL - 1:0] det_temp_0, det_temp_1, det_temp_2,det_temp_2_1 ; 
      (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic signed [2*DW_IN_REAL + 2 - 1:0] det_full_precision,det_full_precision_1,det_full_precision_2; 
    logic tlast_reg[64]; 
    logic [16:0] shift_by_17;
    reg [2:0] num_layers_i = 0;
    reg s_tvalid_i = 0, s_tvalid_i_d = 0, m_tvalid_i = 0, m_tvalid_i_d = 0 ;
    logic signed  [31:0] a[6] ;
    logic signed [31:0] b[6] ; 
    logic signed [65:0] c[6] ; 
    logic signed [31:0] in_1[3] ,in_2[3] ; 
    logic signed [65:0] temp_det[3]  ; 
 
//m_tlast

integer kl ; 
  always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        tlast_reg[0] <= 0 ; 
    end 
    else begin 
        tlast_reg[0] <= s_tlast ; 
    end

    if(!reset_n)begin 
        for(kl= 0 ; kl<64 ;kl++)begin 
            tlast_reg[kl+1] <= 0 ; 
        end 
    end 
    else begin 
        for(kl= 0 ; kl<63 ;kl++)begin 
            tlast_reg[kl+1] <= tlast_reg[kl] ; 
        end 
    end 
end 

assign m_tlast = (num_layers == 2) ? tlast_reg[62]:tlast_reg[38]; 
always_comb begin 
in_1[0] = in_real[0][0] ; 
 in_1[1] = in_real[0][1] ;
in_1[2] = in_imag[0][1] ; 
 in_2[0] = in_real[1][1] ;
 in_2[1] = in_real[0][1] ;
in_2[2] = in_imag[0][1] ;
end 



    initial begin
        if(SHIFT < 0) begin
            $fatal("-ve shift value is not supported");
        end
        
//        if(I_INV_DET != 16 || F_INV_DET != 16) begin
//            $fatal("code is hardcoded for Q16.16 format");
//        end
    end
    
    // NOTE: adj is computed as the data comes and not while computing the final inverse as
    // -1*a*b runs at close 156 MHz. 
logic tvalid_d[11] ; 
integer l ; 
//    always_ff@(posedge clk) begin 

// 	end 
    always_ff@(posedge clk) begin 
        	if(!reset_n) begin 
        tvalid_d[0] <= 0 ; 
    end 
    else begin 
	tvalid_d[0] <= s_tvalid_i_d ;  
    end 
        if(!reset_n)begin 
            for(l = 0 ; l<10 ; l++) begin 
		      tvalid_d[l+1] <= 0 ;  
	        end 
        end 
        else begin 
            for(l = 0 ; l<10 ; l++) begin 
	 	          tvalid_d[l+1] <= tvalid_d[l] ;  
    	    end 
        end 
	end 




logic m_tvalid_d[15] ; 
integer j ; 
//    always_ff@(posedge clk) begin 
   
//     end 
    always_ff@(posedge clk) begin 
         if(!reset_n)begin 
	    m_tvalid_d[0] <= 0 ; 
    end 
    else begin 
        m_tvalid_d[0] <= m_tvalid_i_d; 
    end 
        if(!reset_n)begin 
	        for(j = 0 ; j< 13  ; j++) begin 
		        m_tvalid_d[j+1] <= 0 ;  
            end 
        end 
        else begin 
             for(j = 0 ; j< 13  ; j++) begin 
		        m_tvalid_d[j+1] <= m_tvalid_d[j] ;  
            end 
        end
	end 

    genvar gi, gj;   
    generate
     /*   if (MAX_LAYERS == 1) begin: g_1layer            
            //! when the number of layers is 1, the input is just a 1x1 matrix whose inverse
            //! is 1/input
            fp_reciprocal_fullrange
            #(
              .DW_IN(32 ),
              .I_IN(I_IN),
              .DW_OUT(DW_OUT ),
              .I_OUT(I_OUT),
              .ITERATIONS (2 )
            )
            inst_reciprocal (
              .clk (clk ),
              .reset_n(reset_n),
              .en (en ),
              .s_tdata (s_tdata[31:0] ),
              .s_tvalid (s_tvalid ),
              .m_tdata (m_tdata ),
              .m_tvalid (m_tvalid)
            );            
        end else begin: g_2layers     */   
            //! extracting the matrix from the input
            for (gi = 0; gi < MAX_LAYERS; gi++) begin
                for (gj = 0; gj < MAX_LAYERS; gj++) begin                    
                    assign in_real[gi][gj] = s_tdata[gi*MAX_LAYERS*2*DW_IN_REAL + gj*2*DW_IN_REAL +: DW_IN_REAL];
                    assign in_imag[gi][gj] = s_tdata[gi*MAX_LAYERS*2*DW_IN_REAL + gj*2*DW_IN_REAL + DW_IN_REAL +: DW_IN_REAL];
                end
            end

            //! extracting the matrix from the pipe
            for (gi = 0; gi < MAX_LAYERS; gi++) begin
                for (gj = 0; gj < MAX_LAYERS; gj++) begin                    
                    assign pipeout_real[gi][gj] = data_pipe[PIPE_DEPTH - 1][gi*MAX_LAYERS*2*DW_IN_REAL + gj*2*DW_IN_REAL +: DW_IN_REAL];
                    assign pipeout_imag[gi][gj] = data_pipe[PIPE_DEPTH - 1][gi*MAX_LAYERS*2*DW_IN_REAL + gj*2*DW_IN_REAL + DW_IN_REAL +: DW_IN_REAL];
                end
            end
            
            //! assigning the matrix to output
            for (gi = 0; gi < MAX_LAYERS; gi++) begin
                for (gj = 0; gj < MAX_LAYERS; gj++) begin                    
                    assign m_tdata[gi*MAX_LAYERS*2*DW_OUT_REAL + gj*2*DW_OUT_REAL +: DW_OUT_REAL] =$signed({inv_real_d[gi][gj]});;//inv_real_d[gi][gj] >>>  SHIFT;//>>> SHIFT;
                    assign m_tdata[gi*MAX_LAYERS*2*DW_OUT_REAL + gj*2*DW_OUT_REAL + DW_OUT_REAL +: DW_OUT_REAL] = $signed({inv_imag_d[gi][gj]});//inv_imag_d[gi][gj] >>> SHIFT; ;//>>> SHIFT;
                end
            end
            
            //! assigning the adj matrix to temp variable
            for (gi = 0; gi < MAX_LAYERS; gi++) begin
                for (gj = 0; gj < MAX_LAYERS; gj++) begin                    
                    assign adj_tdata[gi*MAX_LAYERS*2*DW_IN_REAL + gj*2*DW_IN_REAL +: DW_IN_REAL] = adj_real[gi][gj][0 +: DW_IN_REAL];
                    assign adj_tdata[gi*MAX_LAYERS*2*DW_IN_REAL + gj*2*DW_IN_REAL + DW_IN_REAL +: DW_IN_REAL] = adj_imag[gi][gj][0 +: DW_IN_REAL];
                end
            end
                        
            //! register pipe for data
            for(gi = 0; gi < PIPE_DEPTH - 1; gi++) begin
                always_ff @(posedge clk) begin
                    if(en) begin            
                        data_pipe[gi + 1] <= data_pipe[gi];
		            	data_en[gi+1] <= data_en[gi] ; 
                    end
                end
            end
            always_ff @(posedge clk) begin
                if(en) begin
                    data_pipe[0] <= adj_tdata;
		              data_en[0] <= s_tvalid  ; 
                end
            end

            //! computation block
            always_ff @(posedge clk) begin
                if(!reset_n) begin
                    m_tvalid <= 0;
                    m_tvalid_i <= 0;
                    m_tvalid_i_d <= 0;
                end else begin
                    if(en) begin
                        if(num_layers_i == 1) begin
                            // mapping 16.16 to 21.30
                            inv_real_d[0][0] <= inv_det; // {5'd0, inv_det, 14'd0};
                            
    //                        inv_real_d[0][0] <= inv_real[0][0];
                            inv_real_d[1][1] <= 0;
                            inv_real_d[1][0] <= 0;
                            inv_real_d[0][1] <= 0;
                            
                            inv_imag_d[0][1] <= 0;                            
                            inv_imag_d[1][0] <= 0;
                        end else begin
                            inv_real[0][0] <= c[0] ;  //pipeout_real[0][0] * $signed({1'b0,inv_det});
                            inv_real[1][1] <= c[1] ;  //pipeout_real[1][1] * $signed({1'b0,inv_det});
                            inv_real[0][1] <= c[2] ;  //pipeout_real[0][1] * $signed({1'b0,inv_det});
                            inv_real[1][0] <= c[3] ;  //pipeout_real[1][0] * $signed({1'b0,inv_det});            
                            inv_imag[0][1] <= c[4] ;  //pipeout_imag[0][1] * $signed({1'b0,inv_det});                            
                            inv_imag[1][0] <= c[5 ] ;  //pipeout_imag[1][0] * $signed({1'b0,inv_det});     
                            
                            inv_real_d[0][0] <= inv_real[0][0][42:11] ; // [31:21];
                            inv_real_d[0][1] <= inv_real[0][1][42:11] ; // [31:21];
                            inv_real_d[1][1] <= inv_real[1][1][42:11] ; // [31:21];
                            inv_real_d[1][0] <= inv_real[1][0][42:11] ; // [31:21];
                            inv_imag_d[0][1] <= inv_imag[0][1][42:11] ; // [31:21];
                            inv_imag_d[1][0] <= inv_imag[1][0][42:11] ; // [31:21];        
                        end
    
                        inv_imag_d[0][0] <= 0;
                        inv_imag_d[1][1] <= 0;    
                        
                        /* computing the adjoint of the matrix at the beginning of the pipe */
                        adj_real[0][0] <= in_real[1][1];
                        adj_imag[0][0] <= in_imag[1][1];
                        
                        adj_real[1][1] <= in_real[0][0];
                        adj_imag[1][1] <= in_imag[0][0];
        
                        adj_real[0][1] <= -in_real[0][1];
                        adj_imag[0][1] <= -in_imag[0][1];
                        
                        adj_real[1][0] <= -in_real[1][0];
                        adj_imag[1][0] <= -in_imag[1][0];
                                                        
                        det_temp_0 <= temp_det[0] ;//in_real[0][0]* in_real[1][1];
                        det_temp_1<= temp_det[1];//in_real[0][1]* in_real[0][1];
                        det_temp_2 <= temp_det[2] ; //in_imag[0][1]* in_imag[0][1] ;
                        det_temp_2_1 <= det_temp_2 ; 
								
                        num_layers_i <= num_layers;
                      
                        det_full_precision_1 <= det_temp_0 - det_temp_1 ; 
						det_full_precision_2 <= det_full_precision_1- det_temp_2_1;
                            
                        
                        s_tvalid_i <= s_tvalid;
                        s_tvalid_i_d <= s_tvalid_i;
                        
                        m_tvalid_i <= reciprocal_m_tvalid;
                        inv_det <= reciprocal_m_tdata;
                      //  inv_det_1 <= reciprocal_m_tdata; 
                     //   inv_det_1 <=  reci[reciprocal_m_tdata]
                        m_tvalid_i_d <= m_tvalid_i;
                        m_tvalid <= (num_layers_i == 2'd1)?m_tvalid_i:m_tvalid_d[9] ;
                          

                        reciprocal_s_tdata <= (num_layers_i == 2'd1)? {in_real[0][0]}:det;   
                        reciprocal_s_tvalid <= (num_layers_i == 2'd1)? s_tvalid:tvalid_d[10];           
                    end
                    // else begin
                    //     m_tvalid_i <= 'd0;
                    //     m_tvalid_i_d <= m_tvalid_i;
                    //     m_tvalid <= (num_layers_i == 2'd1)?m_tvalid_i:m_tvalid_i_d;
                    // end                
                end

            end

                        
            fp_reciprocal_fullrange
            #(
              .DW_IN(DW_DET ),
              .I_IN(21),
              .DW_OUT(32 ),
              .I_OUT(4), 
              .ITERATIONS (2 )
            )
            inst_reciprocal (
              .clk (clk ),
              .reset_n(reset_n),
              .en (en ),
              .s_tdata (reciprocal_s_tdata ),
              .s_tvalid (reciprocal_s_tvalid ), 
              .m_tdata (reciprocal_m_tdata), 
              .m_tvalid (reciprocal_m_tvalid)
            ); 

            // fp_reciprocal_fullrange
            // #(
            //   .DW_IN(32 ),
            //   .I_IN(21),
            //   .DW_OUT(32 ),
            //   .I_OUT(4), 
            //   .ITERATIONS (2 )
            // )
            // inst_reciprocal_1 (
            //   .clk (clk ),
            //   .reset_n(reset_n),
            //   .en (en ),
            //   .s_tdata (reciprocal_s_tdata ),
            //   .s_tvalid (reciprocal_s_tvalid ), // s_tvalid_i_d
            //   .m_tdata (reciprocal_m_tdata_1), // 
            //   .m_tvalid (reciprocal_m_tvalid_1)
            // );
            assign det = det_full_precision_2[42 :11];        
       // end
    endgenerate

 always_comb begin 
if(m_tvalid_i) begin 
    a[0] = pipeout_real[0][0] ;
    a[1] = pipeout_real[1][1] ;
     a[2] = pipeout_real[0][1] ;
    a[3] = pipeout_real[1][0] ;
    a[4] = -pipeout_imag[0][1] ;
   a[5] =   pipeout_imag[0][1] ;
    //?  b[0] = $signed({1'b0,inv_det}) ; 
   b[0] =  inv_det;
   b[1] =  inv_det; 
   b[2] =  inv_det; 
   b[3] =  inv_det; 
   b[4] =  inv_det; 
   b[5] =  inv_det; 
end 
else begin 
   a[0] = 0 ; 
    a[1] = 0;
     a[2] = 0;
    a[3] = 0 ;
    a[4] = 0 ;
   a[5] =  0  ;
    //?  b[0] = $signed({1'b0,inv_det}) ; 
   b[0] =  0 ; 
   b[1] =  0 ;  
   b[2] =  0 ;  
   b[3] =  0 ;  
   b[4] =  0 ;  
   b[5] =  0 ;  
end 
  end  
                 
                 
                 
                 
    genvar m ; 
    generate 
        for (m=0;m<6;m= m+1) begin 
           mul_2 inst_mul_det_x_adjugate 
           (
            .clk(clk),
            .reset_n(reset_n),
	     
             .a(a[m]),
             .b(b[m]) ,
             .c(c[m])) ; 
          end 
    endgenerate 

   genvar k ; 
    generate 
        for (k=0;k<3;k= k+1) begin 
           mul_2 inst_mul_2 
           (
            .clk(clk),
            .reset_n(reset_n),
	     
             .a(in_1[k]),
             .b(in_2[k]) ,
             .c(temp_det[k])) ; 
          end 
    endgenerate 

endmodule