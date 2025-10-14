module mmse_fifo  #(
	parameter DATA_WIDTH = 8 ,
	parameter FIFO_DEPTH = 16
) (
	input                       clk        ,
	input                       reset_n      ,
	input      [DATA_WIDTH-1:0] s_axis_tdata ,
	input                       s_axis_tvalid,
	output                      s_axis_tready,
	output logic  [DATA_WIDTH-1:0] m_axis_tdata ,
	output logic                 m_axis_tvalid,
	input                       m_axis_tready
);
	function integer clogb2 (input integer bit_depth);
		begin
			for(clogb2=0; bit_depth>0; clogb2=clogb2+1)
				bit_depth = bit_depth >> 1;
		end
	endfunction

	localparam FIFO_ADDR = clogb2(FIFO_DEPTH)-1;

	 (* ramstyle = "MLAB" *) reg [DATA_WIDTH-1:0] mem      [FIFO_DEPTH-1:0]    ;
	reg                  full                      = 0;
	reg                  empty                     = 1;
	reg [   FIFO_ADDR:0] write_ptr                 = 0;
	reg [   FIFO_ADDR:0] read_ptr                  = 0;

	assign s_axis_tready = reset_n==0 ? 1'b0 : ~full;

	// Memory Read
	always@(*)
	begin
		m_axis_tdata = mem[read_ptr[FIFO_ADDR-1:0]];
	end

	//  M_AXIS_TVALID
	always@(*)
	begin
		if(!reset_n)
			m_axis_tvalid = 0;
		else
			m_axis_tvalid = !empty;
	end

	// Memory Write
	always@(posedge clk)
		begin
			if(s_axis_tvalid && s_axis_tready && ~full) begin
				mem[write_ptr[FIFO_ADDR-1:0]] <= s_axis_tdata;
			end
		end

	//  Memory Full
	always@(*)
	begin
			full = (write_ptr[FIFO_ADDR-1:0]==read_ptr[FIFO_ADDR-1:0]) && (write_ptr[FIFO_ADDR]!=read_ptr[FIFO_ADDR]) == 1 ? 1 : 0;
	end

	//  Memory Empty
	always@(*)
	begin
			empty = write_ptr==read_ptr ? 1 : 0;
	end

	//  Write Pointer
	always@(posedge clk)
		begin
			if(!reset_n)
				write_ptr <= 0;
			else begin
				if(s_axis_tvalid && s_axis_tready)
					write_ptr <= write_ptr + 1'b1;
			end
		end

	//  Read Pointer
	always@(posedge clk)
		begin
			if(!reset_n)
				read_ptr <= 0;
			else begin
				if(!empty && m_axis_tready)
					read_ptr <= read_ptr + 1'b1;
			end
		end
endmodule