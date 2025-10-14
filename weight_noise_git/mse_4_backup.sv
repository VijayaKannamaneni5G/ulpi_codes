module mse_4_backup
#(             parameter   MAX_LAYERS = 4,
               parameter   NRX = 8 ,
               parameter   DW_H_REAL = 16,
               parameter   DW_H = DW_H_REAL * 2,
               parameter   DW_NOISE =32,
               parameter   DW_IN_WIDTH = DW_H * MAX_LAYERS *  NRX ,
               parameter   DW_OUT_WIDTH = DW_H_REAL * MAX_LAYERS * MAX_LAYERS* MAX_LAYERS

)
 (
    input clk ,
    input reset_n,
    
    input  logic [2:0         ]    num_layers,
    input  logic [DW_IN_WIDTH - 1 :0] s_data,
    input  logic                      s_valid,
    input  logic                      s_last,

    input  logic [DW_NOISE - 1 :0] noise_data  ,
    input  logic                   noise_valid ,  
    input  logic                   noise_last  ,
  
    output logic  [DW_OUT_WIDTH- 1 :0]  hh_data, 
    output logic                        hh_valid,
    output logic                        hh_last
) ;

  localparam  PIPE_DEPTH = 12 ;
  logic s_valid_reg[PIPE_DEPTH] ; 
  logic [DW_NOISE - 1 :0] noise_data_reg[PIPE_DEPTH] ; 
  logic noise_valid_reg[PIPE_DEPTH] ;

//  R00 registers 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL-1:0] H_real [0:NRX-1][0:MAX_LAYERS-1];
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL-1:0] H_imag [0:NRX-1][0:MAX_LAYERS-1];
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_sum_00[NRX]            ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_sum_00[NRX]            ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_00[4]            ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +2 :0] Real_sum_00_reg[2]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +3 :0] Real_sum_final_00         ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_00[NRX]            ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_mul_00[NRX]            ;
 // R11 registers 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_sum_11[NRX]     ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_sum_11[NRX]     ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_11[4]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +2 :0] Real_sum_11_reg[2] ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +3 :0] Real_sum_final_11  ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_11[NRX]      ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0] H_imag_mul_11[NRX]     ;
// R01 registers
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_01[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_01[NRX]        ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_01[4]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] Real_sum_01_reg[2]   ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] Real_sum_final_01    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_01[4]       ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] imag_sum_01_reg[2]   ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] imag_sum_final_01    ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_01[NRX]         ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_mul_01[NRX]         ;
// R22 registers
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_22[NRX]      ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_mul_22[NRX]      ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_sum_22[NRX]      ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_sum_22[NRX]      ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_22[4]         ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +2 :0] Real_sum_22_reg[2]  ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +3 :0] Real_sum_final_22   ; 
// R33 registers
   (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_33[NRX]       ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_mul_33[NRX]         ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_sum_33[NRX]         ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_sum_33[NRX]         ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2+1 :0] Real_sum_33[4]            ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +2 :0] Real_sum_33_reg[2]     ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +3 :0] Real_sum_final_33      ; 
// R02 registers 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_mul_02[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_mul_02[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_02[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_02[NRX]        ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_02[4]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] Real_sum_02_reg[2]   ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] Real_sum_final_02    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_02[4]       ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] imag_sum_02_reg[2]   ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] imag_sum_final_02    ;  
// R03 registers 
   (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_mul_03[NRX]      ; 
   (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_mul_03[NRX]      ; 
   (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_03[NRX]      ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_03[NRX]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_03[4]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] Real_sum_03_reg[2]   ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] Real_sum_final_03    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_03[4]       ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] imag_sum_03_reg[2]   ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] imag_sum_final_03    ;  
  // R12 registers 
   (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_mul_12[NRX]      ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_mul_12[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_12[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_12[NRX]        ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_12[4]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] Real_sum_12_reg[2]   ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] Real_sum_final_12    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_12[4]       ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] imag_sum_12_reg[2]   ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] imag_sum_final_12    ;  
// R13 registers 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_mul_13[NRX]         ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_mul_13[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_13[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_13[NRX]        ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_13[4]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] Real_sum_13_reg[2]   ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] Real_sum_final_13    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_13[4]       ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] imag_sum_13_reg[2]   ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] imag_sum_final_13    ;  
// R23 registers 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_mul_23[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_mul_23[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_23[NRX]        ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_23[NRX]        ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_23[4]       ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] Real_sum_23_reg[2]   ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] Real_sum_final_23    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_23[4]       ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 2 : 0] imag_sum_23_reg[2]   ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 3 : 0] imag_sum_final_23    ; 
   //output registers   
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_00_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_00_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_01_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_01_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_02_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_02_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_03_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_03_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_10_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_10_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_11_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_11_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_12_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_12_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_13_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_13_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_20_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_20_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_21_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_21_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_22_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_22_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_23_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_23_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_30_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_30_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_31_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_31_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_32_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_32_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_33_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_33_imag    ; 
     logic hh_last_reg[12] ; 

   
     genvar gj,gi;
    generate
        if(MAX_LAYERS == 1) begin        
              for (gi = 0; gi < NRX; gi++) begin : RX_GEN
                always_ff @(posedge clk) begin
                H_real[gi][0] <=    s_data[DW_H_REAL * 2 * gi +: DW_H_REAL] ;	       
                H_imag[gi][0] <=    s_data[DW_H_REAL * gi *2 + DW_H_REAL+: DW_H_REAL] ;                      

            end 
        end 
        end
       else begin 
        for (gj = 0; gj < MAX_LAYERS; gj++) begin : LAYER_GEN
            for (gi = 0; gi < NRX; gi++) begin : RX_GEN
                always_ff @(posedge clk) begin
                    if (!reset_n) begin
                        H_real[gi][gj] <= 0;
                        H_imag[gi][gj] <= 0;
                    end else if (s_valid) begin
                        H_real[gi][gj] <= s_data[DW_H_REAL * (2*(NRX*gj + gi)) +: DW_H_REAL];
                        H_imag[gi][gj] <= s_data[DW_H_REAL * (2*(NRX*gj + gi) + 1) +: DW_H_REAL];
                    end else begin
                        H_real[gi][gj] <= 0;
                        H_imag[gi][gj] <= 0;
                    end
                end
            end
        end
       end
    endgenerate 


