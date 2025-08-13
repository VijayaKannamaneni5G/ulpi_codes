`timescale 1ns/1ps 

module wn_gen_hx #(
    parameter int DW_DMRS = 2 ,
    parameter int DW_REAL = 16,
    parameter int DW_IN = DW_REAL * 2 
) 
(
    input clk,
    input reset_n,
    // 2 bit dmrs data 
    input [DW_DMRS -1:0] dmrs_tdata, 
    input dmrs_tvalid, 
    input dmrs_tlast ,
    output dmrs_tready, 
    // input tone averaged data 
    // 32 bit even in LSB  and 32 odd in MSB 
    input [DW_IN - 1:0] h_tdata,
    input h_tvalid,
    input h_tlast ,
    output h_tready, 
    // output 64 bit data 
    // 32 bit even in LSB and 32 odd in MSB 

    output [DW_IN -1:0]hx_tdata, 
    output hx_tvalid, 
    output hx_tlast, 
    input hx_tready 
);

logic [DW_IN - 1:0] h_tdata_i;
logic [DW_IN - 1:0] h_tdata_reg ;
logic h_tvalid_i  ;
logic h_tready_i; 

logic [DW_DMRS - 1:0] dmrs_tdata_i;
logic dmrs_tvalid_i;
logic dmrs_tlast_i;
logic dmrs_tready_i;

logic [DW_IN - 1:0] hx_tdata_i;
reg hx_tvalid_i ;
logic hx_tlast_i;
logic hx_tready_i;
logic hx_tvalid_i_1,hx_tvalid_i_2 ; 


skidbuffer #(
    .DW(DW_DMRS + 1)
) inst_dmrs (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(dmrs_tvalid),
    .input_tready(dmrs_tready),
    .input_tdata({dmrs_tdata, dmrs_tlast}),
    .output_tvalid(dmrs_tvalid_i),
    .output_tready(dmrs_tready_i),
    .output_tdata({dmrs_tdata_i, dmrs_tlast_i})
);

skidbuffer #(
    .DW(DW_IN)
) inst_data (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(h_tvalid),
    .input_tready(h_tready),
    .input_tdata(h_tdata),
    .output_tvalid(h_tvalid_i),
    .output_tready(h_tready_i),
    .output_tdata(h_tdata_i)
);

skidbuffer #(
    .DW(DW_IN + 1)
) inst_out (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(hx_tvalid_i),
    .input_tready(hx_tready_i),
    .input_tdata({hx_tdata_i, hx_tlast_i}),
    .output_tvalid(hx_tvalid),
    .output_tready(hx_tready),
    .output_tdata({hx_tdata, hx_tlast})
);
logic [2:0] counter ; 
// input extraction 
logic signed [DW_REAL - 1:0] in_real,real_1,real_2,imag_1,imag_2;
logic signed [DW_REAL - 1:0] in_imag;

always_comb begin 
if(!reset_n) begin 
    in_real = 0 ; 
    in_imag = 0 ; 
end 
else if(h_tvalid_i && h_tready_i)begin 
    in_real = h_tdata_i[DW_REAL -1 : 0 ] ; 
    in_imag = h_tdata_i[DW_IN -1 : DW_REAL] ; 
end 
else begin 
    in_real = 0 ; 
    in_imag = 0 ; 
end 
end

always_comb begin 
    if(!reset_n)begin 
        h_tready_i = 0;
        dmrs_tready_i = 0;
    end    
   else begin
        h_tready_i =  hx_tready_i ||!hx_tvalid_i ;
        dmrs_tready_i = hx_tready_i ||!hx_tvalid_i; 
    end

end 

//assign hx_tvalid_i = dmrs_tvalid_i ; 

logic signed [DW_REAL - 1:0] out_real ; 
logic signed [DW_REAL - 1 :0] out_imag;

logic signed [DW_REAL - 1:0] out_real_rounded;
logic signed [DW_REAL - 1:0] out_imag_rounded;
logic valid,last ; 

// output extraction 

always_ff@(posedge clk)begin 
    if(!reset_n) begin 
        real_1 <= 0 ; 
        imag_1<= 0 ; 
        real_2 <= 0 ; 
        imag_2 <= 0 ;
        valid <=  0 ; 
        last <= 0 ; 
    end 
    else if(dmrs_tready_i) begin 
         case(dmrs_tdata_i ) 
            2'b00 : begin 
               real_1 <=   in_real ; 
               real_2 <=   -in_imag ;
               imag_1 <= in_real ; 
               imag_2 <= in_imag ; 
               valid <= dmrs_tvalid_i ; 
               last  <= dmrs_tlast_i  ; 
            end 
            2'b01 : begin 
                real_1 <= -in_real  ; 
                real_2 <= -in_imag ; 
                imag_1 <= in_real ; 
                imag_2 <= -in_imag ;
                valid <= dmrs_tvalid_i ; 
                last  <= dmrs_tlast_i  ; 
            end 
           2'b10 : begin 
               real_1 <= in_real  ; 
               real_2 <= in_imag ; 
               imag_1 <= -in_real ; 
               imag_2 <=  in_imag ;   
               valid <= dmrs_tvalid_i ; 
               last  <= dmrs_tlast_i  ;     
            end 
           2'b11  : begin 
               real_1 <= -in_real  ; 
               real_2 <= in_imag ; 
               imag_1 <= -in_real ; 
               imag_2 <= -in_imag ;   
               valid <= dmrs_tvalid_i ; 
               last  <= dmrs_tlast_i  ;    
           end 
           default : begin 
               real_1 <=   in_real ; 
               real_2 <=   -in_imag ;
               imag_1 <= in_real ; 
               imag_2 <= in_imag ; 
               valid <= dmrs_tvalid_i ; 
               last  <= dmrs_tlast_i  ; 
           end
        endcase
        end
    end 
          
assign out_real = real_1 + real_2 ; 
assign out_imag = imag_1 + imag_2 ; 
assign hx_tdata_i = {out_imag,out_real};
assign hx_tvalid_i = valid ; 
assign hx_tlast_i = last ; 


endmodule 



