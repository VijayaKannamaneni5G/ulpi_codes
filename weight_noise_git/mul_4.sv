module mul_4
#(parameter int WIDTH_1 = 32,
 parameter int WIDTH_2 = 32
  )
(
input clk,
input reset_n,
input logic  [WIDTH_1 - 1 :0] a,
input logic [WIDTH_2- 1 :0]  b ,
output logic  [WIDTH_1 + WIDTH_2 - 1  :0] c ) ; 

(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0] a_d ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0] b_d ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_msb ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb_1 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_msb_1 ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb_2 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_msb_2 ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb_3 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_msb_3 ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb_4 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_msb_4 ;

(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_lsb ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_msb ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_lsb_1 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_msb_1 ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_lsb_2 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_msb_2 ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_lsb_3 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_msb_3 ;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_lsb_4 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] b_reg_msb_4 ;

(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_1     ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_1_1   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_1_2   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_2     ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_2_1   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [47:0]mul_2_2   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [47:0]sum_1     ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_3     ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_3_1   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [47:0]mul_3_2   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_4     ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [31:0]mul_4_1   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [63:0]mul_4_2   ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [63:0]sum_2     ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [65:0]sum_final,sum_final_1,sum_final_2,sum_final_3 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [65:0]out       ; 



 logic a_msb_sign,a_msb_sign_1[11] ; 
 logic b_msb_sign ,b_msb_sign_1[11]; 


 
 assign a_d   =  a ; 
 assign b_d   =  b ; 
//  assign a_msb_sign = a[31] ; 
//  assign b_msb_sign = b[31] ; 
 assign a_reg_lsb  = a_d[15:0] ;
 assign a_reg_msb =  a_d[31:16] ;  
 assign b_reg_lsb  = b_d[15:0] ;
 assign b_reg_msb =  b_d[31:16] ;  


always_ff@(posedge clk)begin 
   if(!reset_n)begin 
      mul_1 <= 0 ; 
      mul_2 <= 0 ; 
      mul_3 <= 0 ;
      mul_4 <= 0 ; 
   end 
   else begin 
      mul_1 <= a_reg_lsb * b_reg_lsb; 
      mul_2 <= a_reg_lsb * b_reg_msb; 
      mul_3 <= a_reg_msb * b_reg_lsb ;
      mul_4 <= a_reg_msb * b_reg_msb; 
   end 
end 

always_ff@(posedge clk)begin 
 if(!reset_n) begin    
     mul_2_2    <= 0 ; 
     sum_1      <= 0 ; 
     mul_3_2    <= 0 ; 
     mul_4_2    <= 0 ; 
     sum_2      <= 0 ; 
     sum_final  <= 0 ; 

 end 
    else begin 
         mul_2_2     <= mul_2 << 16 ; 
         sum_1       <= mul_1 + mul_2 ; 
         mul_3_2     <= mul_3 << 16 ; 
         mul_4_2     <= mul_4 << 32; 
         sum_2       <= mul_3_2 + mul_4_2 ; 
         sum_final   <= sum_1 + sum_2 ;         
     end 
end 

always_ff@(posedge clk)begin 
   if(!reset_n)begin 
      sum_final_1 <= 0 ; 
      sum_final_2 <= 0 ; 
      sum_final_3 <= 0 ; 
      out         <= 0 ; 
   end 
   else begin 
      sum_final_1 <= sum_final   ; 
      sum_final_2 <= sum_final_1 ; 
      sum_final_3 <= sum_final_2 ; 
      out         <= sum_final_3 ; 
   end 
end
integer i ; 
always_ff@(posedge clk) begin 
for(i = 0 ; i < 7 ;i++) begin 
   if( i == 0 )begin 
         a_msb_sign_1[0] <= a[31] ; 
         b_msb_sign_1[0] <= b[31] ; 
   end 
   else begin 
   	a_msb_sign_1[i+1]  <=a_msb_sign_1[i] ; 
	  b_msb_sign_1[i+1] <= b_msb_sign_1[i]  ; 
   end 
end   
end 

always_ff@(posedge clk) begin 

end 
assign c = out ; //!(a_msb_sign_1[10] ^ b_msb_sign_1[10]) ? out : ~out + 1 ;

endmodule