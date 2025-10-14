module mul_1
(
input clk,
input reset_n,
input logic signed [31:0] a,
input logic signed [19:0] b ,
output logic signed  [52:0] c ) ; 

(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [51:0] c_1,c_2,c_3 ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [31:0] a_1,a_2,a_3,a_4,a_d ; 

 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [19:0] b_1,b_2,b_3,b_4,b_d ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_msb ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [15:0] a_reg_lsb_1 ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [15:0] a_reg_msb_1 ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [15:0] a_reg_lsb_2 ; 
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic  [15:0] a_reg_msb_2 ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [15:0] a_reg_lsb_3 ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [15:0] a_reg_msb_3 ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [15:0] a_reg_lsb_4 ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [15:0] a_reg_msb_4;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic  [35:0] lsb_mul ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [35:0] lsb_mul_1 ; 
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [35:0] lsb_mul_2,lsb_mul_3 ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic  [35:0] msb_mul ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [35:0] msb_mul_d ;
  (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic [35:0] msb_mul_d_1 ;

(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [51:0] msb_mul_1;
(* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *)  logic [51:0] out_1 ; 


logic a_msb_sign,a_msb_sign_1[11] ; 
logic b_msb_sign ,b_msb_sign_1[11]; 


 assign a_d = a[31] ? ~a + 1 : a ; 
 assign b_d   = b[19] ? ~b + 1 : b ; 
//   assign  a_msb_sign = a[31] ; 
//  assign  b_msb_sign = b[19] ; 
assign a_reg_lsb  = a_d[15:0] ;
assign a_reg_msb =  a_d[31:16] ;  

always_ff@(posedge clk)begin 
 if(!reset_n) begin    
    a_reg_lsb_2 <= 0 ; 
    a_reg_lsb_1 <= 0 ;
    a_reg_msb_1 <= 0 ; 
    a_reg_msb_2 <= 0 ; 
    a_reg_lsb_3 <= 0 ;
    a_reg_msb_3 <= 0 ; 
     a_reg_lsb_4 <= 0 ; 
     a_reg_msb_4 <= 0 ; 
    lsb_mul <= 0 ; 
    msb_mul <= 0 ; 
     lsb_mul_1 <= 0; 
     lsb_mul_2 <= 0; 
    msb_mul_d <= 0 ; 
     msb_mul_d_1  <= 0 ; 
    msb_mul_1 <= 0 ; 
    out_1 <= 0 ; 
    b_1 <= 0 ; 
    b_2 <= 0 ; 
    b_3 <= 0 ; 
     b_4 <=0 ; 
     
    c_1 <= 0 ;
    c_2 <= 0 ;
 end 
    else begin 
         a_reg_lsb_1 <= a_reg_lsb ; 
         a_reg_lsb_2 <= a_reg_lsb_1 ; 
         a_reg_lsb_3 <= a_reg_lsb_2 ; 
         a_reg_lsb_4 <= a_reg_lsb_3 ; 
         a_reg_msb_1 <= a_reg_msb ; 
         a_reg_msb_2 <= a_reg_msb_1 ; 
         a_reg_msb_3 <= a_reg_msb_2 ;    
         a_reg_msb_4 <= a_reg_msb_3 ; 
         b_1 <= b_d ;
         b_2 <= b_1 ; 
         b_3 <= b_2 ; 
         b_4 <= b_3 ; 
         lsb_mul <= a_reg_lsb_4 * b_4 ; 
         lsb_mul_1 <= lsb_mul ; 
         lsb_mul_2 <= lsb_mul_1 ; 
         lsb_mul_3 <= lsb_mul_2 ; 
         msb_mul <= a_reg_msb_4 * b_4; 
         msb_mul_d <= msb_mul ; 
         msb_mul_d_1 <= msb_mul_d ; 
         msb_mul_1 <= msb_mul_d_1 <<< 16 ; 
         out_1 <= lsb_mul_3 + msb_mul_1 ; 
         c_1 <= out_1 ;
         c_2 <= c_1 ;    
     end 
end 

integer i ; 
always_ff@(posedge clk) begin 

      if(!reset_n)begin 
         a_msb_sign_1[0] <= 0  ; 
         b_msb_sign_1[0] <= 0  ; 
    end 
    else begin 
        a_msb_sign_1[0] <= a[31] ; 
        b_msb_sign_1[0] <= b[19] ;   
    end 
    if(!reset_n)begin 
        for(i = 0 ; i < 10 ;i++) begin 
	      a_msb_sign_1[i+1] <= 0 ; 
	      b_msb_sign_1[i+1] <= 0 ;  
        end 
    end 
    else begin 
       for(i = 0 ; i < 10 ;i++) begin 
	     a_msb_sign_1[i+1]  <=a_msb_sign_1[i] ; 
	     b_msb_sign_1[i+1] <= b_msb_sign_1[i]  ; 
       end 
   end    
end 
   

// always_ff@(posedge clk) begin 
  
// end 
assign c = (a_msb_sign_1[10] ^ b_msb_sign_1[10]) ? ~c_2 + 1  : c_2 ; 

endmodule
