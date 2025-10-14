module abs_sq_top #(
  parameter DW_DMRS = 2 ,
  parameter DW_REAL = 16 ,
  parameter DW_IN = DW_REAL * 2 ,
  parameter DATA_WIDTH = 32,
  parameter AXB_IN_REAL = 16,
  parameter A_SQ_OUT_WIDTH = 27,
  parameter C_OUT_REAL = 24,
  parameter C_OUT_WIDTH = 48

)
(
    input clk,
    input reset_n,
    
    input [DW_DMRS -1 :0]  dmrs_data,
    input                  dmrs_valid,
    input                  dmrs_last,
    output                 dmrs_ready,

    input [DATA_WIDTH -1 :0] rx_dmrs_data,
    input  rx_dmrs_valid,
    input  rx_dmrs_last,
    output rx_dmrs_ready,

    input [DW_IN - 1:0] h_tdata,
    input h_tvalid,
    input h_tlast ,
    output h_tready, 

    input  logic  [DW_IN - 1:0] phasor_tdata,
    input  logic                phasor_tvalid,
    input  logic                phasor_tlast ,
    output logic                phasor_tready, 

  output logic [A_SQ_OUT_WIDTH -1 :0] mul_data,
  output logic mul_valid,
  input  logic mul_ready,
  output logic mul_last

) ; 

 logic [C_OUT_WIDTH -1 : 0] c_minus_ab_data ; 
 logic c_minus_ab_valid ; 
 logic c_minus_ab_ready ; 
 logic c_minus_ab_last  ; 
 
   y_minus_hx_top #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
     // . AXB_IN_A (AXB_IN_A),
      . AXB_IN_REAL(AXB_IN_REAL),
      //. AXB_IN_B (AXB_IN_B),
      .C_OUT_WIDTH(C_OUT_WIDTH),
      .C_OUT_REAL(C_OUT_REAL)
    ) y_minus_hx(
        .clk(clk),
        .reset_n(reset_n),
        .dmrs_data(dmrs_data),
       .dmrs_valid(dmrs_valid),
       .dmrs_last(dmrs_last),
       .dmrs_ready(dmrs_ready),
       .rx_dmrs_data(rx_dmrs_data),
       .rx_dmrs_valid(rx_dmrs_valid),
       .rx_dmrs_last(rx_dmrs_last),
       .rx_dmrs_ready(rx_dmrs_ready),
       .h_tdata(h_tdata),
       .h_tvalid(h_tvalid),
       .h_tlast(h_tlast),
       .h_tready(h_tready),
       .phasor_tdata(phasor_tdata),
       .phasor_tvalid(phasor_tvalid),
       .phasor_tlast(phasor_tlast) ,
       .phasor_tready(phasor_tready), 
       .c_minus_ab_data(c_minus_ab_data),
       .c_minus_ab_valid(c_minus_ab_valid),
       .c_minus_ab_ready(c_minus_ab_ready),
       .c_minus_ab_last(c_minus_ab_last)
    ) ;
  
     a_sq #(.DATA_WIDTH(C_OUT_WIDTH),
             .IN_REAL(C_OUT_REAL),
             .OUT_DATA_WIDTH(A_SQ_OUT_WIDTH))
        a_sq     (
                .clk(clk),
                .reset_n(reset_n),
                .a_data(c_minus_ab_data),
                .a_valid(c_minus_ab_valid),
                .a_ready(c_minus_ab_ready),
                .a_last(c_minus_ab_last),
                .mul_data(mul_data),
                .mul_valid(mul_valid),
                .mul_ready(mul_ready),
                .mul_last(mul_last)                           
             ) ; 


endmodule 