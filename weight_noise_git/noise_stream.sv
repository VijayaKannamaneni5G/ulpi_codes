module noise_stream #(
  parameter DW_DMRS = 2 ,
  parameter DW_REAL = 16 ,
  parameter DW_IN = DW_REAL * 2 ,
  parameter DATA_WIDTH = 32,
  parameter AXB_IN_REAL = 16,
  parameter A_SQ_OUT_WIDTH = 27,
  parameter C_OUT_REAL = 24,
  parameter C_OUT_WIDTH = 48,
  parameter OUT_WIDTH = 30 
)
(
    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,

    input [DW_DMRS -1 :0]  dmrs_data,
    input                  dmrs_valid,
    input                  dmrs_last,
    output                 dmrs_ready,

    input [DATA_WIDTH -1 :0] rx_dmrs_data,
    input  rx_dmrs_valid,
    input  rx_dmrs_last,
    output rx_dmrs_ready,

    input  logic  [DW_IN - 1:0] phasor_tdata,
    input  logic                phasor_tvalid,
    input  logic                phasor_tlast ,
    output logic                phasor_tready, 

    input [DW_IN - 1:0] h_tdata,
    input h_tvalid,
    input h_tlast ,
    output h_tready, 

   output  logic [OUT_WIDTH -1 :0 ] noise_data,
   output  logic  noise_valid,
   input   logic  noise_ready,
   output  logic  noise_last

) ; 




logic [A_SQ_OUT_WIDTH -1 :0] mul_data ;
logic mul_valid ; 
logic mul_ready  ;  
logic mul_last ; 


    abs_sq_top #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_REAL(AXB_IN_REAL),
      .A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      .C_OUT_REAL(C_OUT_REAL),
      .C_OUT_WIDTH(C_OUT_WIDTH)

    ) abs_sq_top(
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
       .phasor_tdata(phasor_tdata),
       .phasor_tvalid(phasor_tvalid),
       .phasor_tlast(phasor_tlast) ,
       .phasor_tready(phasor_tready), 
       .h_tdata(h_tdata),
       .h_tvalid(h_tvalid),
       .h_tlast(h_tlast),
       .h_tready(h_tready),
       .mul_data(mul_data),
       .mul_valid(mul_valid),
       .mul_ready(mul_ready),
       .mul_last(mul_last) 
) ;

noise_acc #(
   .DATA_WIDTH (A_SQ_OUT_WIDTH ),
   .OUT_WIDTH (OUT_WIDTH )
) noise_Acc
(
    .clk(clk),
    .reset_n(reset_n),
     .TAF (TAF),
    .  s_data(mul_data),
   .  s_valid(mul_valid),
   . s_last( mul_last),
   . s_ready(mul_ready),
   .  m_data(noise_data),
   .  m_valid(noise_valid),
   .  m_ready(noise_ready),
   .  m_last(noise_last )
    ) ; 

endmodule 


