module mm_4_layers #(
    parameter int NRX = 8,
    parameter int MAX_LAYERS = 4,
    parameter int MAX_INVFORMAT = 2,
    parameter int DW_H_REAL = 16,
	parameter int DW_INV_REAL= 32,
    parameter int I_H = 4,
    parameter int DW_INV = DW_INV_REAL * MAX_LAYERS * MAX_LAYERS * MAX_LAYERS,
    parameter int DW_H = DW_H_REAL * 2 * NRX * MAX_LAYERS,
    parameter int DW_W_REAL = 32 ,
    parameter int DW_W = DW_W_REAL * NRX * 2 * MAX_LAYERS
)
(
     input  logic clk,
     input  logic reset_n,
     input  logic [DW_INV - 1:0] inv_tdata,
     input  logic                inv_tvalid,
     input  logic [DW_H - 1:0]   h_tdata,
     input  logic                h_tvalid,
     output logic [DW_W -1 :0 ]  m_tdata,
     output logic                m_tvalid,
     input  logic [2:0]          num_layers 
) ; 

    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_H/2 - 1 :0] h_data_0,h_data_1,h_data_2,h_data_3 ; 
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_INV_REAL-1:0] INV_REAL [0:MAX_LAYERS-1][0:MAX_LAYERS-1];
    (* altera_attribute = {" -name SYNCHRONIZER_IDENTIFICATION OFF "} *) logic signed [DW_INV_REAL-1:0] INV_IMAG [0:MAX_LAYERS-1][0:MAX_LAYERS-1];
    logic [DW_INV/4 -1 :0 ] inv_data_0,inv_data_1,inv_data_2,inv_data_3 ; 
    logic signed [DW_W/2 -1 :0] mm_res_1,mm_res_2,mm_res_3,mm_res_4 ; 
    logic mm_valid_1,mm_valid_2,mm_valid_3,mm_valid_4,h_valid_1, inv_valid_1; 
    logic signed [DW_W/2 - 1  :0] mm_res_sum_1,mm_res_sum_2 ; 

   genvar gp, gq;
    generate 
        if(MAX_LAYERS == 1) begin  
            always_ff@(posedge clk)begin 
                INV_REAL[0][0] <=   inv_tdata ;        
                INV_IMAG[0][0] <=   0 ;        
            end      
        end 
       else begin
        for (gq = 0; gq < MAX_LAYERS; gq++) begin : INV_GEN
            for (gp = 0; gp < MAX_LAYERS; gp++) begin : RX_GEN
                always_ff @(posedge clk) begin
                    if (!reset_n) begin
                        INV_REAL[gp][gq] <= 0;
                        INV_IMAG[gp][gq] <= 0;
                    end else if ( inv_tvalid) begin
                        INV_REAL[gp][gq] <= inv_tdata[gq*MAX_LAYERS*2*DW_INV_REAL + gp*2*DW_INV_REAL +: DW_INV_REAL];
                        INV_IMAG[gp][gq] <= (inv_tdata[gq*MAX_LAYERS*2*DW_INV_REAL + gp*2*DW_INV_REAL + DW_INV_REAL +: DW_INV_REAL]);
                    end else begin
                        INV_REAL[gp][gq] <= 0;
                        INV_IMAG[gp][gq] <= 0;
                    end
                end
            end
        end
       end
    endgenerate
assign inv_data_0 =  {INV_IMAG[1][1],INV_REAL[1][1],INV_IMAG[0][1],INV_REAL[0][1],
                      INV_IMAG[1][0],INV_REAL[1][0],INV_IMAG[0][0],INV_REAL[0][0]} ; 
assign inv_data_1 =  {INV_IMAG[3][1],INV_REAL[3][1],INV_IMAG[2][1],INV_REAL[2][1],
                      INV_IMAG[3][0],INV_REAL[3][0],INV_IMAG[2][0],INV_REAL[2][0]} ; 
assign inv_data_2 =  {INV_IMAG[1][3],INV_REAL[1][3],INV_IMAG[0][3],INV_REAL[0][3],
                      INV_IMAG[1][2],INV_REAL[1][2],INV_IMAG[0][2],INV_REAL[0][2]} ;      
assign inv_data_3 =  {INV_IMAG[3][3],INV_REAL[2][3],INV_IMAG[2][3],INV_REAL[2][3],
                      INV_IMAG[3][2],INV_REAL[3][2],INV_IMAG[2][2],INV_REAL[2][2]} ;                  

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        h_data_0 <= 0 ; 
        h_data_1 <= 0 ; 
        h_data_2 <= 0 ; 
        h_data_3 <= 0 ; 
        h_valid_1 <= 0 ; 
        inv_valid_1 <= 0 ; 
    end 
    else begin 
         h_data_0 <= h_tdata[511:0] ;
         h_data_1 <= h_tdata[1023:512] ;
         h_data_2 <= h_tdata[511:0] ;
         h_data_3 <= h_tdata[1023:512] ;
         h_valid_1 <= h_tvalid ; 
         inv_valid_1 <= inv_tvalid ; 
    end 