genvar gx ; 
generate 
for ( gx = 0 ; gx < NRX ; gx++) begin  : R00 
  mul_dsp_16 inst_1 (
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gx][0]),
    .b_real(H_real[gx][0]),
    .a_imag(H_imag[gx][0]),
    .b_imag(-H_imag[gx][0]),
    .res_mul({H_imag_mul_00[gx],H_real_mul_00[gx]})
  );
end    
endgenerate


genvar gy ; 
generate 
for ( gy = 0 ; gy < NRX ; gy++) begin  : R11
  mul_dsp_16 inst_2(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gy][1]),
    .b_real(H_real[gy][1]),
    .a_imag(H_imag[gy][1]),
    .b_imag(-H_imag[gy][1]),
    .res_mul({H_imag_mul_11[gy],H_real_mul_11[gy]})
  );
end    
endgenerate


genvar gz ; 
generate 
for ( gz =0 ; gz < NRX ; gz++) begin  : R01
  mul_dsp_16 inst_3(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gz][0]),
    .b_real(H_real[gz][1]),
    .a_imag(H_imag[gz][0]),
    .b_imag(-H_imag[gz][1]),
    .res_mul({H_imag_mul_01[gz],H_real_mul_01[gz]})
  );
end    
endgenerate
 
genvar ga ; 
generate 
for ( ga =0 ; ga < NRX ; ga++) begin  : R22
  mul_dsp_16 inst_4(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[ga][2]),
    .b_real(H_real[ga][2]),
    .a_imag(H_imag[ga][2]),
    .b_imag(-H_imag[ga][2]),
    .res_mul({H_imag_mul_22[ga],H_real_mul_22[ga]})
  );
end    
endgenerate
// 
genvar gb ; 
generate 
for ( gb =0 ; gb < NRX ; gb++) begin  : R33
  mul_dsp_16 inst_5(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gb][3]),
    .b_real(H_real[gb][3]),
    .a_imag(H_imag[gb][3]),
    .b_imag(-H_imag[gb][3]),
    .res_mul({H_imag_mul_33[gb],H_real_mul_33[gb]})
  );
end    
endgenerate
// 
genvar gc ; 
generate 
for ( gc =0 ; gc < NRX ; gc++) begin  : R02
  mul_dsp_16 inst_6(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gc][0]),
    .b_real(H_real[gc][2]),
    .a_imag(H_imag[gc][0]),
    .b_imag(-H_imag[gc][2]),
    .res_mul({H_imag_mul_02[gc],H_real_mul_02[gc]})
  );
end    
endgenerate
// 
// 
genvar gd ; 
generate 
for ( gd =0 ; gd < NRX ; gd++) begin  : R03
  mul_dsp_16 inst_7(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gd][0]),
    .b_real(H_real[gd][3]),
    .a_imag(H_imag[gd][0]),
    .b_imag(-H_imag[gd][3]),
    .res_mul({H_imag_mul_03[gd],H_real_mul_03[gd]})
  );
end    
endgenerate
// 
genvar ge ; 
generate 
for ( ge =0 ; ge < NRX ; ge++) begin  : R12
  mul_dsp_16 inst_8(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[ge][1]),
    .b_real(H_real[ge][2]),
    .a_imag(H_imag[ge][1]),
    .b_imag(-H_imag[ge][2]),
    .res_mul({H_imag_mul_12[ge],H_real_mul_12[ge]})
  );
end    
endgenerate
// 
genvar gf ; 
generate 
for ( gf =0 ; gf < NRX ; gf++) begin  : R13
  mul_dsp_16 inst_9(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gf][1]),
    .b_real(H_real[gf][3]),
    .a_imag(H_imag[gf][1]),
    .b_imag(-H_imag[gf][3]),
    .res_mul({H_imag_mul_13[gf],H_real_mul_13[gf]})
  );
end    
endgenerate
// 
// 
genvar gh ; 
generate 
for ( gh =0 ; gh < NRX ; gh++) begin  : R23
  mul_dsp_16 inst_6(
    .clk(clk),
    .reset_n(reset_n),
    .a_real(H_real[gh][2]),
    .b_real(H_real[gh][3]),
    .a_imag(H_imag[gh][2]),
    .b_imag(-H_imag[gh][3]),
    .res_mul({H_imag_mul_23[gh],H_real_mul_23[gh]})
  );
end    
endgenerate
// 





integer i  ;


