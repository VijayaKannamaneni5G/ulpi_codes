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
*
* Matrix multiplication 2x2 * 2x8 
* 
*
* Change List
* --------------
* Date (dd/mm/yy)         Author              Description of Change
* ------------------------------------------------------------------
*                         Vijaya K
*/
//************************************************************************************************//
`timescale 1ns/1ps
module mm_2x8 #(
    parameter int NRX = 8,
    parameter int MAX_LAYERS = 2,
    parameter int MAX_INVFORMAT = 2,
    parameter int DW_H_REAL = 16,
	parameter int DW_INV_REAL= 32,
    parameter int I_H = 4,
    parameter int DW_INV = DW_INV_REAL * MAX_LAYERS * MAX_LAYERS * MAX_LAYERS,
    parameter int DW_H = DW_H_REAL * 2 * NRX * MAX_LAYERS,
    parameter int DW_W_REAL = 29,
    parameter int DW_W = DW_W_REAL+3 * NRX * 2 * MAX_LAYERS

)(
    input  logic clk,
    input  logic reset_n,
    input  logic [DW_INV - 1:0] inv_tdata,
    input  logic                inv_tvalid,
    input  logic [DW_H - 1:0]   h_tdata,
    input  logic                h_tvalid,
    output logic [DW_W -1 :0 ]  m_tdata,
    output logic                m_tvalid,
    input  logic [2:0]          num_layers 
);

    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_H_REAL-1:0]   H_REAL [0:MAX_LAYERS-1][0:NRX-1];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_H_REAL-1:0]   H_IMAG [0:MAX_LAYERS-1][0:NRX-1];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_INV_REAL-1:0] INV_REAL [0:MAX_LAYERS-1][0:MAX_LAYERS-1];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_INV_REAL-1:0] INV_IMAG [0:MAX_LAYERS-1][0:MAX_LAYERS-1];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] out_real_1[NRX],out_imag_1[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] out_real_2[NRX],out_imag_2[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] out_real_3[NRX],out_imag_3[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] out_real_4[NRX],out_imag_4[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_00_real[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_00_imag[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_01_real[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_01_imag[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_10_real[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_10_imag[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_11_real[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] Row_11_imag[NRX] ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] row_0_real[NRX]  ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] row_0_imag[NRX]  ;
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] row_1_real[NRX]  ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [48:0] row_1_imag[NRX]  ; 


    logic [11:0] valid_pipe;

    genvar gi,gj,gk;
    generate 
         if(MAX_LAYERS == 1) begin          
              for (gk = 0; gk < NRX; gk++) begin : RX_GEN
                always_ff @(posedge clk) begin
                H_REAL[gk][0] <=   h_tdata[DW_H_REAL * 2 * gk +: DW_H_REAL] ;	       
                H_IMAG[gk][0] <=   h_tdata[DW_H_REAL * gk *2 + DW_H_REAL+: DW_H_REAL] ;                      

                end 
        end 
        end
       else begin 
        for (gj = 0; gj < MAX_LAYERS; gj++) begin : LAYER_GEN
            for (gi = 0; gi < NRX; gi++) begin : RX_GEN
                always_ff @(posedge clk) begin
                    if (!reset_n) begin
                        H_REAL[gj][gi] <= 0;
                        H_IMAG[gj][gi] <= 0;
                    end else if  (h_tvalid) begin
                        H_REAL[gj][gi] <= h_tdata[DW_H_REAL * (2*(NRX*gj + gi)) +: DW_H_REAL];
                        H_IMAG[gj][gi] <= h_tdata[DW_H_REAL * (2*(NRX*gj + gi) + 1) +: DW_H_REAL];
                    end else begin
                        H_REAL[gj][gi] <= 0;
                        H_IMAG[gj][gi] <= 0;
                    end
                end
            end
        end
       end
    endgenerate

   genvar gp, gq;
    generate 
        if(MAX_LAYERS == 1) begin  
            always_ff@(posedge clk)begin 
                INV_REAL[0][0] <=   inv_tdata ;        
                INV_IMAG[0][0] <=   0 ;        
            end      
        end 
       else begin
        for (gq = 0; gq < MAX_LAYERS; gq++) begin : INV_GEN
            for (gp = 0; gp < MAX_INVFORMAT; gp++) begin : RX_GEN
                always_ff @(posedge clk) begin
                    if (!reset_n) begin
                        INV_REAL[gp][gq] <= 0;
                        INV_IMAG[gp][gq] <= 0;
                    end else if ( inv_tvalid) begin
                        INV_REAL[gp][gq] <= inv_tdata[gq*MAX_LAYERS*2*DW_INV_REAL + gp*2*DW_INV_REAL +: DW_INV_REAL];
                        INV_IMAG[gp][gq] <= (inv_tdata[gq*MAX_LAYERS*2*DW_INV_REAL + gp*2*DW_INV_REAL + DW_INV_REAL +: DW_INV_REAL]);
                    end else begin
                        INV_REAL[gp][gq] <= 0;
                        INV_IMAG[gp][gq] <= 0;
                    end
                end
            end
        end
       end
    endgenerate

genvar gh ; 
 generate 
 for(gh = 0 ; gh< 8 ; gh++) begin : mul_3_top_inst 
    mul_32x_16_top mul_32x16_inst 
   ( 
    .clk(clk),
    .reset_n(reset_n),
    .b_real(H_REAL[0][gh]),
    .b_imag(-H_IMAG[0][gh]),
    .a_real(INV_REAL[0][0]),
    .a_imag(INV_IMAG[0][0]) ,
    .out_real(out_real_1[gh]),
    .out_imag(out_imag_1[gh])
    ) ; 
 end 
 endgenerate

genvar gm ; 
 generate 
 for(gm = 0 ; gm< 8 ; gm++) begin : mul_3_top_inst_1 
    mul_32x_16_top mul_32x16_inst_1 
   ( 
    .clk(clk),
    .reset_n(reset_n),
    .b_real(H_REAL[1][gm]),
    .b_imag(-H_IMAG[1][gm]),
    .a_real(INV_REAL[0][1]),
    .a_imag(INV_IMAG[0][1]) ,
    .out_real(out_real_2[gm]),
    .out_imag(out_imag_2[gm])
    ) ; 
 end 
 endgenerate

genvar gb ; 
 generate 
 for(gb = 0 ; gb< 8 ; gb++) begin : mul_3_top_inst_2
    mul_32x_16_top mul_32x16_inst_2
   ( 
    .clk(clk),
    .reset_n(reset_n),
    .b_real(H_REAL[0][gb]),
    .b_imag(-H_IMAG[0][gb]),
    .a_real(INV_REAL[1][0]),
    .a_imag(INV_IMAG[1][0]) ,
    .out_real(out_real_3[gb]),
    .out_imag(out_imag_3[gb])
    ) ; 
 end 
 endgenerate
genvar gn ; 
 generate 
 for(gn = 0 ; gn< 8 ; gn++) begin : mul_3_top_inst_3
    mul_32x_16_top mul_32x16_inst_3 
   ( 
    .clk(clk),
    .reset_n(reset_n),
    .b_real(H_REAL[1][gn]),
    .b_imag(-H_IMAG[1][gn]),
    .a_real(INV_REAL[1][1]),
    .a_imag(INV_IMAG[1][1]) ,
    .out_real(out_real_4[gn]),
    .out_imag(out_imag_4[gn])
    ) ; 
 end 
 endgenerate

integer m,n,l,v ; 
// INV 00 * H_00[0[0] to H_00[0][7]
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        for(l= 0 ; l <NRX ; l++) begin 
          Row_00_real [l] <= 0 ; 
          Row_00_imag [l] <= 0 ; 
        end 
    end 
    else begin 
          for(l= 0 ; l <NRX ; l++) begin 
              Row_00_real [l] <= out_real_1 [l] ; 
              Row_00_imag [l] <= out_imag_1 [l] ; 
          end 
    end 
end 

// INV 01 * H_01[0[0] to H_10[0][7]
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
     for(m= 0 ; m <NRX ; m++) begin 
        Row_01_real [m] <= 0 ; 
        Row_01_imag [m] <= 0 ; 
     end 
    end 
    else begin 
    for(m= 0 ; m <NRX ; m++) begin 
        Row_01_real [m] <= out_real_2 [m] ; 
        Row_01_imag [m] <= out_imag_2 [m] ; 
     end 
    end 
end 

// INV 10 * H_00[0[0] to H_00[0][7]
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        for(n = 0 ; n <NRX ; n++)begin 
            Row_10_real [n] <= 0 ; 
            Row_10_imag [n] <= 0 ; 
        end 
    end 
    else begin 
         for(n = 0 ; n <NRX ; n++)begin 
        Row_10_real [n] <= out_real_3 [n] ; 
        Row_10_imag [n] <= out_imag_3 [n] ; 
         end 
    end 
end 
//INV 11 * H_10[0] to H_10[7]
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        for(v = 0 ; v <NRX ; v++)begin 
            Row_11_real [v] <= 0 ; 
            Row_11_imag [v] <= 0 ; 
        end 
    end 
    else begin 
         for(v = 0 ; v <NRX ; v++)begin 
        Row_11_real [v] <= out_real_4 [v] ; 
        Row_11_imag [v] <= out_imag_4 [v] ; 
         end 
    end 
end 
integer r,q ;
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        for(q = 0 ; q<NRX ; q++)begin 
           row_0_real[q] <= 0 ; 
           row_0_imag[q] <= 0 ; 
        end 
    end 
    else begin 
        for(q = 0 ; q<NRX ; q++)begin 
            row_0_real[q] <= Row_00_real[q] + Row_01_real[q] ; 
            row_0_imag[q] <= Row_00_imag[q] + Row_01_imag[q] ; 
        end 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        for(r = 0 ; r<NRX ; r++)begin 
        row_1_real[r] <= 0 ; 
        row_1_imag[r] <= 0 ; 
        end 
    end 
    else begin 
        for(r = 0 ; r<NRX ; r++)begin 
        row_1_real[r] <= Row_10_real[r] + Row_11_real[r] ; 
        row_1_imag[r] <= Row_10_imag[r] + Row_11_imag[r] ; 
        end 
    end 
end 

assign m_tdata = num_layers==1 ? {512'd0,{{2{row_0_imag[7][48]}},row_0_imag[7][48 -:DW_W_REAL]},{{2{row_0_real[7][48]}},row_0_real[7][48 -:DW_W_REAL]},{{2{row_0_imag[6][48]}},row_0_imag[6][48 -:DW_W_REAL]},{{2{row_0_real[6][48]}},row_0_real[6][48 -:DW_W_REAL]},
                                  {{2{row_0_imag[5][48]}},row_0_imag[5][48 -:DW_W_REAL]},{{2{row_0_real[5][48]}},row_0_real[5][48 -:DW_W_REAL]},{{2{row_0_imag[4][48]}},row_0_imag[4][48 -:DW_W_REAL]},{{2{row_0_real[4][48]}},row_0_real[4][48 -:DW_W_REAL]},
                                  {{2{row_0_imag[3][48]}},row_0_imag[3][48 -:DW_W_REAL]},{{2{row_0_real[3][48]}},row_0_real[3][48 -:DW_W_REAL]},{{2{row_0_imag[2][48]}},row_0_imag[2][48 -:DW_W_REAL]},{{2{row_0_real[2][48]}},row_0_real[2][48 -:DW_W_REAL]},
                                  {{2{row_0_imag[1][48]}},row_0_imag[1][48 -:DW_W_REAL]},{{2{row_0_real[1][48]}},row_0_real[1][48 -:DW_W_REAL]},{{2{row_0_imag[0][48]}},row_0_imag[0][48 -:DW_W_REAL]},{{2{row_0_real[0][48]}},row_0_real[0][48 -:DW_W_REAL]
}} : 
                                {{{2{row_1_imag[7][48]}},row_1_imag[7][48 -:DW_W_REAL]},{{2{row_1_real[7][48]}},row_1_real[7][48 -:DW_W_REAL]},{{2{row_1_imag[6][48]}},row_1_imag[6][48 -:DW_W_REAL]},{{2{row_1_real[6][48]}},row_1_real[6][48 -:DW_W_REAL]},
                                 {{2{row_1_imag[5][48]}},row_1_imag[5][48 -:DW_W_REAL]},{{2{row_1_real[5][48]}},row_1_real[5][48 -:DW_W_REAL]},{{2{row_1_imag[4][48]}},row_1_imag[4][48 -:DW_W_REAL]},{{2{row_1_real[4][48]}},row_1_real[4][48 -:DW_W_REAL]} ,
                                 {{2{row_1_imag[3][48]}},row_1_imag[3][48 -:DW_W_REAL]},{{2{row_1_real[3][48]}},row_1_real[3][48 -:DW_W_REAL]},{{2{row_1_imag[2][48]}},row_1_imag[2][48 -:DW_W_REAL]},{{2{row_1_real[2][48]}},row_1_real[2][48 -:DW_W_REAL]} ,
                                 {{2{row_1_imag[1][48]}},row_1_imag[1][48 -:DW_W_REAL]},{{2{row_1_real[1][48]}},row_1_real[1][48 -:DW_W_REAL]},{{2{row_1_imag[0][48]}},row_1_imag[0][48 -:DW_W_REAL]},{{2{row_1_real[0][48]}},row_1_real[0][48 -:DW_W_REAL]} ,
                                 {{2{row_0_imag[7][48]}},row_0_imag[7][48 -:DW_W_REAL]},{{2{row_0_real[7][48]}},row_0_real[7][48 -:DW_W_REAL]},{{2{row_0_imag[6][48]}},row_0_imag[6][48 -:DW_W_REAL]},{{2{row_0_real[6][48]}},row_0_real[6][48 -:DW_W_REAL]} ,
                                 {{2{row_0_imag[5][48]}},row_0_imag[5][48 -:DW_W_REAL]},{{2{row_0_real[5][48]}},row_0_real[5][48 -:DW_W_REAL]},{{2{row_0_imag[4][48]}},row_0_imag[4][48 -:DW_W_REAL]},{{2{row_0_real[4][48]}},row_0_real[4][48 -:DW_W_REAL]} ,
                                 {{2{row_0_imag[3][48]}},row_0_imag[3][48 -:DW_W_REAL]},{{2{row_0_real[3][48]}},row_0_real[3][48 -:DW_W_REAL]},{{2{row_0_imag[2][48]}},row_0_imag[2][48 -:DW_W_REAL]},{{2{row_0_real[2][48]}},row_0_real[2][48 -:DW_W_REAL]},
                                 {{2{row_0_imag[1][48]}},row_0_imag[1][48 -:DW_W_REAL]},{{2{row_0_real[1][48]}},row_0_real[1][48 -:DW_W_REAL]},{{2{row_0_imag[0][48]}},row_0_imag[0][48 -:DW_W_REAL]},{{2{row_0_real[0][48]}},row_0_real[0][48 -:DW_W_REAL]} } ; 


always_ff @(posedge clk) begin
    if (~reset_n) begin
       valid_pipe=0;
    end
    else begin     
        valid_pipe <= {valid_pipe[10:0],(inv_tvalid && h_tvalid)};
    end    
end

assign m_tvalid = valid_pipe[11];

endmodule 
 