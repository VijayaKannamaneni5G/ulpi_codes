module weight_noise_wrapper 
#(
  parameter DW_DMRS = 2 ,
  parameter DW_REAL = 16 ,
  parameter DW_IN = DW_REAL * 2 ,
  parameter DATA_WIDTH = 32,
  parameter AXB_IN_REAL = 16,
  parameter A_SQ_OUT_WIDTH = 27,
  parameter OUT_WIDTH = 30 ,
  parameter NOISE_AVG_OUT = 27 ,  
  parameter NUM_STRMS = 16 ,
  parameter C_OUT_REAL = 24,
  parameter C_OUT_WIDTH = 48,
  parameter NOISE_OUT = 32,
  parameter int NRX = 8,
  parameter int MAX_LAYERS = 2,
  parameter int DW_H_REAL = 16,
  parameter int DW_H = DW_H_REAL * 2 * NRX * MAX_LAYERS,
  parameter int DW_W_REAL = 32,
  parameter int I_W = 16,
  parameter int DW_W = DW_W_REAL * 2 * NRX * MAX_LAYERS,
  parameter int DW_NV = 24,
  parameter int I_NV = 8,
  parameter int DW_INV_REAL = 32 ,
  parameter int DW_INV = DW_INV_REAL * 2 *2* MAX_LAYERS,
  parameter int S_DATA_WIDTH = 64 ,
  parameter int ADDR_WIDTH = 11,
  parameter int NUM_OF_ANT = 16
) (

    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,
    input [2:0] num_layers ,
    // 16 streams of reference dmrs data 
    input  [NUM_STRMS-1 :0] [DW_DMRS -1 :0]  dmrs_data,
    input  [NUM_STRMS-1 :0]                  dmrs_valid,
    input  [NUM_STRMS-1 :0]                  dmrs_last,
    output logic  [NUM_STRMS-1 :0]           dmrs_ready,
   // 16 streams of received dmrs data 
    input  [NUM_STRMS-1 :0] [DATA_WIDTH -1 :0]rx_dmrs_data,
    input  [NUM_STRMS-1 :0]                   rx_dmrs_valid,
    input  [NUM_STRMS-1 :0]                   rx_dmrs_last,
    output logic [NUM_STRMS-1 :0]             rx_dmrs_ready,
   // 16 streams of h_data 
    input    [NUM_STRMS-1 :0] [DW_IN - 1:0]    h_tdata,
    input    [NUM_STRMS-1 :0]                  h_tvalid,
    input    [NUM_STRMS-1 :0]                  h_tlast ,
    output logic  [NUM_STRMS-1 :0]             h_tready, 
  // 16 streams of phasor data    
    input   [NUM_STRMS-1 :0] [DW_IN - 1:0]    phasor_tdata,
    input   [NUM_STRMS-1 :0]                  phasor_tvalid,
    input   [NUM_STRMS-1 :0]                  phasor_tlast ,
    output logic  [NUM_STRMS-1 :0]            phasor_tready, 

    input   [DW_H -1 :0] mmse_h_tdata,
    input   mmse_h_tvalid,
    output  mmse_h_tready,
    input  logic mmse_h_tlast,

output logic [NUM_STRMS - 1 : 0][DW_W_REAL*2-1:0]m_tdata  ,

   // output  [S_DATA_WIDTH-1:0]m_tdata_w[NUM_OF_ANT - 1 : 0];
    output  [NUM_STRMS -1 :0]m_tvalid  ,
    input  [NUM_STRMS -1 :0]m_tready ,
    output [NUM_STRMS -1 :0] m_tlast 

    // input [NUM_OF_ANT - 1 : 0][ADDR_WIDTH - 1 : 0] cfg_wr_addr,
    // input [NUM_OF_ANT - 1 : 0] cfg_wr_addr_valid,
    // output [NUM_OF_ANT - 1 : 0] cfg_wr_addr_ready,

    // input [NUM_OF_ANT - 1 : 0][ADDR_WIDTH - 1 : 0] rd_addr,
    // input [NUM_OF_ANT - 1 : 0] rd_addr_valid,

    // output [NUM_OF_ANT - 1 : 0][S_DATA_WIDTH -1 : 0]rd_data,
    // output [NUM_OF_ANT - 1 : 0]rd_data_valid,

    // output [NUM_OF_ANT - 1 : 0] wr_error

) ; 


// logic [NUM_OF_ANT - 1 : 0][S_DATA_WIDTH-1:0]m_tdata  ; 
  logic [DW_W_REAL*2-1:0]m_tdata_w[0 : NUM_STRMS - 1];