// R00 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
                H_real_sum_00[i]   <= 0 ; 
                H_real_sum_00[i]   <= 0 ;       
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin                        
          H_real_sum_00[i]      <= H_real_mul_00[i] ; 
          H_imag_sum_00[i]      <= H_imag_mul_00[i]              ; 
        end 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin
        Real_sum_00[0]     <= 0 ; 
        Real_sum_00[1]     <= 0 ; 
        Real_sum_00[2]     <= 0 ; 
        Real_sum_00[3]     <= 0 ;        
        Real_sum_00_reg[0] <= 0 ;
        Real_sum_00_reg[1] <= 0 ; 
        Real_sum_final_00  <= 0 ; 
    end 
    else begin
        Real_sum_00[0]     <=   H_real_sum_00[0]          +  H_real_sum_00[1]    ; 
        Real_sum_00[1]     <=   H_real_sum_00[2]          +  H_real_sum_00[3]    ; 
        Real_sum_00[2]     <=   H_real_sum_00[4]          +  H_real_sum_00[5]    ; 
        Real_sum_00[3]     <=   H_real_sum_00[6]          +  H_real_sum_00[7]    ;  
        Real_sum_00_reg[0] <=   Real_sum_00[0]            +  Real_sum_00[1]      ; 
        Real_sum_00_reg[1] <=   Real_sum_00[2]            +  Real_sum_00[3]      ; 
        Real_sum_final_00  <=   Real_sum_00_reg[0]        +  Real_sum_00_reg[1]  ; 
    end 
end 

//R11
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
                H_real_sum_11[i]   <= 0 ; 
                H_imag_sum_11[i]   <= 0 ;       
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin                        
          H_real_sum_11[i]      <= H_real_mul_11[i] ; 
          H_imag_sum_11[i]      <= H_imag_mul_11[i]             ; 
        end 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin
        Real_sum_11[0]     <= 0 ; 
        Real_sum_11[1]     <= 0 ; 
        Real_sum_11[2]     <= 0 ; 
        Real_sum_11[3]     <= 0 ;        
        Real_sum_11_reg[0] <= 0 ;
        Real_sum_11_reg[1] <= 0 ; 
        Real_sum_final_11  <= 0 ; 
    end 
    else begin
        Real_sum_11[0]     <=   H_real_sum_11[0]          +  H_real_sum_11[1]    ; 
        Real_sum_11[1]     <=   H_real_sum_11[2]          +  H_real_sum_11[3]    ; 
        Real_sum_11[2]     <=   H_real_sum_11[4]          +  H_real_sum_11[5]    ; 
        Real_sum_11[3]     <=   H_real_sum_11[6]          +  H_real_sum_11[7]    ;  
        Real_sum_11_reg[0] <=   Real_sum_11[0]            +  Real_sum_11[1]      ; 
        Real_sum_11_reg[1] <=   Real_sum_11[2]            +  Real_sum_11[3]      ; 
        Real_sum_final_11  <=   Real_sum_11_reg[0]        +  Real_sum_11_reg[1]  ; 
    end 
end 

//R22
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
          for( i = 0 ; i < 8 ; i++)begin 
                H_real_sum_22[i]   <= 0 ; 
                H_imag_sum_22[i]   <= 0 ; 
          end
    end 
    //  
    else begin 
        for( i = 0 ; i < 8 ; i++)begin 
          H_real_sum_22[i]      <=  H_real_mul_22[i] ;       
          H_imag_sum_22[i]      <=  H_imag_mul_22[i] ;             
        end 
    end 
end 
// 
always_ff@(posedge clk)begin 
    if(!reset_n)begin
        Real_sum_22[0]     <= 0 ; 
        Real_sum_22[1]     <= 0 ; 
        Real_sum_22[2]     <= 0 ; 
        Real_sum_22[3]     <= 0 ;        
        Real_sum_22_reg[0] <= 0 ;
        Real_sum_22_reg[1] <= 0 ; 
        Real_sum_final_22  <= 0 ; 
    end 
    else begin
        Real_sum_22[0]     <=   H_real_sum_22[0]          +  H_real_sum_22[1]    ; 
        Real_sum_22[1]     <=   H_real_sum_22[2]          +  H_real_sum_22[3]    ; 
        Real_sum_22[2]     <=   H_real_sum_22[4]          +  H_real_sum_22[5]    ; 
        Real_sum_22[3]     <=   H_real_sum_22[6]          +  H_real_sum_22[7]    ;  
        Real_sum_22_reg[0] <=   Real_sum_22[0]            +  Real_sum_22[1]      ; 
        Real_sum_22_reg[1] <=   Real_sum_22[2]            +  Real_sum_22[3]      ; 
        Real_sum_final_22  <=   Real_sum_22_reg[0]        +  Real_sum_22_reg[1]  ; 
    end 
end 
// 
// R33 
// 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
               H_real_sum_33[i]   <= 0 ; 
                H_imag_sum_33[i]   <= 0 ; 
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin 
          H_real_sum_33[i]         <= H_real_mul_33[i]  ; 
          H_imag_sum_33[i]         <= H_imag_mul_33[i]  ; 
        end 
    end 
