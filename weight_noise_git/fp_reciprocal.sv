//! @copyright 
//! Copyright (c) 2016-2022, WiSig Networks Pvt Ltd. All rights reserved. www.wisig.com
//! All information contained herein is property of WiSig Networks Pvt Ltd. unless otherwise 
//! explicitly mentioned. 
//! The intellectual and technical concepts in this file are proprietary to WiSig Networks and
//! may be covered by granted or in process national and international patents and are 
//! protect by trade secrets and copyright law. 
//! Redistribution and use in source and binary forms of the content in this file, with or 
//! without modification are not permitted unless permission is explicitly granted by WiSig Networks.

//! @author @nikhil-wisig
//! @version 1.0
//! @date 19-05-2022 
//! @brief pipelined module for finding the reciprocal of a fixed point input
//!
//! <p> 
//! The operations in newton raphson equation <code>x(n + 1) = x(n) * (2 - a.x(n))</code> 
//! are split into 3 stages where <code>a.x(n)</code> is computed in the first stage,
//! <code>2 - a.x(n)</code>  is computed in the 2nd stage and
//! <code>x(n) * (2 - a.x(n))</code>  is computed in the 3rd stage.
//! </p>
//!
//! **Implementation**:
//! <p> 
//! The implementation assumes that the data's range is between [0.5,1) and that it uses
//! Q0.DW_IN fixed point format which means that the MSB is always 1. It computes the 
//! initial estimate required by newton raphson method by splitting the input range ([0.5,1))
//! into 256 equal length bins and a reciprocal of the midpoint of each bin is stored in an
//! LUT. This LUT brings the error b/w initial value and the actual result down to 2^-9. 
//! With 8 of the MSB bits coming from the LUT, the newton raphson method would only need
//! 1 iteration to get 16 bits of the actual result
//! 2 iterations to get 32 bits of the actual result and
//! 3 iterations to get 64 bits of the actual result.
//! </p>
//! 
//! Change Log:
//! | Data       | Author |                 Description                |
//! |------------|--------|--------------------------------------------|
//! | 19-05-2022 | Nikhil |                Initial Version             |
//! | 25-05-2022 | Nikhil | added more pipelining for higher bitwidths |
//!
//! Resource Utilisation: The resource utlisation is low even though there are plenty of 
//! pipelining registers as all of them are absorbed by the DSPs involved in the pipeline 
//! 
//! | LUT  | FF | BRAM 18k | DSPs | FMAX |
//! |:----:|:--:|:--------:|:----:|:----:|
//! |  72  | 41 |    0     |   6  |  443 |
//! 
//! Latency:
//! -------
//! Depth of the pipeline is 4NUM_ITERATIONS + 1 which means the latency is 4NUM_ITERATIONS + 2
//! 

