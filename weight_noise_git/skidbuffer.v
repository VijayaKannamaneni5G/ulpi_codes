//************************************************************************************************//
/*
* Copyright (c) 2016-2022, WiSig Networks Pvt Ltd. All rights reserved.
* www.wisig.com
*
* All information contained herein is property of WiSig Networks Pvt Ltd.
* unless otherwise explicitly mentioned.
*
* The intellectual and technical concepts in this file are proprietary
* to WiSig Networks and may be covered by granted or in process national
* and international patents and are protect by trade secrets and
* copyright law.
*
* Redistribution and use in source and binary forms of the content in
* this file, with or without modification are not permitted unless
* permission is explicitly granted by WiSig Networks.
*
* General Information:
* ----------------------
*
* I/O Information:
* ------------------
*	1. Input data stream
*	2. Output data stream  
*	
* Change List
* --------------
* Date (dd/mm/yy)    	  Author 		        Description of Change
* ------------------------------------------------------------------
* 10-01-2022            Leorandal              Initial Version
*/
//************************************************************************************************//

module skidbuffer #(
	parameter       DW          = 8  
) (
	input  wire          clock, reset ,
	input  wire          input_tvalid ,
	output wire          input_tready ,
	input  wire [DW-1:0] input_tdata  ,
	output wire          output_tvalid,
	input  wire          output_tready,
	output reg  [DW-1:0] output_tdata
);

	wire [DW-1:0] w_data        ;
	reg           r_valid       ;
	reg  [DW-1:0] r_data        ;
	reg           routput_tvalid;

	initial begin
		r_valid = 0;
		r_data = 0;
		routput_tvalid = 0;
		output_tdata = 0;
	end

	always @(posedge clock) begin
		if (reset)
			r_valid <= 0;
		else if ((input_tvalid && input_tready) && (output_tvalid && !output_tready))
			// We have incoming data, but the output is stalled
			r_valid <= 1;
		else if (output_tready)
			r_valid <= 0;
		else 
			r_valid <= r_valid;
	end

	always @(posedge clock) begin
		if(reset)begin
			r_data <= 0;
		end else begin
			if ((input_tvalid) && input_tready)
				r_data <= input_tdata;
			else 
				r_data <= r_data;
		end
	end

	always @(posedge clock) begin
		if (reset)
			routput_tvalid <= 0;
		else if (!output_tvalid || output_tready)
			routput_tvalid <= (input_tvalid || r_valid);
	end

	always @(posedge clock) begin
	  if (reset)begin
			output_tdata <= 0;
	  end else begin
			if (!output_tvalid || output_tready) begin
				if (r_valid)
					output_tdata <= r_data;
				else if (input_tvalid)
					output_tdata <= input_tdata;
				else
					output_tdata <= 0;
			end
		end
	end

	assign w_data        = r_data;
	assign output_tvalid = routput_tvalid;
	assign input_tready  = !r_valid;

endmodule