end 
// 
// 
always_ff@(posedge clk)begin 
    if(!reset_n)begin
        Real_sum_33[0]     <= 0 ; 
        Real_sum_33[1]     <= 0 ; 
        Real_sum_33[2]     <= 0 ; 
        Real_sum_33[3]     <= 0 ;        
        Real_sum_33_reg[0] <= 0 ;
        Real_sum_33_reg[1] <= 0 ; 
        Real_sum_final_33  <= 0 ; 
    end 
    else begin
        Real_sum_33[0]     <=   H_real_sum_33[0]          +  H_real_sum_33[1]    ; 
        Real_sum_33[1]     <=   H_real_sum_33[2]          +  H_real_sum_33[3]    ; 
        Real_sum_33[2]     <=   H_real_sum_33[4]          +  H_real_sum_33[5]    ; 
        Real_sum_33[3]     <=   H_real_sum_33[6]          +  H_real_sum_33[7]    ;  
        Real_sum_33_reg[0] <=   Real_sum_33[0]            +  Real_sum_33[1]      ; 
        Real_sum_33_reg[1] <=   Real_sum_33[2]            +  Real_sum_33[3]      ; 
        Real_sum_final_33  <=   Real_sum_33_reg[0]        +  Real_sum_33_reg[1]  ; 
    end 
end 


// R01 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
                H_real_sum_01[i]      <= 0 ; 
                H_imag_sum_01[i]      <= 0 ; 
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin                                  
                H_real_sum_01[i]           <=  H_real_mul_01[i] ;
                H_imag_sum_01[i]           <=  H_imag_mul_01[i] ;            
        end 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            Real_sum_01[0]      <= 0 ; 
            Real_sum_01[1]      <= 0 ; 
            Real_sum_01[2]      <= 0 ; 
            Real_sum_01[3]      <= 0 ; 
            Real_sum_01_reg[0]  <= 0 ; 
            Real_sum_01_reg[1]  <= 0 ; 
            Real_sum_final_01   <= 0 ; 
            imag_sum_01[0]      <= 0 ; 
            imag_sum_01[1]      <= 0 ; 
            imag_sum_01[2]      <= 0 ; 
            imag_sum_01[3]      <= 0 ; 
            imag_sum_01_reg[0]  <= 0 ; 
            imag_sum_01_reg[1]  <= 0 ; 
            imag_sum_final_01   <= 0 ; 

    end 
    else begin 
         Real_sum_01[0]     <=  H_real_sum_01[0]        +  H_real_sum_01[1]        ; 
         Real_sum_01[1]     <=  H_real_sum_01[2]        +  H_real_sum_01[3]        ; 
         Real_sum_01[2]     <=  H_real_sum_01[4]        +  H_real_sum_01[5]        ; 
         Real_sum_01[3]     <=  H_real_sum_01[6]        +  H_real_sum_01[7]        ; 
         Real_sum_01_reg[0] <=  Real_sum_01[0]          +  Real_sum_01[1]          ;  
         Real_sum_01_reg[1] <=  Real_sum_01[2]          +  Real_sum_01[3]          ; 
         Real_sum_final_01  <=  Real_sum_01_reg[0]      +  Real_sum_01_reg[1]      ;   
         imag_sum_01[0]     <=  H_imag_sum_01[0]        +  H_imag_sum_01[1]        ; 
         imag_sum_01[1]     <=  H_imag_sum_01[2]        +  H_imag_sum_01[3]        ; 
         imag_sum_01[2]     <=  H_imag_sum_01[4]        +  H_imag_sum_01[5]        ; 
         imag_sum_01[3]     <=  H_imag_sum_01[6]        +  H_imag_sum_01[7]        ; 
         imag_sum_01_reg[0] <=  imag_sum_01[0]          +  imag_sum_01[1]          ;  
         imag_sum_01_reg[1] <=  imag_sum_01[2]          +  imag_sum_01[3]          ; 
         imag_sum_final_01  <=  imag_sum_01_reg[0]      +  imag_sum_01_reg[1]      ;         
    end 
end


//R02 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
                H_real_sum_02[i]      <= 0 ; 
                H_imag_sum_02[i]      <= 0 ; 
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin 
            H_real_sum_02[i]           <=   H_real_mul_02[i][0]       ;
            H_imag_sum_02[i]           <=   H_imag_mul_02[i][0]       ;               
        end 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            Real_sum_02[0]      <= 0 ; 
            Real_sum_02[1]      <= 0 ; 
            Real_sum_02[2]      <= 0 ; 
            Real_sum_02[3]      <= 0 ; 
            Real_sum_02_reg[0]  <= 0 ; 
            Real_sum_02_reg[1]  <= 0 ; 
            Real_sum_final_02   <= 0 ; 
            imag_sum_02[0]      <= 0 ; 
            imag_sum_02[1]      <= 0 ; 
            imag_sum_02[2]      <= 0 ; 
            imag_sum_02[3]      <= 0 ; 
            imag_sum_02_reg[0]  <= 0 ; 
            imag_sum_02_reg[1]  <= 0 ; 
            imag_sum_final_02   <= 0 ; 

    end 
    else begin 
         Real_sum_02[0]     <=  H_real_sum_02[0]        +  H_real_sum_02[1]        ; 
         Real_sum_02[1]     <=  H_real_sum_02[2]        +  H_real_sum_02[3]        ; 
         Real_sum_02[2]     <=  H_real_sum_02[4]        +  H_real_sum_02[5]        ; 
         Real_sum_02[3]     <=  H_real_sum_02[6]        +  H_real_sum_02[7]        ; 
         Real_sum_02_reg[0] <=  Real_sum_02[0]          +  Real_sum_02[1]          ;  
         Real_sum_02_reg[1] <=  Real_sum_02[2]          +  Real_sum_02[3]          ; 
         Real_sum_final_02  <=  Real_sum_02_reg[0]      +  Real_sum_02_reg[1]      ;   
         imag_sum_02[0]     <=  H_imag_sum_02[0]        +  H_imag_sum_02[1]        ; 
         imag_sum_02[1]     <=  H_imag_sum_02[2]        +  H_imag_sum_02[3]        ; 
         imag_sum_02[2]     <=  H_imag_sum_02[4]        +  H_imag_sum_02[5]        ; 
         imag_sum_02[3]     <=  H_imag_sum_02[6]        +  H_imag_sum_02[7]        ; 
         imag_sum_02_reg[0] <=  imag_sum_02[0]          +  imag_sum_02[1]          ;  
         imag_sum_02_reg[1] <=  imag_sum_02[2]          +  imag_sum_02[3]          ; 
         imag_sum_final_02  <=  imag_sum_02_reg[0]      +  imag_sum_02_reg[1]      ;         
    end 