// logic [NUM_OF_ANT -1 :0]m_tvalid  ; 
// logic [NUM_OF_ANT -1 :0]m_tready ; 
// logic [NUM_OF_ANT -1 :0] m_tlast ; 


 logic  [NOISE_OUT -1 :0 ] noise_stream_data  ; 
 logic                     noise_stream_valid ; 
 logic                     noise_stream_ready ; 
 logic                     noise_stream_last  ; 

 logic [DW_H -1 :0]  mmse_in_h_tdata ; 
 logic mmse_in_h_tvalid ; 
 logic mmse_in_h_tlast  ; 

 logic mmse_fifo_ready ; 
 logic ready ; 

 always_comb
 begin
	foreach(m_tdata_w[i])
	begin
		m_tdata[i] = m_tdata_w[i];
	end
 end
 
  noise_variance_16_streams  #(
        .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_REAL(AXB_IN_REAL),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . OUT_WIDTH(OUT_WIDTH),
      . NOISE_AVG_OUT (NOISE_AVG_OUT),
      .NUM_STRMS(NUM_STRMS),
      .C_OUT_REAL(C_OUT_REAL),
      .C_OUT_WIDTH(C_OUT_WIDTH),
      .NOISE_OUT(NOISE_OUT) 
  ) noise_inst(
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
       .noise_stream_data(noise_stream_data),
       .noise_stream_valid(noise_stream_valid),
       .noise_stream_ready(noise_stream_ready),
       .noise_stream_last(noise_stream_last)   ,
       .TAF(TAF),
       .num_layers(num_layers)
    ) ;
assign mmse_fifo_ready = noise_stream_valid && ready && noise_stream_ready; 
mmse_fifo #(.DATA_WIDTH(512+1),
                .FIFO_DEPTH(8)) 
    inst_fifo (
    .clk(clk),
    .reset_n(reset_n),
    .s_axis_tdata({mmse_h_tdata,mmse_h_tlast}),
    .s_axis_tvalid(mmse_h_tvalid),
    .s_axis_tready(mmse_h_tready),
    .m_axis_tdata({mmse_in_h_tdata,mmse_in_h_tlast}),
    .m_axis_tvalid(mmse_in_h_tvalid),
    .m_axis_tready(mmse_fifo_ready) 

 ) ; 

 weight_compute #(
    .NRX(NRX),
    .MAX_LAYERS(MAX_LAYERS),
    .DW_H_REAL(DW_H_REAL),
    .I_W(I_W),
    .DW_H(DW_H),
    .DW_W(DW_W),
    .DW_W_REAL(DW_W_REAL),
    .DW_NV(DW_NV),
    .I_NV(I_NV),
    .DW_INV_REAL(DW_INV_REAL),
    .DW_INV(DW_INV)
 ) weights ( 
    .clk(clk),
    .reset_n(reset_n),
    .num_layers(num_layers),
    .s_tvalid(mmse_in_h_tvalid && noise_stream_valid),
    .s_tdata(mmse_in_h_tdata),
    .s_tready(ready),
    .s_tlast(mmse_in_h_tlast),
    .noise_tdata(noise_stream_data),
    .noise_tvalid(noise_stream_valid),
    .noise_tready(noise_stream_ready),
    .noise_tlast(noise_stream_last),
    .m_tdata(m_tdata_w), //m_tdata_w
    .m_tvalid(m_tvalid),
    .m_tready(m_tready),
    .m_tlast(m_tlast)
);

// weights_buffer_mmse_ip #( .S_DATA_WIDTH(S_DATA_WIDTH),
//                           .ADDR_WIDTH(ADDR_WIDTH),
//                           .NUM_OF_ANT(NUM_OF_ANT)
// )mmse_buffer( 
//    .clk(clk),
//   .reset_n(reset_n),
//   .clr_valid(clr_valid),
//   .s_axis_tdata(m_tdata_w),
//   .s_axis_tvalid(m_tvalid),
//   .s_axis_tlast(m_tlast),
//   .s_axis_tready(m_tready),
//   .cfg_wr_addr(cfg_wr_addr),
//   .cfg_wr_addr_valid(cfg_wr_addr_valid),
//   .cfg_wr_addr_ready(cfg_wr_addr_ready),
//   .rd_addr(rd_addr),
//   .rd_addr_valid(rd_addr_valid),
//   .rd_data(rd_data),
//   .rd_data_valid(rd_data_valid),
//   .wr_error(wr_error)
// );


endmodule 







