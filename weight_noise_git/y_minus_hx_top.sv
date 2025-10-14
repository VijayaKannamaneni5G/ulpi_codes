module y_minus_hx_top 
    #(
       
        parameter DW_DMRS = 2 ,
        parameter DW_REAL = 16 ,
        parameter DW_IN = DW_REAL * 2 ,
        parameter DATA_WIDTH = 32,
        parameter AXB_IN_REAL = 16,
         parameter C_OUT_REAL = 24,
         parameter C_OUT_WIDTH = 48
    )

(
    input clk,
    input reset_n,
    
    input  logic [DW_DMRS -1 :0]  dmrs_data,
    input  logic                  dmrs_valid,
    input  logic                  dmrs_last,
    output logic                  dmrs_ready,

    input  logic [DATA_WIDTH -1 :0] rx_dmrs_data,
    input  logic                    rx_dmrs_valid,
    input  logic                    rx_dmrs_last,
    output logic                    rx_dmrs_ready,

    input  logic [DW_IN - 1:0]    h_tdata,
    input  logic                  h_tvalid,
    input  logic                  h_tlast ,
    output logic                  h_tready, 

    input  logic  [DW_IN - 1:0] phasor_tdata,
    input  logic                phasor_tvalid,
    input  logic                phasor_tlast ,
    output logic                phasor_tready, 
 
    output logic [C_OUT_WIDTH -1 : 0] c_minus_ab_data,
    output logic                     c_minus_ab_valid,
    input  logic                     c_minus_ab_ready,
    output logic                     c_minus_ab_last

) ; 

logic [C_OUT_WIDTH -1 : 0] c_minus_ab_data_i ; 
 logic c_minus_ab_valid_i ; 
 logic c_minus_ab_ready_i ; 
 logic c_minus_ab_last_i ; 
 
// skidbuffer #(
//     .DW(DATA_WIDTH+ 1)
// ) inst_c_ab
// (
//     .clock(clk),
//     .reset(~reset_n),
//     .input_tvalid(c_minus_ab_valid_i),
//     .input_tready(c_minus_ab_ready_i),
//     .input_tdata({c_minus_ab_data_i,c_minus_ab_last_i}),
//     .output_tvalid(c_minus_ab_valid),
//     .output_tready(c_minus_ab_ready),
//     .output_tdata({c_minus_ab_data, c_minus_ab_last})
// );



logic [DW_IN - 1:0] hx_tdata_i;
logic  hx_tvalid_i ;
logic hx_tlast_i;
logic hx_tready_i;

logic [DATA_WIDTH*2 -1 :0] ab_data_i ; 
logic ab_valid_i ; 
logic ab_ready_i ; 
logic ab_last_i ; 
logic rx_dmrs_ready_1 ,phasor_tready_1; 

 assign    rx_dmrs_ready=  rx_dmrs_ready_1 ; 
 assign    phasor_tready = phasor_tready_1 ;

wn_gen_hx #(
    .DW_DMRS(DW_DMRS),
    .DW_REAL(DW_REAL),
    .DW_IN(DW_IN)
) gen_hx 
(
    .clk(clk),
    .reset_n(reset_n),
    .dmrs_tdata(dmrs_data),
    .dmrs_tvalid(dmrs_valid),
    .dmrs_tlast(dmrs_last),
    .dmrs_tready(dmrs_ready),
    .h_tdata(h_tdata),
    .h_tvalid(h_tvalid),
    .h_tlast(h_tlast),
    .h_tready(h_tready),
    .hx_tdata(hx_tdata_i),
    .hx_tvalid(hx_tvalid_i),
    .hx_tlast(hx_tlast_i),
    .hx_tready(hx_tready_i) ); 


axb_mul #(
   . DATA_WIDTH ( DW_IN),
   . IN_REAL (AXB_IN_REAL )
)ab_mul
( 
        .clk(clk),
    .reset_n(reset_n),
   .a_data(hx_tdata_i) ,
   .a_valid(hx_tvalid_i),
   .a_ready(hx_tready_i) ,
   .a_last(hx_tlast_i),
   .b_data(phasor_tdata),
   .b_valid(phasor_tvalid),
   .b_ready(phasor_tready_1),
   .b_last(phasor_tlast),
   .mul_data( ab_data_i),
   .mul_valid(ab_valid_i ),
   .mul_ready(ab_ready_i ),
   .mul_last(ab_last_i )

) ; 

c_minus_ab #(
    .DATA_WIDTH(DATA_WIDTH),
    .IN_REAL(DW_REAL),
    .OUT_WIDTH(C_OUT_WIDTH),
    .OUT_REAL(C_OUT_REAL)
) c_minus_ab
(
    .clk(clk),
    .reset_n(reset_n),
    .c_data(rx_dmrs_data),
    .c_valid(rx_dmrs_valid),
    .c_ready(rx_dmrs_ready_1),
    .c_last(rx_dmrs_last),
    .ab_data(ab_data_i),
    .ab_valid(ab_valid_i),
    .ab_ready(ab_ready_i),
    .ab_last(ab_last_i),
    .c_minus_ab_data(c_minus_ab_data),
    .c_minus_ab_valid(c_minus_ab_valid),
    .c_minus_ab_ready(c_minus_ab_ready),
    .c_minus_ab_last(c_minus_ab_last)
) ; 

endmodule