end

//R03
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
                H_real_sum_03[i]      <= 0 ; 
                H_imag_sum_03[i]      <= 0 ; 
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin 
             H_real_sum_03[i]           <=    H_real_mul_03[i][0] ; 
             H_imag_sum_03[i]           <=    H_imag_mul_03[i][0] ;           
        end ; 
    end 
end 


always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            Real_sum_03[0]      <= 0 ; 
            Real_sum_03[1]      <= 0 ; 
            Real_sum_03[2]      <= 0 ; 
            Real_sum_03[3]      <= 0 ; 
            Real_sum_03_reg[0]  <= 0 ; 
            Real_sum_03_reg[1]  <= 0 ; 
            Real_sum_final_03   <= 0 ; 
            imag_sum_03[0]      <= 0 ; 
            imag_sum_03[1]      <= 0 ; 
            imag_sum_03[2]      <= 0 ; 
            imag_sum_03[3]      <= 0 ; 
            imag_sum_03_reg[0]  <= 0 ; 
            imag_sum_03_reg[1]  <= 0 ; 
            imag_sum_final_03   <= 0 ; 

    end 
    else begin 
         Real_sum_03[0]     <=  H_real_sum_03[0]        +  H_real_sum_03[1]        ; 
         Real_sum_03[1]     <=  H_real_sum_03[2]        +  H_real_sum_03[3]        ; 
         Real_sum_03[2]     <=  H_real_sum_03[4]        +  H_real_sum_03[5]        ; 
         Real_sum_03[3]     <=  H_real_sum_03[6]        +  H_real_sum_03[7]        ; 
         Real_sum_03_reg[0] <=  Real_sum_03[0]          +  Real_sum_03[1]          ;  
         Real_sum_03_reg[1] <=  Real_sum_03[2]          +  Real_sum_03[3]          ; 
         Real_sum_final_03  <=  Real_sum_03_reg[0]      +  Real_sum_03_reg[1]      ;   
         imag_sum_03[0]     <=  H_imag_sum_03[0]        +  H_imag_sum_03[1]        ; 
         imag_sum_03[1]     <=  H_imag_sum_03[2]        +  H_imag_sum_03[3]        ; 
         imag_sum_03[2]     <=  H_imag_sum_03[4]        +  H_imag_sum_03[5]        ; 
         imag_sum_03[3]     <=  H_imag_sum_03[6]        +  H_imag_sum_03[7]        ; 
         imag_sum_03_reg[0] <=  imag_sum_03[0]          +  imag_sum_03[1]          ;  
         imag_sum_03_reg[1] <=  imag_sum_03[2]          +  imag_sum_03[3]          ; 
         imag_sum_final_03  <=  imag_sum_03_reg[0]      +  imag_sum_03_reg[1]      ;         
    end 
end

// R12
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin 
                H_real_sum_12[i]      <= 0 ; 
                H_imag_sum_12[i]      <= 0 ; 
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin 
                H_real_sum_12[i]           <=   H_real_mul_12[i][0]   ; 
                H_imag_sum_12[i]           <=   H_imag_mul_12[i][0]   ;       
        end 
    end 
end 


