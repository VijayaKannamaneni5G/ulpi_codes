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
* ---------------------- 
* This module performs MMSE (Minimum Mean Square Error) weight computation using the following formula:
* Weights  = (Hh*H + N_0)^-1 * Hh
* H is the channel estimate represented as a 512-bit (8×2) matrix, corresponding to 16 streams of 32 bits across 2 layers,* 
* with Hʰ as its Hermitian and N₀ as the noise variance.
* Change List
* --------------
* Date (dd/mm/yy)         Author              Description of Change
* ------------------------------------------------------------------
*                         Vijaya K            Initial Version
*/ 
//************************************************************************************************//


module weight_compute #(
    parameter int NRX = 8,
    parameter int MAX_LAYERS = 2,
    parameter int DW_H_REAL = 16,
    parameter int DW_H = DW_H_REAL * 2 * NRX * MAX_LAYERS,
    parameter int DW_W_REAL = 32,
    parameter int I_W = 16,
    parameter int DW_W = DW_W_REAL * 2 * NRX * MAX_LAYERS,
    parameter int DW_NV = 24,
    parameter int I_NV = 8,
    parameter int DW_INV_REAL = 32 ,
    parameter int DW_INV = DW_INV_REAL * 2 *2* MAX_LAYERS

) (
    input logic clk,
    input logic reset_n,
    input logic [2:0] num_layers ,

    input  logic [DW_H - 1:0] s_tdata,
    input  logic s_tvalid,
    input  logic s_tlast,
    output logic s_tready, 
  
    input  logic [DW_NV - 1:0] noise_tdata,
    input  logic noise_tvalid,
    output logic noise_tready, 
    input  logic noise_tlast,

    output logic [DW_W_REAL*2- 1:0] m_tdata[16],
    output logic [15:0]m_tvalid,
    input  logic  [15:0]m_tready,
    output logic [15:0] m_tlast
   
);
    localparam int I_H = 4;    
    localparam int DW_HH_REAL = 32;
    localparam int I_HH = 11;
    localparam int DW_HH = DW_HH_REAL * MAX_LAYERS * MAX_LAYERS* MAX_LAYERS;
    localparam int DW_DET = 32;
    localparam int DEPTH_OF_PIPELINE = 12 + 64 ; 
    localparam int DEPTH_OF_PIPELINE_HH_INV = 28+25+2+22+1+5;
    localparam int DW_MMSE  = DW_W_REAL * 2 ; 
    logic hh_last,inv_tlast_i ; 
    logic m_last_reg[13] ; 
    logic noise_tready_i,noise_tlast_i;
    logic mm_en ; 

    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0][DW_W_REAL - 1:0] m_tdata_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]m_tvalid_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic[31:0] m_tready_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [DW_H - 1:0] s_tdata_i ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic s_tvalid_i ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic s_tlast_i ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic s_tready_i ; 
    
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  reg [DEPTH_OF_PIPELINE - 1:0] s_tvalid_i_d = 0;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_H - 1:0] s_tdata_i_d[DEPTH_OF_PIPELINE];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_H - 1:0] mm_2x2_in;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_NV - 1:0] noise_tdata_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic noise_tvalid_i;

    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_HH - 1:0] hh_tdata_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_INV - 1:0] inv_tdata_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic  inv_tvalid_i;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [DW_W -1 :0]temp_w;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [6:0] depth_of_pipe ;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic out_en_2x2;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic out_en_2x8;

  //  assign rd_param_wire = param_tdata_i ; 
    enum reg [1:0] {
        RD_PARAM ,
        RD_DATA,
        UNLOAD_PIPE
    } state, next;
    
    //! half buffer for noise
    skidbuffer #(
        .DW(DW_NV +1 )
    ) inst_noise (
        .clock(clk),
        .reset(~reset_n),
        .input_tvalid(noise_tvalid),
        .input_tready(noise_tready),
        .input_tdata({noise_tdata,noise_tlast}),
        .output_tvalid(noise_tvalid_i),
        .output_tready(noise_tready_i),
        .output_tdata({noise_tdata_i,noise_tlast_i})
    );

 assign s_tready_i = &m_tready ; 
 assign noise_tready_i = &m_tready ; 
    //! skid buffer for input data
    skidbuffer #(
        .DW(DW_H + 1)
    ) inst_H (
        .clock(clk),
        .reset(~reset_n),
        .input_tvalid(s_tvalid),
        .input_tready(s_tready),
        .input_tdata({s_tdata,s_tlast}),
        .output_tvalid(s_tvalid_i),
        .output_tready(s_tready_i),
        .output_tdata({s_tdata_i,s_tlast_i})
    );

    mse_4_layers  #(
        .NRX(NRX),
        .MAX_LAYERS(MAX_LAYERS),
        .DW_H_REAL(DW_H_REAL),
        .DW_H(DW_H_REAL * 2),
        .DW_IN_WIDTH(DW_H),
        .DW_NOISE(DW_NV),
        .DW_OUT_WIDTH(DW_HH)
    ) inst_hxh (
        .clk(clk),
        .reset_n(reset_n),
        .num_layers(num_layers),
        .s_valid(s_tvalid_i),
        .s_data(s_tdata_i),
        .s_last(s_tlast_i),
        .noise_data(noise_tdata_i),
        .noise_valid(noise_tvalid_i),
        .noise_last(noise_tlast_i),
        .hh_data(hh_tdata_i),
        .hh_valid(out_en_2x2),
        .hh_last(hh_last)
    );


    wn_pdschrx_matrixinv #(
        .NRX(MAX_LAYERS),
        .MAX_LAYERS(MAX_LAYERS),
        .DW_IN_REAL(DW_HH_REAL),
        .I_IN(8),
        .DW_IN(DW_HH),
        .DW_OUT_REAL(DW_HH_REAL),
        .I_OUT(14),
        .DW_OUT(DW_HH),
        .DW_DET(DW_HH_REAL)
    ) inst_matrixinv (
        .clk(clk),
        .en(1'b1),
        .reset_n(reset_n),
        .num_layers(num_layers),
        .s_tdata(hh_tdata_i),
        .s_tvalid(out_en_2x2),
        .s_tlast(hh_last),
        .m_tdata(inv_tdata_i),
        .m_tvalid(inv_tvalid_i),
        .m_tlast(inv_tlast_i)
    );
    // always_ff@(posedge clk)begin 
     
    // end 

    always_ff@(posedge clk)begin 
        if(num_layers == 1)begin 
            depth_of_pipe <= DEPTH_OF_PIPELINE - 24 ; 
        end 
        else begin 
            depth_of_pipe <= DEPTH_OF_PIPELINE ; 
        end 
    end 

    integer i ; 
    always_ff@(posedge clk)begin 
           if(!reset_n)begin 
            s_tvalid_i_d[0] <= 0 ; 
            s_tdata_i_d[0]  <= 0 ; 
        end 
        else begin 
             s_tvalid_i_d[0] <= s_tvalid_i ; 
             s_tdata_i_d[0]  <= s_tdata_i  ; 
        end 
        if(!reset_n) begin 
            for(i= 0 ; i< DEPTH_OF_PIPELINE -1 ; i++) begin 
                s_tvalid_i_d[i+1] <=  0 ; 
                s_tdata_i_d[i+1] <= 0 ; 
            end 
        end 
        else begin 
              for(i= 0 ; i< DEPTH_OF_PIPELINE -1 ; i++) begin 
                s_tvalid_i_d[i+1] <= s_tvalid_i_d[i] ;
                s_tdata_i_d[i+1] <= s_tdata_i_d[i];
            end 
        end 
    end    
     
     assign mm_2x2_in = s_tdata_i_d[depth_of_pipe -2 ]  ;//changed to -2 earlier is -1 because of imc; 
     assign mm_en = s_tvalid_i_d[depth_of_pipe - 2] ; 
    mm_2x8 # (
        .NRX(NRX),
        .MAX_LAYERS(MAX_LAYERS),
        .DW_H_REAL(16),
		.DW_INV_REAL(32),
        .DW_H(512),
        .DW_W_REAL(30),
		.DW_INV(DW_INV),
        .DW_W(DW_W)
      )
      inst_mm_2x8 (
        .clk(clk),
        .reset_n(reset_n),
        .inv_tdata(inv_tdata_i),
        .inv_tvalid(inv_tvalid_i),
        .h_tdata(mm_2x2_in),
        .h_tvalid(mm_en),
        .m_tdata(temp_w),
        .num_layers(num_layers ),
        .m_tvalid(out_en_2x8)  
    ); 
 integer gl ; 

    // always_ff@(posedge clk)begin 
    
    // end 
    always_ff@(posedge clk)begin 
            if(!reset_n) begin 
            m_last_reg[0] <= 0 ; 
        end 
        else begin 
            m_last_reg[0] <= inv_tlast_i ; 
        end 
        if(!reset_n) begin 
            for(gl = 0 ; gl<12 ; gl++) begin 
                 m_last_reg[gl+1] <= 0 ;  
            end 
        end 
        else begin 
            for(gl = 0 ; gl<12 ; gl++) begin 
                 m_last_reg[gl+1] <= m_last_reg[gl] ; 
            end  
        end 
    end 
    always_comb begin 
        for(int gj = 0; gj < 16 ; gj++)
        begin
            m_tdata[gj] = temp_w[(64*(gj+1)-1) -: 64] ;
        end 
    end 
    assign m_tlast = {16{m_last_reg[11]}}; 

