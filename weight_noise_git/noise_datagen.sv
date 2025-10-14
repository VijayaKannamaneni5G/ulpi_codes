
module noise_datagen #(
    parameter DATA_WIDTH       = 32,
    parameter ADDR_WIDTH       = 7,
    parameter DATA_WIDTH_DMRS  = 2,
    parameter ADDR_WIDTH_DMRS  = 7,
    parameter NO_OF_STRMS      = 16,
    parameter OUT_WIDTH        = 24 
)(
    input clk,
    input reset_n,

    // AXI Stream interface - Primary (multiple streams)
     output  logic  [OUT_WIDTH -1 :0 ] noise_stream_data,
     output  logic                     noise_stream_valid,
     input   logic                     noise_stream_ready,
     output  logic                     noise_stream_last
   
);
    logic [NO_OF_STRMS-1:0][DATA_WIDTH-1:0] rx_tdata;
    logic [NO_OF_STRMS-1:0] rx_tvalid;
    logic [NO_OF_STRMS-1:0] rx_tlast;
    logic [NO_OF_STRMS-1:0] rx_tready;

    logic [NO_OF_STRMS-1:0][DATA_WIDTH_DMRS-1:0] m_tdata_dmrs;
    logic [NO_OF_STRMS-1:0] m_tvalid_dmrs;
    logic [NO_OF_STRMS-1:0] m_tlast_dmrs;
    logic [NO_OF_STRMS-1:0] m_tready_dmrs;

    logic [NO_OF_STRMS-1:0][DATA_WIDTH-1:0] h_data;
    logic [NO_OF_STRMS-1:0] h_valid;
    logic [NO_OF_STRMS-1:0] h_last;
    logic [NO_OF_STRMS-1:0] h_ready;
    logic [3:0] h_last_reg[16] ; 
    logic [3:0] rx_last_reg[16]; 
    logic [NO_OF_STRMS-1:0][DATA_WIDTH-1:0] phasor_data;
    logic [NO_OF_STRMS-1:0] phasor_valid;
    logic [NO_OF_STRMS-1:0]phasor_last;
    logic [NO_OF_STRMS-1:0] phasor_ready;
    
    logic  [DATA_WIDTH-1:0] phasor_data_reg;
    logic   phasor_valid_reg;
    logic  [3:0] phasor_last_reg;
    logic   phasor_ready_reg;
  
    assign h_last = {16{h_last_reg[0][0]}} ;
    assign rx_tlast = {16{rx_last_reg[0][0]}} ;
    logic [DATA_WIDTH_DMRS -1:0] data_dmrs;
    logic  valid_dmrs;
    logic  [3:0]last_dmrs;
    logic  ready_dmrs;
  
    assign m_tdata_dmrs = {16{data_dmrs}};
    assign m_tvalid_dmrs = {16{valid_dmrs}};
    assign m_tlast_dmrs = {16{last_dmrs[0]}};
    assign ready_dmrs = m_tready_dmrs[0] ; 
    assign phasor_data = {16{phasor_data_reg}} ; 
    assign phasor_valid = {16{phasor_valid_reg}} ; 
    assign phasor_last = {16{phasor_last_reg[0]}} ; 
    assign phasor_ready_reg = phasor_ready[0] ; 



  localparam DW_REAL = 16  ; 
  localparam DW_IN = DW_REAL * 2  ; 
  localparam AXB_IN_A = 4  ;
  localparam AXB_IN_REAL = 16 ; 
  localparam AXB_IN_B = 1  ;
  localparam A_SQ_IN_A = 5 ; 
  localparam A_SQ_IN_OUT = 8  ;
  localparam A_SQ_OUT_WIDTH = 21 ; 
  localparam IN_ACC = 8 ;
  localparam OUT_ACC = 11 ; 
  localparam  MAX_ACC = 24 ; 
  localparam NOISE_AVG_OUT = 21 ;
  localparam PIPE_DEPTH = 1 ; 
 localparam DEPTH = 120 ; 
 localparam string FILE_PRIMARY [0:15] = {
        "./data/rx_data/file0.txt",
        "./data/rx_data/file1.txt",
        "./data/rx_data/file2.txt",
        "./data/rx_data/file3.txt",
        "./data/rx_data/file4.txt",
        "./data/rx_data/file5.txt",
        "./data/rx_data/file6.txt",
        "./data/rx_data/file7.txt",
        "./data/rx_data/file8.txt",
        "./data/rx_data/file9.txt",
        "./data/rx_data/file10.txt",
        "./data/rx_data/file11.txt",
        "./data/rx_data/file12.txt",
        "./data/rx_data/file13.txt",
        "./data/rx_data/file14.txt",
        "./data/rx_data/file15.txt"
    };
    localparam string FILE_DMRS     = "./data/dmrs.txt";
    localparam string FILE_H [0:15] = {
        "./data/h_data/file_0_expanded.txt",
        "./data/h_data/file_1_expanded.txt",
        "./data/h_data/file_2_expanded.txt",
        "./data/h_data/file_3_expanded.txt",
        "./data/h_data/file_4_expanded.txt",
        "./data/h_data/file_5_expanded.txt",
        "./data/h_data/file_6_expanded.txt",
        "./data/h_data/file_7_expanded.txt",
        "./data/h_data/file_8_expanded.txt",
        "./data/h_data/file_9_expanded.txt",
        "./data/h_data/file_10_expanded.txt",
        "./data/h_data/file_11_expanded.txt",
        "./data/h_data/file_12_expanded.txt",
        "./data/h_data/file_13_expanded.txt",
        "./data/h_data/file_14_expanded.txt",
        "./data/h_data/file_15_expanded.txt"
    };
    localparam string FILE_PHASOR   = "./data/phasor_data.txt";


