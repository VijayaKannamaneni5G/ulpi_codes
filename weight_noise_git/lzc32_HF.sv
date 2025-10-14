//! @copyright
//! Copyright (c) 2016-2022, WiSig Networks Pvt Ltd. All rights reserved. www.wisig.com
//! <br> All information contained herein is property of WiSig Networks Pvt Ltd. unless otherwise
//! explicitly mentioned.
//! The intellectual and technical concepts in this file are proprietary to WiSig Networks and
//! may be covered by granted or in process national and international patents and are
//! protect by trade secrets and copyright law.
//! Redistribution and use in source and binary forms of the content in this file, with or
//! without modification are not permitted unless permission is explicitly granted by WiSig Networks. </br>
//!
//! @author @nikhil-wisig
//! @version 1.0
//! @date 08-03-2022
//! @brief module to compute the leading zero count of a 32-bit number
//!
//! The code uses blocks of lzc16 to implement higher bitwidth lzc counters.
//!
//! *TODO*:
//! Make the last few lines generic to support any bitwidths. Rest of the code is generic.
//!
//! **LATENCY**: 0 cycles <br>
//!

module lzc32_HF #(
    //! total input bitwidth
    parameter int DW = 32,
    //! number of bits to represent leading zero count
    parameter int DW_LZC = $clog2(DW)
) (
    input logic clk,
    input logic en,
    input logic [DW - 1:0] in_data,
    output logic [DW_LZC - 1:0] lzc,
    //! an output valid signal to indicate if the lzc is valid. valid = 0 when in_data = 0
    output logic valid
);
    //! internal signals
    logic [DW - 1:0] in_data_reg;
    logic [DW_LZC - 1:0] lzc_wire;
    logic valid_wire;

    always_ff @(posedge clk) begin
        if(en) begin
            in_data_reg <= in_data;
            lzc <= lzc_wire;
            valid <= valid_wire;        
        end
    end

    lzc32 
    #(
      .DW(DW ),
      .DW_LZC (DW_LZC )
    )
    lzc32_dut (
      .in_data (in_data_reg ),
      .lzc (lzc_wire ),
      .valid (valid_wire)
    );
  
endmodule