// assign m_tdata[31] = temp_w[(32*31 + 31) : 0 ]temp_w[(32*30 + 31) : 0 ],temp_w[(32*29 + 31) : 0 ],temp_w[(32*28 + 31) : 0 ],
//                      temp_w[(32*27 + 31) : 0 ] ,temp_w[(32*26 + 31) : 0 ],temp_w[(32*25 + 31) : 0 ],temp_w[(32*24 + 31) : 0 ], 
//                      temp_w[(32*23 + 31) : 0 ] ,temp_w[(32*22 + 31) : 0 ],temp_w[(32*21 + 31) : 0 ],temp_w[(32*20 + 31) : 0 ],
//                      temp_w[(32*19 + 31) : 0 ] ,temp_w[(32*18 + 31) : 0 ],temp_w[(32*17 + 31) : 0 ],temp_w[(32*16 + 31) : 0 ],
//                      temp_w[(32*15 + 31) : 0 ] ,temp_w[(32*14 + 31) : 0 ],temp_w[(32*13 + 31) : 0 ],temp_w[(32*12 + 31) : 0 ], 
//                      temp_w[(32*11 + 31) : 0 ] ,temp_w[(32*10 + 31) : 0 ],temp_w[(32*9 + 31) : 0  ],temp_w[(32*8 + 31)  : 0 ], 
//                      temp_w[(32*7 + 31)  : 0 ] ,temp_w[(32*6 + 31) : 0  ],temp_w[(32*5 + 31) : 0  ],temp_w[(32*4 + 31)  : 0 ],
//                      temp_w[(32*3 + 31)  : 0 ] ,temp_w[(32*2 + 31) : 0  ],temp_w[(32*1 + 31) : 0  ],temp_w[(32*0 + 31)  : 0 ]
//                    } ; 
assign m_tvalid = {16{out_en_2x8}} ; 

// genvar gm ; 
// generate 
//     for(gm = 0 ; gm < 32 ; gm++)begin 
//         mmse_fifo #(
//             .DATA_WIDTH(32),
//             .FIFO_DEPTH(10)
//         )fifo_inst 
//         (
//             .clock(clk),
//             .reset_n(reset_n),
//             .s_axis_tdata(m_tdata_i[gm]),
//             .s_axis_tvalid(m_tvalid_i[gm]),
//             .s_axis_tready(m_tready_i[gm]),
//             .m_axis_tdata(m_tdata[gm]),
//             .m_axis_tvalid(m_tvalid[gm]),
//             .m_axis_tready(m_tready[gm])
//         ) ; 
//         end 
// endgenerate


endmodule
 