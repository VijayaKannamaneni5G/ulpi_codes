module mul_dsp_16 (
    input clk,
    input reset_n, 
    input [15:0] a_real ,
    input [15:0] a_imag ,
    input [15:0] b_real ,
    input [15:0] b_imag ,
    output [65:0] res_mul 
) ; 


(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic signed [15:0] a_real_reg ,a_imag_reg,b_real_reg,b_imag_reg ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic signed [32:0] ab_real_mul_0,ab_real_mul_1 ,real_sum ,real_sum_reg_1,real_sum_reg_2; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic signed [32:0] ab_imag_mul_0,ab_imag_mul_1 ,imag_sum ,imag_sum_reg_1,imag_sum_reg_2; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)logic signed [32:0] real_sum_reg,imag_sum_reg ; 

always@(posedge clk)begin 
    if(!reset_n)begin 
        a_real_reg <= 0 ;
        a_imag_reg <= 0 ; 
        b_real_reg <= 0 ; 
        b_imag_reg <= 0 ;  
    end 
    else begin 
         a_real_reg <= a_real ; 
         a_imag_reg <= a_imag ; 
         b_real_reg <= b_real ; 
         b_imag_reg <= b_imag ; 
    end 
end 

always@(posedge clk)begin 
    if(!reset_n)begin 
        real_sum_reg   <= 0 ; 
        imag_sum_reg   <= 0 ; 
        real_sum_reg_1 <= 0 ; 
        imag_sum_reg_1 <= 0 ; 
        real_sum_reg_2 <= 0 ; 
        imag_sum_reg_2 <= 0 ;      
    end 
    else begin 
         real_sum_reg    <= real_sum  ; 
         imag_sum_reg    <= imag_sum  ; 
         real_sum_reg_1  <= real_sum_reg ; 
         imag_sum_reg_1  <= imag_sum_reg ; 
         real_sum_reg_2  <= real_sum_reg_1 ; 
         imag_sum_reg_2  <= imag_sum_reg_1 ; 
    end 
end 



always@(posedge clk)begin 
    if(!reset_n)begin 
        ab_real_mul_0 <= 0;
        ab_imag_mul_0 <= 0 ; 
        real_sum <= 0 ; 
        imag_sum <= 0 ; 
    end 
    else begin 
        ab_real_mul_0 <= a_real_reg * b_real_reg - a_imag_reg * b_imag_reg ;   
        ab_imag_mul_0 <= a_real_reg * b_imag_reg + a_imag_reg * b_real_reg ;  
        imag_sum <= ab_imag_mul_0 ; 
        real_sum <= ab_real_mul_0 ;
    end 
end 


assign res_mul = {imag_sum_reg_2,real_sum_reg_2} ;



endmodule 
