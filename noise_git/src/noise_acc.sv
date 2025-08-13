module noise_acc #(
    parameter DATA_WIDTH = 21,
    parameter IN_ACC = 8,
    parameter OUT_WIDTH = 24 ,
    parameter OUT_ACC = 11,
    parameter  MAX_ACC = 24
    
)
(
    input clk,
    input reset_n,
    input [5 : 0 ] TAF ,

    input   logic [DATA_WIDTH -1 :0] s_data,
    input   logic s_valid,
    input   logic s_last,
    output  logic s_ready,

    output  logic [OUT_WIDTH -1 :0 ] m_data,
    output  logic  m_valid,
    input   logic  m_ready,
    output  logic  m_last
); 

logic [5:0]count ; 
logic [OUT_WIDTH -1 :0] acc ; 
logic valid_1,last_1 ; 

 logic [DATA_WIDTH -1 :0] s_data_i ; 
 logic s_valid_i ; 
 logic s_last_i ; 
 logic s_ready_i ; 

logic [OUT_WIDTH -1 :0 ] m_data_reg ; 

skidbuffer #(
    .DW(DATA_WIDTH + 1)
) inst_in (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(s_valid),
    .input_tready(s_ready),
    .input_tdata({s_data, s_last}),
    .output_tvalid(s_valid_i),
    .output_tready(s_ready_i),
    .output_tdata({s_data_i,s_last_i})
);

/*skidbuffer #(
    .DW(OUT_WIDTH + 1)
) inst_out (
    .clock(clk),
    .reset(~reset_n),
    .input_tvalid(m_valid_i),
    .input_tready(m_ready_i),
    .input_tdata({m_data_i, m_last_i}),
    .output_tvalid(m_valid),
    .output_tready(m_ready),
    .output_tdata({m_data,m_last})
);*/

assign s_ready_i = !valid_1 || m_ready  ; 
assign m_data = m_data_reg ;
assign m_last = last_1 ; 
assign m_valid = (count == 0) ? valid_1 : 0  ; 

always_ff@(posedge clk)begin 
    if(!reset_n)begin 
        count <= 0 ; 
        acc <= 0 ; 
        valid_1 <= 0; 
        m_data_reg <= 0; 
        last_1 <= 0 ; 
    end 
    else  if(s_valid_i && s_ready_i && count < TAF - 1 ) begin 
         count <= count + 1'b1 ; 
         acc <= acc + $signed(s_data_i) ; 
         valid_1 <= 1 ; 
         last_1 <= s_last_i ; 
    end
     else if(s_valid_i && s_ready_i && count + 1 == TAF ) begin 
          m_data_reg <= acc + $signed(s_data_i) ;
          count <= 0  ;
          acc <= 0 ; 
          valid_1 <= 1 ; 
         last_1 <= s_last_i ; 

     end         
    else if (valid_1 && m_ready)begin 
          valid_1 <= 0 ;
          last_1 <= 0 ; 
    end 
end 
      
endmodule 