`timescale 1ns/1ps

module fp_reciprocal # (
    //! input data width, q format is assumed to be Q0.DW_IN
    parameter int DW_IN = 16,
    //! output data width, q format is assumed to be Q1.(DW_OUT - 1)
    parameter int DW_OUT = 24,
    //! Number of iterations for newton raphson method
    parameter int ITERATIONS = 2
    )
    (
        //! clock input
        input clk,
        //! reset input
        input en,
        //! @virtualbus data_in @dir in AXIS bus for input data
        //! input data - axis port
        input [DW_IN - 1:0] s_tdata,
        //! optional tvalid signal - signal is passed as output when the output
        //! for the current s_tdata is valid
        input s_tvalid,
        //! @virtualbus data_out @dir out AXIS bus for output data
        output logic [DW_OUT - 1:0] m_tdata,
        //! optional tvalid signal
        output logic m_tvalid
    );
    
    //! 2 in output's q format. 2 - ulp stored instead of 2 to avoid one additional bit
    localparam [DW_OUT - 1:0] TWO_IN_FXP = 2**(DW_OUT) - 1;
    //! Depth of the pipeline - there are 3 stages per iteration and 1 additional input
    //! register
    localparam int PIPE_DEPTH =  ITERATIONS * 4 +1 +2 +2+ 2 + 16;  //+24;
    //! register to store the input data
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_IN - 1:0] rd_data[PIPE_DEPTH];
       (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_IN - 1:0] rd_data_d[PIPE_DEPTH];
         (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_IN - 1:0] rd_data_d_1[PIPE_DEPTH];
          (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_IN - 1:0] rd_data_d_2[PIPE_DEPTH];
    //! iterative variable
       (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_OUT - 1:0] x_n[PIPE_DEPTH];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_OUT - 1:0] in_1[PIPE_DEPTH];

               (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_OUT - 1:0] x_n_d[PIPE_DEPTH];
              (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_OUT - 1:0] x_n_d_1[PIPE_DEPTH];
      (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [DW_OUT - 1:0] x_n_d_2[PIPE_DEPTH];    
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [(DW_OUT + 16 -8)-1:0] x_n_temp;
    //! read address for LUT
    logic [7:0] rd_addr;
    //! shift register for valid signal
    reg [PIPE_DEPTH:0] valid_shr = 0;
    
    //! ROM to store the initial approximation values
    (* ramstyle = "MLAB" *) reg [15:0] init_approx [255:0];
	 
	 reg [15:0] read_init_val;

    initial begin
        // note that this table will remain same independent of the input and output
        // bitwidths or q formats
        `ifdef UVM_ENV  
            $readmemh(`RECIPROCAL_MEM, init_approx);
        `else
            $readmemh("/home/vijaya/Pictures/Vijaya_backup/chan_est_stage_2/reciprocal_table.mem", init_approx);
        `endif
        if($isunknown(init_approx)) begin
            $fatal("could not find the file");
        end        
    end

    // fixed point formats are described assuming DW_IN = 16, DW_OUT = 24
    // a aka rd_data is in Q0.16 format
    // x_n is in Q1.23 format
    // a.x_n = Q0.16 * Q1.23 = Q1.39
    // 1.39 is truncated to Q1.23 before being used in the addition
    // if a.x_n is in Q1.23, 2 - a.x_n would still fit into Q1.23
    // x_n. (2 - a.x_n) = Q1.23 x Q1.23 = Q2.46 is truncated to Q1.23
    //! registers for a.x(n)
	(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN + DW_OUT - 1:0] c[PIPE_DEPTH - 1];
     (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN + DW_OUT - 1:0] ax_n[PIPE_DEPTH - 1];
           (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN + DW_OUT - 1:0] ax_n_reg[PIPE_DEPTH - 1];
           (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN + DW_OUT - 1:0] ax_n_reg_1[PIPE_DEPTH - 1];
           (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN + DW_OUT - 1:0] ax_n_reg_2[PIPE_DEPTH - 1];
           (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_IN + DW_OUT - 1:0] ax_n_reg_3[PIPE_DEPTH - 1];

    //! registers for 2 - a.x(n)
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_OUT - 1:0] two_minus_axn[PIPE_DEPTH - 1],in_2[PIPE_DEPTH -1]; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_OUT - 1:0] two_minus_axn_1[PIPE_DEPTH - 1];
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_OUT - 1:0] two_minus_axn_2[PIPE_DEPTH - 1]; 
 

    //! registers for x(n)(2 - a.x(n))
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [2*DW_OUT - 1:0] x_full_precision[PIPE_DEPTH - 3];
	(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [2*DW_OUT - 1:0] x_full_precision_1[PIPE_DEPTH - 3];
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [2*DW_OUT - 1:0] x_full_precision_2[PIPE_DEPTH - 3];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)   logic [2*DW_OUT - 1:0] temp[PIPE_DEPTH ];

    //! shift register for input data
    genvar gen_i;
    generate
    for (gen_i = 0;gen_i < PIPE_DEPTH - 1; gen_i ++) begin: g_datapipe
        always_ff @(posedge clk) begin
            if(en) begin
                rd_data[gen_i + 1] <= rd_data[gen_i];
		 rd_data_d[gen_i+1] <= rd_data[gen_i+1] ; 
                    rd_data_d_1[gen_i+1] <= rd_data_d[gen_i+1] ; 
                    rd_data_d_2[gen_i+1] <= rd_data_d_1[gen_i+1] ; 
                   
            end
        end
    end
    endgenerate

    //! shift register for input tvalid
    generate
    for (gen_i = 0;gen_i < PIPE_DEPTH; gen_i ++) begin: g_validpipe
        always_ff @(posedge clk) begin
            if(en) begin
                valid_shr[gen_i + 1] <= valid_shr[gen_i];
            end
        end
    end
    endgenerate
    
    //! initial value of shift register
    always_ff @(posedge clk) begin
        if(en) begin
            rd_data[0] <= s_tdata;
	    rd_data_d[0] <= rd_data[0] ; 
            rd_data_d_1[0] <= rd_data_d[0] ; 
	    rd_data_d_2[0] <= rd_data_d_1[0] ; 
            valid_shr[0] <= s_tvalid;
        end
    end

    localparam X = 14; 
  logic reset =1 ; 
    genvar k ; 
    generate 
        for (k=5;k<PIPE_DEPTH -1 ;k= k+1) begin : MUL_CHECK_1
           mul_4 inst_mul_4 
           (
            .clk(clk),
            .reset_n(reset ),     
             .a(x_n[k]),
             .b(two_minus_axn[k - 5]) ,
             .c(temp[k])) ; 
          end 
    endgenerate 


 
    //! computing x_n with full precision. MSB DW_OUT bits are assigned to x_n
    generate
    for (gen_i = X;gen_i < PIPE_DEPTH - 1; gen_i ++) begin: g_xfull
        always_ff @(posedge clk) begin
            if(en) begin
                x_full_precision[gen_i -  X] <=  temp[gen_i+1 - 9] ; //x_n[gen_i] * two_minus_axn[gen_i - X];/
                // x_n_msb <= x_n[31:16]; 
                // b_n_msb <= two_minus_axn[]
         // x_full_precision_1[gen_i - 5] <= x_full_precision[gen_i -  5];
		 //x_full_precision_2[gen_i -  5] <=  x_full_precision_1[gen_i - 5] ; 
            end
       end
    end
    endgenerate
    
    //! always block for x_n
    generate
    for (gen_i = 0;gen_i < PIPE_DEPTH - 1; gen_i ++) begin: g_xn
        always_ff @(posedge clk) begin
            if(en) begin
                if(gen_i % (X+2) != (X+1)) begin
                    // elements 0, 4, 8 and so on are updated with a new value whereas all other elements
                    // are shifted from the previous value
                    x_n[gen_i + 1] <= x_n[gen_i];
		             x_n_d[gen_i + 1]   <= x_n[gen_i + 1] ; 
                   x_n_d_1[gen_i + 1] <= x_n_d[gen_i + 1] ; 
                  x_n_d_2[gen_i + 1] <= x_n_d_1[gen_i + 1] ;
		    
                 end
                 else begin
                    x_n[gen_i + 1] <= x_full_precision[gen_i - (X+1)][2*DW_OUT - 2 -: DW_OUT];
			
		        	x_n_d[gen_i + 1]   <= x_n[gen_i + 1] ; 
                     x_n_d_1[gen_i + 1] <= x_n_d[gen_i + 1] ; 
                     x_n_d_2[gen_i + 1] <= x_n_d_1[gen_i + 1] ;
                 end
            end
        end
    end
    endgenerate

    //! always block for getting the initial value for x_n shift register    
    always_ff @(posedge clk) begin
        //! read init value
        if(en) begin
            x_n[0] <= x_n_temp[DW_OUT-1:0];
	    x_n_d[0] <= x_n[0] ; 
	    x_n_d_1[0] <= x_n_d[0] ; 
	    x_n_d_2[0] <= x_n_d_1[0] ; 
        end
    end
 
    //! always block for a.x(n) and (2 - a.x_n)
    always_ff @(posedge clk) begin                 
        //! compute a.x[0]
        for (int i = 0; i < PIPE_DEPTH - 1; i++) begin
            if(en) begin
               
                     ax_n[i] <= rd_data_d_2[i + 1] * x_n_d_2[i];    
                     ax_n_reg[i] <= ax_n[i] ; 
                    // ax_n_reg_1[i] <= ax_n_reg[i] ; 
                    // ax_n_reg_2[i] <= ax_n_reg_1[i] ; 
                    // ax_n_reg_3[i] <= ax_n_reg_2[i] ; 
                  two_minus_axn[i] <= TWO_IN_FXP - ax_n[i][DW_OUT + DW_IN - 1 -: DW_OUT];
		//two_minus_axn_1[i] <= two_minus_axn[i] ; 
		//two_minus_axn_2[i] <= two_minus_axn_1[i]  ; 
            end
        end                                                              
    end


    //! assigning output tdata and tvalid
    assign m_tdata = x_n[PIPE_DEPTH - 1];
    assign m_tvalid = valid_shr[PIPE_DEPTH];
    
    //! getting the input address for initial approx. LUT
    assign rd_addr = rd_data[0][DW_IN -2 -: 8];
	 
	 always@(posedge clk)
	 begin
		read_init_val <= init_approx[rd_addr];
	 end
	 
    //assign x_n_temp = {init_approx[rd_addr], {(DW_OUT - 8){1'b0}}}; //for fixing syn warnings.,
	 assign x_n_temp = {init_approx[rd_addr], {(DW_OUT - 8){1'b0}}}; //for fixing syn warnings.,

endmodule