always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            Real_sum_12[0]      <= 0 ; 
            Real_sum_12[1]      <= 0 ; 
            Real_sum_12[2]      <= 0 ; 
            Real_sum_12[3]      <= 0 ; 
            Real_sum_12_reg[0]  <= 0 ; 
            Real_sum_12_reg[1]  <= 0 ; 
            Real_sum_final_12   <= 0 ; 
            imag_sum_12[0]      <= 0 ; 
            imag_sum_12[1]      <= 0 ; 
            imag_sum_12[2]      <= 0 ; 
            imag_sum_12[3]      <= 0 ; 
            imag_sum_12_reg[0]  <= 0 ; 
            imag_sum_12_reg[1]  <= 0 ; 
            imag_sum_final_12   <= 0 ; 

    end 
    else begin 
         Real_sum_12[0]     <=  H_real_sum_12[0]        +  H_real_sum_12[1]        ; 
         Real_sum_12[1]     <=  H_real_sum_12[2]        +  H_real_sum_12[3]        ; 
         Real_sum_12[2]     <=  H_real_sum_12[4]        +  H_real_sum_12[5]        ; 
         Real_sum_12[3]     <=  H_real_sum_12[6]        +  H_real_sum_12[7]        ; 
         Real_sum_12_reg[0] <=  Real_sum_12[0]          +  Real_sum_12[1]          ;  
         Real_sum_12_reg[1] <=  Real_sum_12[2]          +  Real_sum_12[3]          ; 
         Real_sum_final_12  <=  Real_sum_12_reg[0]      +  Real_sum_12_reg[1]      ;   
         imag_sum_12[0]     <=  H_imag_sum_12[0]        +  H_imag_sum_12[1]        ; 
         imag_sum_12[1]     <=  H_imag_sum_12[2]        +  H_imag_sum_12[3]        ; 
         imag_sum_12[2]     <=  H_imag_sum_12[4]        +  H_imag_sum_12[5]        ; 
         imag_sum_12[3]     <=  H_imag_sum_12[6]        +  H_imag_sum_12[7]        ; 
         imag_sum_12_reg[0] <=  imag_sum_12[0]          +  imag_sum_12[1]          ;  
         imag_sum_12_reg[1] <=  imag_sum_12[2]          +  imag_sum_12[3]          ; 
         imag_sum_final_12  <=  imag_sum_12_reg[0]      +  imag_sum_12_reg[1]      ;         
    end 
end

//R13
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin   
                H_real_sum_13[i]      <= 0 ;  
                H_imag_sum_13[i]      <= 0 ;  
           end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin 
                 H_real_sum_13[i]           <=   H_real_mul_13[i][0]    ;
                H_imag_sum_13[i]            <=   H_imag_mul_13[i][0]    ;         
        end 
    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            Real_sum_13[0]      <= 0 ; 
            Real_sum_13[1]      <= 0 ; 
            Real_sum_13[2]      <= 0 ; 
            Real_sum_13[3]      <= 0 ; 
            Real_sum_13_reg[0]  <= 0 ; 
            Real_sum_13_reg[1]  <= 0 ; 
            Real_sum_final_13   <= 0 ; 
            imag_sum_13[0]      <= 0 ; 
            imag_sum_13[1]      <= 0 ; 
            imag_sum_13[2]      <= 0 ; 
            imag_sum_13[3]      <= 0 ; 
            imag_sum_13_reg[0]  <= 0 ; 
            imag_sum_13_reg[1]  <= 0 ; 
            imag_sum_final_13   <= 0 ; 

    end 
    else begin 
         Real_sum_13[0]     <=  H_real_sum_13[0]        +  H_real_sum_13[1]        ; 
         Real_sum_13[1]     <=  H_real_sum_13[2]        +  H_real_sum_13[3]        ; 
         Real_sum_13[2]     <=  H_real_sum_13[4]        +  H_real_sum_13[5]        ; 
         Real_sum_13[3]     <=  H_real_sum_13[6]        +  H_real_sum_13[7]        ; 
         Real_sum_13_reg[0] <=  Real_sum_13[0]          +  Real_sum_13[1]          ;  
         Real_sum_13_reg[1] <=  Real_sum_13[2]          +  Real_sum_13[3]          ; 
         Real_sum_final_13  <=  Real_sum_13_reg[0]      +  Real_sum_13_reg[1]      ;   
         imag_sum_13[0]     <=  H_imag_sum_13[0]        +  H_imag_sum_13[1]        ; 
         imag_sum_13[1]     <=  H_imag_sum_13[2]        +  H_imag_sum_13[3]        ; 
         imag_sum_13[2]     <=  H_imag_sum_13[4]        +  H_imag_sum_13[5]        ; 
         imag_sum_13[3]     <=  H_imag_sum_13[6]        +  H_imag_sum_13[7]        ; 
         imag_sum_13_reg[0] <=  imag_sum_13[0]          +  imag_sum_13[1]          ;  
         imag_sum_13_reg[1] <=  imag_sum_13[2]          +  imag_sum_13[3]          ; 
         imag_sum_final_13  <=  imag_sum_13_reg[0]      +  imag_sum_13_reg[1]      ;         
    end 
end

//c1* d1' ..... c8 * d8'
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(i = 0 ; i < 8 ; i++)begin  
                H_real_sum_23[i]      <= 0 ;
                H_imag_sum_23[i]      <= 0 ; 
            end 
    end 
    else begin 
        for( i = 0 ; i < 8 ; i++)begin  
                H_real_sum_23[i]           <=   H_real_mul_23[i][0]   ;
                H_imag_sum_23[i]           <=   H_imag_mul_23[i][0]   ;       
        end 
    end 
end 