genvar i ;
generate 
    for(i=0 ; i< NO_OF_STRMS ; i++)begin : s_tdata_datagen
datagen_generic #(
                  .WIDTH(DATA_WIDTH+4),
                  .DEPTH(DEPTH),
                  .ADDR_WIDTH(ADDR_WIDTH),
                  .PIPE_DEPTH(PIPE_DEPTH),
                  .file1(FILE_PRIMARY[i]))
     datagen_1(
                .clock(clk),
                .reset_n(reset_n),
                .ready(rx_tready[i]),
                .valid_out(rx_tvalid[i]),
                .data({rx_tdata[i],rx_last_reg[i]})
              ) ; 
    end 
endgenerate 

datagen_generic #(
                  .WIDTH(DATA_WIDTH_DMRS+4),
                  .DEPTH(DEPTH),
                  .ADDR_WIDTH(ADDR_WIDTH),
                  .PIPE_DEPTH(PIPE_DEPTH),
                  .file1(FILE_DMRS))
     datagen_2(
                .clock(clk),
                .reset_n(reset_n),
                .ready(ready_dmrs),
                .valid_out(valid_dmrs),
                .data({data_dmrs,last_dmrs})
              ) ; 

genvar j ;
generate 
    for(j=0 ; j< NO_OF_STRMS ; j++)begin : h_tdata_datagen
datagen_generic #(
                  .WIDTH(DATA_WIDTH+4),
                  .DEPTH(DEPTH),
                  .ADDR_WIDTH(ADDR_WIDTH),
                  .PIPE_DEPTH(PIPE_DEPTH),
                  .file1(FILE_H[j]))
     datagen_3(
                .clock(clk),
                .reset_n(reset_n),
                .ready(h_ready[j]),
                .valid_out(h_valid[j]),
                .data({h_data[j],h_last_reg[j]})
              ) ; 
    end 
endgenerate
datagen_generic #(
                  .WIDTH(DATA_WIDTH+4),
                  .DEPTH(DEPTH),
                  .ADDR_WIDTH(ADDR_WIDTH),
                  .PIPE_DEPTH(PIPE_DEPTH),
                  .file1(FILE_PHASOR))
     datagen_4(
                .clock(clk),
                .reset_n(reset_n),
                .ready(phasor_ready_reg),
                .valid_out(phasor_valid_reg),
                .data({phasor_data_reg,phasor_last_reg})
              ) ; 


Noise_variance_16_streams #(
    .DW_DMRS(DATA_WIDTH_DMRS),
    .DW_REAL(DW_REAL),
    .DW_IN(DW_IN),
    .DATA_WIDTH(DATA_WIDTH),
    .AXB_IN_A(AXB_IN_A),
    .AXB_IN_REAL(AXB_IN_REAL),
    .AXB_IN_B(AXB_IN_B),
    .A_SQ_IN_A(A_SQ_IN_A),
    .A_SQ_IN_OUT(A_SQ_IN_OUT),
    .A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
    .IN_ACC(IN_ACC),
    .OUT_WIDTH(OUT_WIDTH),
    .OUT_ACC(OUT_ACC),
    .MAX_ACC(MAX_ACC),
    .NOISE_AVG_OUT(NOISE_AVG_OUT),
    .NUM_STRMS(NO_OF_STRMS)
)
noise_dut(
    .clk(clk),
    .reset_n(reset_n),
    .TAF(6) ,
    .num_layers(2) ,
    .dmrs_data(m_tdata_dmrs),
    .dmrs_valid(m_tvalid_dmrs),
    .dmrs_last(m_tlast_dmrs),
    .dmrs_ready(m_tready_dmrs),
    .rx_dmrs_data(rx_tdata),
    .rx_dmrs_valid(rx_tvalid),
    .rx_dmrs_last(rx_tlast),
    .rx_dmrs_ready(rx_tready),
    .h_tdata(h_data),
    .h_tvalid(h_valid),
    .h_tlast(h_last) ,
    .h_tready(h_ready), 
    .phasor_tdata(phasor_data),
    .phasor_tvalid(phasor_valid),
    .phasor_tlast(phasor_last) ,
    .phasor_tready(phasor_ready),
    .noise_stream_data(noise_stream_data),
    .noise_stream_valid(noise_stream_valid),
    .noise_stream_ready(noise_stream_ready),
    .noise_stream_last(noise_stream_last)
) ; 











endmodule

