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
//! @date 24-05-2022 
//! @brief module to compute inverse of a fixed point number
//! 
//! Change Log:
//! | Data       | Author | Description     |
//! |------------|--------|-----------------|
//! | 24-05-2022 | Nikhil | Initial Version |
//!
//! Resource Utilisation: 
//! 
//! | LUT  | FF  | BRAM 18k | DSPs | FMAX  |
//! |:----:|:---:|:--------:|:----:|:-----:|
//! | 159  | 119 |    0     |   6  | 445.6 | for Q2.14 to Q14.14 inversion
//! 
//! Range Reduction
//! ---------------
//! Assume that the input uses QI1.F1 format and output uses QI2.F2 format. 
//! The real world value for input will be dec(in)/pow2(F1) but the NR method will interpret it as
//! dec(in)/pow2(16) as it always assumes the input is in Q0.16 format. This means that a scaling 
//! of pow2(F1 - 16) is done on the input which needs to be compensated on the output by 
//! multiplying pow2(16 - F1) = pow2(I1). The output from newton raphson method using Q1.23 format
//! whose real world value is dec(out)/pow2(23), has to be converted to dec(out)/pow2(F2). This
//! means a scaling of pow2(23 - F2) = pow2(I2 - 1). The total scaling required on the output would
//! be pow2(I1 + I2 - 1). Additionally if the input is shifted by LZC bits to the left, it is 
//! compensated by dividing/shifting to the right by LZC bits. This would bring the total compensation
//! to pow2(I1 + I2 - 1 - LZC)

