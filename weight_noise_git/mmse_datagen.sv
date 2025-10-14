module mmse_datagen #(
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
    parameter  string file1     =   "/home/vijaya/Downloads/weight_noise/layer_2/input_lsb.txt",
    parameter  string file2     =   "/home/vijaya/Downloads/weight_noise/layer_2/noise_pow.csv"

) 
(
     input logic clk,
     input logic reset_n,
   
    output logic [DW_W_REAL*2- 1:0] m_tdata[16],
    output logic [15:0]m_tvalid,
    input  logic  [15:0]m_tready,
    output logic [15:0] m_tlast

);
localparam int ADDR_WIDTH = 5 ; 
localparam int DEPTH = 20 ;
localparam int PIPE_DEPTH = 1 ; 
logic [DW_H - 1:0] s_tdata ; 
logic s_tvalid ; 
logic [3:0]s_tlast ; 
logic s_tready ; 
logic [DW_NV - 1:0] noise_tdata ; 
logic noise_tvalid ;
logic noise_tready ; 
logic [3:0]noise_tlast  ;

logic [2:0]num_layers  = 3'd2 ; 

datagen_generic #(
                  .WIDTH(DW_H+4),
                  .DEPTH(DEPTH),
                  .ADDR_WIDTH(ADDR_WIDTH),
                  .PIPE_DEPTH(PIPE_DEPTH),
                  .file1(file1))
     datagen_1(
                .clock(clk),
                .reset_n(reset_n),
                .ready(s_tready),
                .valid_out(s_tvalid),
                .Data_l1({s_tdata,s_tlast})
              ) ; 

datagen_generic #(.WIDTH(DW_NV+4),
                  .DEPTH(DEPTH),
                  .ADDR_WIDTH(ADDR_WIDTH),
                  .PIPE_DEPTH(PIPE_DEPTH),
                  .file1(file2))
     datagen_2(
                .clock(clk),
                .reset_n(reset_n),
                .ready(noise_tready),
                .valid_out(noise_tvalid),
                .Data_l1({noise_tdata,noise_tlast})
              ) ; 



    weight_compute #(
    .NRX(NRX),
    .MAX_LAYERS(MAX_LAYERS),
    .DW_H_REAL(DW_H_REAL),
    .I_W(I_W),
    .DW_H(DW_H),
    .DW_W(DW_W),
    .DW_NV(DW_NV),
    .I_NV(I_NV),
    .DW_INV_REAL(DW_INV_REAL),
    .DW_INV(DW_INV),
    .DW_W_REAL(DW_W_REAL)
) uut ( 
    .clk(clk),
    .reset_n(reset_n),
    .num_layers(num_layers),
    .s_tvalid(s_tvalid),
    .s_tdata(s_tdata),
    .s_tready(s_tready),
    .s_tlast(s_tlast[0]),
    .noise_tdata(noise_tdata),
    .noise_tvalid(noise_tvalid),
    .noise_tready(noise_tready),
    .noise_tlast(noise_tlast[0]),
    .m_tdata(m_tdata),
    .m_tvalid(m_tvalid),
    .m_tready(m_tready),
    .m_tlast(m_tlast)
);



endmodule

    