always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            Real_sum_23[0]      <= 0 ; 
            Real_sum_23[1]      <= 0 ; 
            Real_sum_23[2]      <= 0 ; 
            Real_sum_23[3]      <= 0 ; 
            Real_sum_23_reg[0]  <= 0 ; 
            Real_sum_23_reg[1]  <= 0 ; 
            Real_sum_final_23   <= 0 ; 
            imag_sum_23[0]      <= 0 ; 
            imag_sum_23[1]      <= 0 ; 
            imag_sum_23[2]      <= 0 ; 
            imag_sum_23[3]      <= 0 ; 
            imag_sum_23_reg[0]  <= 0 ; 
            imag_sum_23_reg[1]  <= 0 ; 
            imag_sum_final_23   <= 0 ; 

    end 
    else begin 
         Real_sum_23[0]     <=  H_real_sum_23[0]        +  H_real_sum_23[1]        ; 
         Real_sum_23[1]     <=  H_real_sum_23[2]        +  H_real_sum_23[3]        ; 
         Real_sum_23[2]     <=  H_real_sum_23[4]        +  H_real_sum_23[5]        ; 
         Real_sum_23[3]     <=  H_real_sum_23[6]        +  H_real_sum_23[7]        ; 
         Real_sum_23_reg[0] <=  Real_sum_23[0]          +  Real_sum_23[1]          ;  
         Real_sum_23_reg[1] <=  Real_sum_23[2]          +  Real_sum_23[3]          ; 
         Real_sum_final_23  <=  Real_sum_23_reg[0]      +  Real_sum_23_reg[1]      ;   
         imag_sum_23[0]     <=  H_imag_sum_23[0]        +  H_imag_sum_23[1]        ; 
         imag_sum_23[1]     <=  H_imag_sum_23[2]        +  H_imag_sum_23[3]        ; 
         imag_sum_23[2]     <=  H_imag_sum_23[4]        +  H_imag_sum_23[5]        ; 
         imag_sum_23[3]     <=  H_imag_sum_23[6]        +  H_imag_sum_23[7]        ; 
         imag_sum_23_reg[0] <=  imag_sum_23[0]          +  imag_sum_23[1]          ;  
         imag_sum_23_reg[1] <=  imag_sum_23[2]          +  imag_sum_23[3]          ; 
         imag_sum_final_23  <=  imag_sum_23_reg[0]      +  imag_sum_23_reg[1]      ;         
    end 
end


always@(posedge clk) begin 
    if(!reset_n)begin 
            hh_out_matrix_00_real   <=  0  ;
            hh_out_matrix_00_imag   <=  0  ;
            hh_out_matrix_01_real   <=  0  ;
            hh_out_matrix_01_imag   <=  0  ;
            hh_out_matrix_11_real   <=  0  ;
            hh_out_matrix_11_imag   <=  0  ;
            hh_out_matrix_10_real   <=  0  ;
            hh_out_matrix_10_imag   <=  0  ;
            hh_out_matrix_02_real   <=  0  ;
            hh_out_matrix_02_imag   <=  0  ;
            hh_out_matrix_03_real   <=  0  ;
            hh_out_matrix_03_imag   <=  0  ;       
            hh_out_matrix_12_real   <=  0  ;
            hh_out_matrix_12_imag   <=  0  ;
            hh_out_matrix_13_real   <=  0  ;
            hh_out_matrix_13_imag   <=  0  ;
            hh_out_matrix_20_real   <=  0  ;
            hh_out_matrix_20_imag   <=  0  ;
            hh_out_matrix_21_real   <=  0  ;
            hh_out_matrix_21_imag   <=  0  ;
            hh_out_matrix_22_real   <=  0  ;
            hh_out_matrix_22_imag   <=  0  ;
            hh_out_matrix_23_real   <=  0  ;
            hh_out_matrix_23_imag   <=  0  ;
            hh_out_matrix_30_real   <=  0  ; 
            hh_out_matrix_30_imag   <=  0  ; 
            hh_out_matrix_31_real   <=  0  ; 
            hh_out_matrix_31_imag   <=  0  ; 
            hh_out_matrix_32_real   <=  0  ; 
            hh_out_matrix_32_imag   <=  0  ; 
            hh_out_matrix_33_real   <=  0  ; 
            hh_out_matrix_33_imag   <=  0  ; 

    end
    else begin 
         hh_out_matrix_00_real   <= Real_sum_final_00 [34:3]+ {noise_data_reg[PIPE_DEPTH - 2 ]}  ;
         hh_out_matrix_00_imag   <= 32'd0               ; 
         hh_out_matrix_01_real   <= Real_sum_final_01 [34:3]  ;
         hh_out_matrix_01_imag   <= imag_sum_final_01 [34:3]  ;  
         hh_out_matrix_10_real   <= Real_sum_final_01 [34:3]  ;
         hh_out_matrix_10_imag   <= -imag_sum_final_01[34:3]  ; 
         hh_out_matrix_11_real   <= Real_sum_final_11 [34:3] + {noise_data_reg[PIPE_DEPTH - 2 ]}   ;
         hh_out_matrix_11_imag   <= 32'd0               ;  
         hh_out_matrix_12_real   <= Real_sum_final_12 [34:3]  ;
         hh_out_matrix_02_real   <= Real_sum_final_02 [34:3]  ;
         hh_out_matrix_02_imag   <= imag_sum_final_02 [34:3]  ;  
         hh_out_matrix_03_real   <= Real_sum_final_03 [34:3]  ;
         hh_out_matrix_03_imag   <= imag_sum_final_03 [34:3]  ;  
         hh_out_matrix_10_real   <= Real_sum_final_01 [34:3]  ;
         hh_out_matrix_10_imag   <= -imag_sum_final_01[34:3]  ; 
         hh_out_matrix_11_real   <= Real_sum_final_11 [34:3] + {noise_data_reg[PIPE_DEPTH - 2 ]}   ;
         hh_out_matrix_11_imag   <= 32'd0               ;  
         hh_out_matrix_12_real   <= Real_sum_final_12 [34:3]  ;
         hh_out_matrix_12_imag   <= imag_sum_final_12 [34:3]  ;  
         hh_out_matrix_13_real   <= Real_sum_final_13 [34:3]  ;
         hh_out_matrix_13_imag   <= imag_sum_final_13 [34:3]  ;  

         hh_out_matrix_20_real   <= Real_sum_final_02  [34:3] ;
         hh_out_matrix_20_imag   <= -imag_sum_final_02 [34:3] ; 
         hh_out_matrix_21_real   <= Real_sum_final_12  [34:3] ;
         hh_out_matrix_21_imag   <= -imag_sum_final_12 [34:3] ;
         hh_out_matrix_22_real   <= Real_sum_final_22  [34:3] + {noise_data_reg[PIPE_DEPTH - 2 ]}   ;
         hh_out_matrix_22_imag   <= 32'd0               ;  
         hh_out_matrix_23_real   <= Real_sum_final_23  [34:3] ;
         hh_out_matrix_23_imag   <= imag_sum_final_23  [34:3] ;  

        hh_out_matrix_30_real   <= Real_sum_final_03  [34:3]  ;
        hh_out_matrix_30_imag   <= -imag_sum_final_03 [34:3]  ; 
        hh_out_matrix_31_real   <= Real_sum_final_13  [34:3]  ;
        hh_out_matrix_31_imag   <= -imag_sum_final_13 [34:3]  ;
        hh_out_matrix_32_real   <= Real_sum_final_23  [34:3]  ;
        hh_out_matrix_32_imag   <= -imag_sum_final_23 [34:3]  ;  
        hh_out_matrix_33_real   <= Real_sum_final_33  [34:3] + {noise_data_reg[PIPE_DEPTH - 2 ]}  ;
        hh_out_matrix_33_imag   <= 32'd0                ;  
    
    end 
