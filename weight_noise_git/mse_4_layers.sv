module mse_4_layers
#(             parameter MAX_LAYERS = 2,
               parameter NRX = 8 ,
               parameter DW_H_REAL = 16,
               parameter DW_H = DW_H_REAL * 2,
               parameter DW_NOISE =32,
               parameter  DW_IN_WIDTH = DW_H * MAX_LAYERS *  NRX ,
               parameter  DW_OUT_WIDTH = DW_H_REAL * MAX_LAYERS * MAX_LAYERS* MAX_LAYERS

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
    input  logic                   noise_last,
  
    output logic  [DW_OUT_WIDTH- 1 :0]  hh_data, 
    output logic                        hh_valid,
    output logic                        hh_last
) ;

  localparam  PIPE_DEPTH = 12 ;
  logic s_valid_reg[PIPE_DEPTH] ; 
  logic [DW_NOISE - 1 :0] noise_data_reg[PIPE_DEPTH] ; 
  logic noise_valid_reg[PIPE_DEPTH] ;

  logic [7:0][31:0] mse;

  assign mse = hh_data;

//  R00 registers 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL-1:0] H_real [0:NRX-1][0:MAX_LAYERS-1];
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL-1:0] H_imag [0:NRX-1][0:MAX_LAYERS-1];
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_sum_00[NRX]   ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_sum_00[NRX]   ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0] Real_sum_00[4]     ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_00_reg[2] ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_final_00  ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_00[NRX]   ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_mul_00[NRX]   ;
 // R11 registers 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_sum_11[NRX]   ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_sum_11[NRX]   ; // not needed 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0] Real_sum_11[4]     ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_11_reg[2] ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 +1 :0] Real_sum_final_11  ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_11[NRX] ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0] H_imag_mul_11[NRX] ;
// R01 registers
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_real_sum_01[NRX]       ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 : 0] H_imag_sum_01[NRX]       ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_01[4]       ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_01_reg[2]   ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] Real_sum_final_01    ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_01[4]       ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_01_reg[2]   ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL *2 + 1 : 0] imag_sum_final_01    ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_real_mul_01[NRX] ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H_REAL * 2 :0]H_imag_mul_01[NRX] ;

   //output registers   
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H + 4 : 0] hh_out_matrix_00_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_00_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H +3 : 0] hh_out_matrix_01_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H +3 : 0] hh_out_matrix_01_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H +3 : 0] hh_out_matrix_10_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H +3 : 0] hh_out_matrix_10_imag    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H + 4 : 0] hh_out_matrix_11_real    ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [DW_H -1 : 0] hh_out_matrix_11_imag    ; 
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
   
// always_ff@(posedge clk)begin 










// end 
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

integer j ; 
//R11
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(j = 0 ; j < 8 ; j++)begin 
                H_real_sum_11[j]   <= 0 ; 
                H_imag_sum_11[j]   <= 0 ;       
            end 
    end 
    else begin 
        for( j = 0 ; j < 8 ; j++)begin                        
          H_real_sum_11[j]      <= H_real_mul_11[j] ; 
          H_imag_sum_11[j]      <= H_imag_mul_11[i]             ; 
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
integer k ; 
// R01 
always_ff@(posedge clk)begin 
    if(!reset_n)begin 
            for(k = 0 ; k < 8 ; k++)begin 
                H_real_sum_01[k]      <= 0 ; 
                H_imag_sum_01[k]      <= 0 ; 
            end 
    end 
    else begin 
        for( k = 0 ; k < 8 ; k++)begin                                  
                H_real_sum_01[k]           <=  H_real_mul_01[k] ;
                H_imag_sum_01[k]           <=  H_imag_mul_01[k] ;            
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
    end
    else begin 
         hh_out_matrix_00_real   <= {Real_sum_final_00,2'b00} + {noise_data_reg[PIPE_DEPTH - 2 ]}  ;
         hh_out_matrix_00_imag   <= 32'd0               ; 
         hh_out_matrix_01_real   <= Real_sum_final_01    ;
         hh_out_matrix_01_imag   <= imag_sum_final_01    ;  
         hh_out_matrix_10_real   <= Real_sum_final_01    ;
         hh_out_matrix_10_imag   <= -imag_sum_final_01   ; 
         hh_out_matrix_11_real   <= {Real_sum_final_11,2'b00}  + {noise_data_reg[PIPE_DEPTH - 2 ]}  ;
         hh_out_matrix_11_imag   <= 32'd0               ;  
    
    end 
end 

assign   hh_data = (num_layers == 2 )? {hh_out_matrix_11_imag,hh_out_matrix_11_real[36:5],-hh_out_matrix_10_imag[34:3],hh_out_matrix_10_real[34:3] ,
                        -hh_out_matrix_01_imag[34:3],hh_out_matrix_01_real[34:3],hh_out_matrix_00_imag,hh_out_matrix_00_real[36:5]} :{224'd0,{hh_out_matrix_00_real[36:5]}} ; 
   



// always_ff@(posedge clk)begin 
    
// end 
integer c ; 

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
        for(c = 0 ; c< 11 ; c++) begin 
            noise_data_reg[c+1] <= 0 ; 
            s_valid_reg[c+1] <= 0 ;
        end 
    end 
    else begin
         for(c = 0 ; c< 11 ; c++) begin 
        noise_data_reg[c+1] <= noise_data_reg[c] ; 
        s_valid_reg[c+1]   <= s_valid_reg[c] ;
         end 
    end 
end 

assign hh_valid = s_valid_reg[PIPE_DEPTH -1 ] ; 
assign hh_last = hh_last_reg[11]; 

endmodule 