end 
 mm_2x8 #(
     .NRX(NRX),
     .MAX_LAYERS(2),
     .MAX_INVFORMAT(2),
     .DW_H_REAL(DW_H_REAL),
	 .DW_INV_REAL(DW_INV_REAL),
     .I_H(4),
     .DW_INV(256),
     .DW_H(512),
     .DW_W_REAL(DW_W_REAL),
     .DW_W(1024)

 )mm_2x8_inst_1(
   .clk(clk),
   .reset_n(reset_n),
   .inv_tdata(inv_data_0),
   .inv_tvalid(inv_valid_1),
   .h_tdata(h_data_0),
   .h_tvalid(h_valid_1),
   .m_tdata(mm_res_1),
   .m_tvalid(mm_valid_1),
   .num_layers(num_layers) 
);

 mm_2x8 #(
     .NRX(NRX),
     .MAX_LAYERS(2),
     .MAX_INVFORMAT(2),
     .DW_H_REAL(DW_H_REAL),
	 .DW_INV_REAL(DW_INV_REAL),
     .I_H(4),
     .DW_INV(256),
     .DW_H(512),
     .DW_W_REAL(DW_W_REAL),
     .DW_W(1024)

 )mm_2x8_inst_2(
   .clk(clk),
   .reset_n(reset_n),
   .inv_tdata(inv_data_1),
   .inv_tvalid(inv_valid_1),
   .h_tdata(h_data_1),
   .h_tvalid(h_valid_1),
   .m_tdata(mm_res_2),
   .m_tvalid(mm_valid_2),
   .num_layers(num_layers) 
);

 mm_2x8 #(
     .NRX(NRX),
     .MAX_LAYERS(2),
     .MAX_INVFORMAT(2),
     .DW_H_REAL(DW_H_REAL),
	 .DW_INV_REAL(DW_INV_REAL),
     .I_H(4),
     .DW_INV(256),
     .DW_H(512),
     .DW_W_REAL(DW_W_REAL),
     .DW_W(1024)

 )mm_2x8_inst_3(
   .clk(clk),
   .reset_n(reset_n),
   .inv_tdata(inv_data_2),
   .inv_tvalid(inv_valid_1),
   .h_tdata(h_data_2),
   .h_tvalid(h_valid_1),
   .m_tdata(mm_res_3),
   .m_tvalid(mm_valid_3),
   .num_layers(num_layers) 
);

 mm_2x8 #(
     .NRX(NRX),
     .MAX_LAYERS(2),
     .MAX_INVFORMAT(2),
     .DW_H_REAL(DW_H_REAL),
	 .DW_INV_REAL(DW_INV_REAL),
     .I_H(4),
     .DW_INV(256),
     .DW_H(512),
     .DW_W_REAL(DW_W_REAL),
     .DW_W(1024)

 )mm_2x8_inst_4(
   .clk(clk),
   .reset_n(reset_n),
   .inv_tdata(inv_data_3),
   .inv_tvalid(inv_valid_1),
   .h_tdata(h_data_3),
   .h_tvalid(h_valid_1),
   .m_tdata(mm_res_4),
   .m_tvalid(mm_valid_4),
   .num_layers(num_layers) 
); 

genvar a ; 
generate 
     for(a = 0 ; a < 32 ; a++)begin 
            always_ff@(posedge clk)begin 
                if(!reset_n) begin
                    mm_res_sum_1 [32 * (a+1) -1 : (a*32)]  <= 0 ; 
                    mm_res_sum_2 [32 * (a+1) -1 : (a*32)]  <= 0 ; 
                end 
                else begin 
                
                      mm_res_sum_1[32 * (a+1) -1 : (a*32)] <= mm_res_1[32 * (a+1) -1 : (a*32) ] + mm_res_2[32 * (a+1) - 1 : (a*32) ] ; 
                      mm_res_sum_2[32 * (a+1) -1 : (a*32)] <= mm_res_3[32 * (a+1) -1 : (a*32) ] + mm_res_4[32 * (a+1) - 1 : (a*32) ] ; 
                end 
            end 
        end 
endgenerate 

assign m_tdata = {mm_res_sum_2,mm_res_sum_1} ; 


endmodule 
