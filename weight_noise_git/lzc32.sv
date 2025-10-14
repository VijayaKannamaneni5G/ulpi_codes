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

module lzc32 #(
    //! total input bitwidth
    parameter int DW = 32,
    //! number of bits to represent leading zero count
    parameter int DW_LZC = $clog2(DW)
) (
    input logic [DW - 1:0] in_data,
    output logic [DW_LZC - 1:0] lzc,
    //! an output valid signal to indicate if the lzc is valid. valid = 0 when in_data = 0
    output logic valid
);
    //! number of lzc4 blocks required to compute LZC_DW
    localparam int NUM_BLOCKS = DW / 4;
    //! Number of MUX stages required to compute LZC_DW. Note that the module only supports
    //! DW to be a multiple of 16
    localparam int NUM_STAGES = DW / 16;

    //! LZC4 of each nibble or lzc4 block
    logic [1:0] lzc4_nibble[NUM_BLOCKS];
    //! signal to indicate if the lzc4 value is valid. This is low only when input is equal to 0
    logic [NUM_BLOCKS - 1:0] valid_nibble;

    //! valid nibble signal grouped into nibbles
    logic [3:0] valid_short[NUM_STAGES];

    //! signal to indicate if the 16 bit stage is valid.
    logic [NUM_STAGES - 1:0] valid_stage;

    //! MSB 2-bits of each stage
    logic [1:0] lzc_upper[NUM_STAGES];

    //! LZC16 count of each stage
    logic [3:0] lzc16[NUM_STAGES];

    //! generates the leading zero count of 4-bit input
    //! 2-bit lzc4 will tell the count
    //! 1-bit valid signal will indicate if the lzc4 value is valid.
    //! valid = 0 indicates that the data = 0
    function automatic [1:0] lzc4(input logic [3:0] data, output logic valid);
        lzc4[0] = (!data[3] && data[2]) || (!data[3] && !data[1]);
        lzc4[1] = !(data[3] || data[2]);
        valid   = (data[0] || data[1] || data[2] || data[3]);
    endfunction

    function automatic [1:0] lze4(input logic [3:0] in_data);
        lze4[1] = !in_data[3] && !in_data[2] && (in_data[1] || (!in_data[1] && in_data[0]));
        lze4[0] = !in_data[3] && (in_data[2] || (!in_data[1] && in_data[0]));
    endfunction

    always_comb begin
        //! run lzc4 for each nibble
        for (int i = 0; i < NUM_BLOCKS; i++) begin
            lzc4_nibble[i] = lzc4(in_data[4*i+:4], valid_nibble[i]);
        end

        for (int i = 0; i < NUM_STAGES; i++) begin
            // grouping valid signals to 4-4 bits
            valid_short[i] = valid_nibble[4*i+:4];

            //! stage is considered valid if any of the blocks in the stage are valid
            valid_stage[i] = |valid_short[i];

            //! finding LZC16 of each stage
            lzc_upper[i]   = lze4(valid_short[i]);
            lzc16[i][3:2]  = lzc_upper[i];

            //! find the lower 2 bits or the LSB bits
            case (lzc_upper[i])
                0: lzc16[i][1:0] = lzc4_nibble[4*i + 3];
                1: lzc16[i][1:0] = lzc4_nibble[4*i + 2];
                2: lzc16[i][1:0] = lzc4_nibble[4*i + 1];
                3: lzc16[i][1:0] = lzc4_nibble[4*i + 0];
                default: lzc16[i][1:0] = 0;
            endcase
        end

        //! TODO: this part is not generic. It is hard-coded for 32 bit LZC for now
        if(!valid_stage[NUM_STAGES - 1]) begin
            lzc[3:0] = lzc16[0][3:0];
        end else begin
            lzc[3:0] = lzc16[1][3:0];
        end

        lzc[DW_LZC - 1] = !valid_stage[NUM_STAGES - 1];

        valid = |valid_stage;
    end

endmodule