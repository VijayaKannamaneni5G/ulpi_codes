module c_minus_ab #(
    parameter DATA_WIDTH = 32 ,
    parameter IN_REAL = 16

)
( 
    input clk,
    input reset_n,

    input  logic [DATA_WIDTH -1 : 0] c_data,
    input  logic c_valid ,
    output logic c_ready,
    input logic c_last,

    input logic [DATA_WIDTH*2 -1 : 0] ab_data,
    input logic ab_valid ,
    output logic ab_ready,
    input logic ab_last,

    output logic [DATA_WIDTH -1 : 0] c_minus_ab_data,
    output  logic c_minus_ab_valid,
    input  logic c_minus_ab_ready,
    output c_minus_ab_last

) ; 

 logic [DATA_WIDTH -1 : 0] c_data_i ; 
 logic c_valid_i ; 
 logic c_ready_i ; 
 logic c_last_i ;

 logic [DATA_WIDTH*2 -1 : 0] ab_data_i ; 
 logic ab_valid_i ; 
 logic ab_ready_i ; 
 logic ab_last_i ; 

 logic [DATA_WIDTH -1 : 0] c_minus_ab_data_i ; 
 logic c_minus_ab_valid_i ; 
 logic c_minus_ab_ready_i ; 
 logic c_minus_ab_last_i ; 

 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed  [DATA_WIDTH -1 :0 ] c_real ,c_imag ; 
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed  [DATA_WIDTH -1 :0] ab_real,ab_imag ; 
logic c_valid_1 ,ab_valid_1 ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DATA_WIDTH  :0 ] res_imag,res_real ;
 (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic res_valid ,res_last,c_last_reg,ab_last_reg; 

assign c_ready_i = (!c_minus_ab_valid_i || c_minus_ab_ready_i)  ;
assign ab_ready_i = (!c_minus_ab_valid_i || c_minus_ab_ready_i ) ;

skidbuffer #(
    .DW(DATA_WIDTH + 1)
) inst_c (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(c_valid),
    .input_tready(c_ready),
    .input_tdata({c_data, c_last}),
    .output_tvalid(c_valid_i),
    .output_tready(c_ready_i),
    .output_tdata({c_data_i,c_last_i})
);

skidbuffer #(
    .DW(DATA_WIDTH*2 + 1 )
) inst_ab (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(ab_valid),
    .input_tready(ab_ready),
    .input_tdata({ab_data,ab_last}),
    .output_tvalid(ab_valid_i),
    .output_tready(ab_ready_i),
    .output_tdata({ab_data_i,ab_last_i})
);

skidbuffer #(
    .DW(DATA_WIDTH+ 1)
) inst_c_ab
(
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(c_minus_ab_valid_i),
    .input_tready(c_minus_ab_ready_i),
    .input_tdata({c_minus_ab_data_i,c_minus_ab_last_i}),
    .output_tvalid(c_minus_ab_valid),
    .output_tready(c_minus_ab_ready),
    .output_tdata({c_minus_ab_data, c_minus_ab_last})
);

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        c_real <= 0 ; 
        c_imag <= 0 ; 
        c_valid_1 <= 0 ;  
        c_last_reg <= 0; 
    end 
    else if(c_ready_i && c_valid_i)begin 
            c_real <= {c_data_i[IN_REAL -1],c_data_i[IN_REAL -1 :0 ],15'd0} ; 
            c_imag <= {c_data_i[DATA_WIDTH -1 ], c_data_i[DATA_WIDTH -1 : IN_REAL ],15'd0} ; 
            c_valid_1 <= c_valid_i ; 
            c_last_reg <= c_last_i ; 
         
    end 
    else if(c_valid_1 && c_ready_i)begin 
        c_last_reg <=0; 
        c_valid_1 <= 0 ; 
    end 

end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        ab_real <= 0 ; 
        ab_imag <= 0 ; 
        ab_last_reg <= 0 ; 
        ab_valid_1 <= 0 ; 
    end 
    else if(ab_ready_i && ab_valid_i)begin 
            ab_real <= ab_data_i[31 :0 ]; 
            ab_imag <= ab_data_i[DATA_WIDTH*2 -1 : IN_REAL*2 ] ; 
            ab_valid_1 <= ab_valid_i ; 
            ab_last_reg <= ab_last_i  ; 
         
    end 
    else if(ab_valid_1 && ab_ready_i)begin 
            ab_valid_1 <= 0 ; 
            ab_last_reg <= 0 ; 

    end 
end 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        res_real <= 0 ; 
        res_imag <= 0 ; 
        res_last <= 0 ; 
        res_valid <= 0 ; 
    end 
    else if(c_ready_i && ab_ready_i) begin
        res_real <=  (c_real - ab_real)  ; 
        res_imag <=  (c_imag  - ab_imag ) ;  
        res_valid <= ab_valid_1 && c_valid_1 ; 
        res_last <= ab_last_reg && c_last_reg ; 
    end 
end 


assign c_minus_ab_last_i = res_last ; 
assign c_minus_ab_valid_i = res_valid ; 
assign c_minus_ab_data_i = {(res_imag[DATA_WIDTH -1 -: IN_REAL ]) ,(res_real[DATA_WIDTH - 1 -: IN_REAL] ) } ; 
endmodule 