end 
always_comb begin 
   if(num_layers == 2)begin 
    assign   hh_data = {768'd0,hh_out_matrix_11_imag,hh_out_matrix_11_real,hh_out_matrix_10_imag,hh_out_matrix_10_real  ,
                    hh_out_matrix_01_imag,hh_out_matrix_01_real,hh_out_matrix_00_imag,hh_out_matrix_00_real}   ; 
   end 
    else if(num_layers == 4)begin 
        hh_data = {            
                    hh_out_matrix_33_imag ,hh_out_matrix_33_real, hh_out_matrix_32_imag, hh_out_matrix_32_real ,
                    hh_out_matrix_31_imag ,hh_out_matrix_31_real, hh_out_matrix_30_imag, hh_out_matrix_30_real ,
                    hh_out_matrix_23_imag ,hh_out_matrix_23_real, hh_out_matrix_22_imag, hh_out_matrix_22_real ,
                    hh_out_matrix_21_imag ,hh_out_matrix_21_real, hh_out_matrix_20_imag, hh_out_matrix_20_real ,
                    hh_out_matrix_13_imag ,hh_out_matrix_13_real, hh_out_matrix_12_imag, hh_out_matrix_12_real ,
                    hh_out_matrix_11_imag ,hh_out_matrix_11_real, hh_out_matrix_10_imag, hh_out_matrix_10_real ,
                    hh_out_matrix_03_imag ,hh_out_matrix_03_real, hh_out_matrix_02_imag, hh_out_matrix_02_real ,
                    hh_out_matrix_01_imag ,hh_out_matrix_01_real, hh_out_matrix_00_imag, hh_out_matrix_00_real 
                    }   ;                                                                              
    end 
    else begin 
       hh_data = {992'd0,hh_out_matrix_00_real} ;
    end 
end 


always_ff@(posedge clk)begin 
     if(!reset_n)begin 
         noise_data_reg[0] <= 0 ; 
         s_valid_reg[0]   <= 0 ;
    end  
    else begin
     noise_data_reg[0] <= noise_data ; 
     s_valid_reg[0]    <=  s_valid   ; 
    end 

    if(!reset_n)begin 
        for(i = 0 ; i< 11 ; i++) begin 
            noise_data_reg[i+1] <= 0 ; 
            s_valid_reg[i+1] <= 0 ;
        end 
    end 
    else begin
         for(i = 0 ; i< 11 ; i++) begin 
        noise_data_reg[i+1] <= noise_data_reg[i] ; 
        s_valid_reg[i+1]   <= s_valid_reg[i] ;
         end 
    end 
end 
integer l ; 

// output last 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        hh_last_reg[0] <= 0; 
    end 
    else begin 
       hh_last_reg[0] <= s_last && noise_last; 
    end
     if(!reset_n)begin 
        for(l=0;l<11;l++)begin 
            hh_last_reg[l+1] <= 0 ; 
        end 
     end 
    else begin
        for(l=0;l<11;l++)begin 
            hh_last_reg[l+1] <= hh_last_reg[l]; 
        end 
    end 
end 
   
assign hh_valid = s_valid_reg[PIPE_DEPTH -1 ] ; 
assign hh_last = hh_last_reg[11]; 

endmodule 