`timescale 1ns / 1ps

module fp_reciprocal_fullrange #(
    //! input data width, q format is assumed to be Q0.DW_IN
    parameter int DW_IN = 24,
    //! input integer width. Q format is unsigned I_IN.(DW_IN - I_IN)
    parameter int I_IN = 8,
    //! output data width, q format is assumed to be Q1.(DW_OUT - 1)
    parameter int DW_OUT = 32,
    //! output integer width. Q format is unsigned I_OUT.(DW_OUT - I_OUT)
    parameter int I_OUT = 16,
    //! Number of iterations for newton raphson method. Set this based on the output width
    //! 1 iteration gives 16, 2 gives 32, 3 gives 64 accurate bits
    parameter int ITERATIONS = 2
) (
    //! clock input
    input clk,
    input reset_n,
    //! enable signal. Can be used to control the flow of data
    input en,
    //! @virtualbus data_in @dir in AXIS bus for input data
    //! input data - axis port
    input [DW_IN - 1:0] s_tdata,
    //! optional tvalid signal - signal is passed as output when the output
    //! for the current s_tdata is valid
    input s_tvalid, //! @end
    //! @virtualbus data_out @dir out AXIS bus for output data
    output logic [DW_OUT - 1:0] m_tdata,
    //! optional tvalid signal
    output logic m_tvalid //! @end
);

    //! 2 in output's q format. 2 - ulp stored instead of 2 to avoid one additional bit
    localparam [DW_OUT - 1:0] TWO_IN_FXP = 2 ** (DW_OUT) - 1;
    //! Depth of the pipeline - there are 3 stages per iteration and 1 additional input
    //! register. ITERATIONS * 4 + 1 newton raphson. +1 for shiftr, +1 shiftl
    localparam int PIPE_DEPTH = ITERATIONS * 4 + 3+2 + 2 +2 + 16 ;
    //! number of bits to represent LZC
    localparam int DW_LZC = $clog2(DW_IN);

    //! registers to buffer the data while LZC is being processed
    logic [DW_IN - 1:0] rd_data_d, rd_data_dd;
    //! register for scaled/shifted data - is the input to NR method. 
    //! Can be assumed to be Q0.16 format
    logic [(DW_IN + 3) - 1:0] scaled_indata;
    //! registers to say when the data is valid. valid_d is related to data_d
    reg rd_valid_d = 0, rd_valid_dd = 0, rd_valid_ddd = 0, m_tvalid_i_d = 0;
    //! computed LZC count
    logic [DW_LZC - 1:0] lzc;
	 logic [31:0] lzc_temp;
    //! internal output data    
    logic [DW_OUT - 1:0] m_tdata_i, m_tdata_i_reg ; 
    //! internal output valid
    reg m_tvalid_i;
   
    //! LZC pipe. LZC value is saved until NR method computes its division    
    logic [DW_LZC - 1:0] lzc_pipe[PIPE_DEPTH];

    genvar gi;
    generate
        for(gi = 0; gi < PIPE_DEPTH - 1; gi++) begin: gen_lzcpipe
            always_ff @(posedge clk) begin
                if(en) begin            
                    lzc_pipe[gi + 1] <= lzc_pipe[gi];
                end
            end
        end
    endgenerate
    
    //! instance for computing LZC. This is a 16 bit LZC and has to be replaced with a 32 bit
    //! LZC if higher bitwidth is required. LZC modules come in multiples of 32 bit versions so
    //! additional 0s need to be padded at the LSB to get correct LZC value. The tool will optimise
    //! away the logic for those additional 0s    
    generate
    if(DW_IN == 16) begin: gen_lzc16 
        lzc16 inst_lzc (
            .clk(clk),
            .en(en),
            .in_data(s_tdata),
            .lzc(lzc),
            .valid(valid)
        );
    end else begin: gen_lzc32
        lzc32_HF #(
            .DW(32)
        ) lzc32_dut (
            .clk(clk),
            .en(en),
            .in_data ({s_tdata, {(32 - DW_IN) {1'b0}}}),
            .lzc (lzc ),
            .valid ( valid)
        );        
    end         
    endgenerate


    //! module for variable shift left
    variable_shiftl #(
        .DW(DW_IN),
        .DW_SHIFT(DW_LZC)
    ) variable_shiftl_dut (
        .clk(clk),
        .en(en),
        .in_data(rd_data_dd),
        .shift(lzc),
        .out_data(scaled_indata)
    );

    //! module for computing inverse using newton raphson method. Accepts inputs in the range of 
    //! [0.5,1). 
    fp_reciprocal #(
        .DW_IN(DW_IN),
        .DW_OUT(DW_OUT),
        .ITERATIONS(ITERATIONS)
    ) fp_reciprocal_dut (
        .clk(clk),
        .en(en),
        .s_tdata(scaled_indata[DW_IN-1:0]),
        .s_tvalid(rd_valid_ddd),
        .m_tdata(m_tdata_i),
        .m_tvalid(m_tvalid_i)
    );

    //! module for variable shift right
    variable_shiftr #(
        .DW(DW_OUT),
        .DW_SHIFT(DW_LZC)
    ) variable_shiftr_dut (
        .clk(clk),
        .en(en),
        .in_data(m_tdata_i),
        .shift(lzc_pipe[PIPE_DEPTH - 1]),
        .out_data(m_tdata)
    );
    
     //! register chain
    always_ff @(posedge clk) begin
        if(!reset_n) begin
            m_tvalid_i_d <= 0;
            
            rd_valid_d <= 0;
            rd_valid_dd <= 0;
            rd_valid_ddd <= 0;            
        end else begin
            if(en) begin
                rd_data_d <= s_tdata;
                rd_data_dd <= rd_data_d;  
                
                rd_valid_d <= s_tvalid;
                rd_valid_dd <= rd_valid_d;
                rd_valid_ddd <= rd_valid_dd;   
                //! post scaling. explaination is given in the description at the top of the file
                lzc_pipe[0] <= lzc_temp[DW_LZC - 1:0];
 		m_tdata_i_reg <= m_tdata_i ; 
                m_tvalid_i_d <= m_tvalid_i; 
            end
            else begin
                m_tvalid_i_d <= 'b0;
            end        
        end
    end

    assign m_tvalid = m_tvalid_i_d;
	assign lzc_temp = (I_IN + I_OUT - 1'b1 - lzc); //for fixing syn warnings.,
endmodule