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

module variable_shiftr #(
    //! total input bitwidth
    parameter int DW = 32,
    parameter int DW_SHIFT = 4
) (
    input clk,
    input en,
    input logic [DW - 1:0] in_data,
    input logic [DW_SHIFT - 1:0] shift,
    output logic [DW - 1:0] out_data
);
    generate
        case(DW_SHIFT)
            1: begin
                always_ff @(posedge clk) begin
                    if(en) begin                   
                        case(shift)
                            1: out_data <= in_data >> 1;
                            default: out_data <= in_data;
                        endcase
                    end
                end                
            end
            2: begin
                always_ff @(posedge clk) begin
                    if(en) begin
                    case(shift)
                        1: out_data <= in_data >> 1;
                        2: out_data <= in_data >> 2;
                        3: out_data <= in_data >> 3;
                        default: out_data <= in_data;
                    endcase
                    end
                end                
            end
            3: begin
                always_ff @(posedge clk) begin
                    if(en) begin
                    case(shift)
                        1: out_data <= in_data >> 1;
                        2: out_data <= in_data >> 2;
                        3: out_data <= in_data >> 3;
                        4: out_data <= in_data >> 4;
                        5: out_data <= in_data >> 5;
                        6: out_data <= in_data >> 6;
                        7: out_data <= in_data >> 7;
                        default: out_data <= in_data;
                    endcase
                    end
                end                
            end
            4: begin
                always_ff @(posedge clk) begin
                    if(en) begin
                    case(shift)
                        1: out_data <= in_data >> 1;
                        2: out_data <= in_data >> 2;
                        3: out_data <= in_data >> 3;
                        4: out_data <= in_data >> 4;
                        5: out_data <= in_data >> 5;
                        6: out_data <= in_data >> 6;
                        7: out_data <= in_data >> 7;
                        8: out_data <= in_data >> 8;
                        9: out_data <= in_data >> 9;
                        10: out_data <= in_data >> 10;
                        11: out_data <= in_data >> 11;
                        12: out_data <= in_data >> 12;
                        13: out_data <= in_data >> 13;
                        14: out_data <= in_data >> 14;
                        15: out_data <= in_data >> 15;                                
                        default: out_data <= in_data;
                    endcase
                    end
                end                
            end
            5: begin
                always_ff @(posedge clk) begin
                if(en) begin
                    case(shift)
                        1: out_data <= in_data >> 1;
                        2: out_data <= in_data >> 2;
                        3: out_data <= in_data >> 3;
                        4: out_data <= in_data >> 4;
                        5: out_data <= in_data >> 5;
                        6: out_data <= in_data >> 6;
                        7: out_data <= in_data >> 7;
                        8: out_data <= in_data >> 8;
                        9: out_data <= in_data >> 9;
                        10: out_data <= in_data >> 10;
                        11: out_data <= in_data >> 11;
                        12: out_data <= in_data >> 12;
                        13: out_data <= in_data >> 13;
                        14: out_data <= in_data >> 14;
                        15: out_data <= in_data >> 15;
                        16: out_data <= in_data >> 16;
                        17: out_data <= in_data >> 17;
                        18: out_data <= in_data >> 18;
                        19: out_data <= in_data >> 19;
                        20: out_data <= in_data >> 20;
                        21: out_data <= in_data >> 21;
                        22: out_data <= in_data >> 22;
                        23: out_data <= in_data >> 23;
                        24: out_data <= in_data >> 24;
                        25: out_data <= in_data >> 25;
                        26: out_data <= in_data >> 26;
                        27: out_data <= in_data >> 27;
                        28: out_data <= in_data >> 28;
                        29: out_data <= in_data >> 29;
                        30: out_data <= in_data >> 30;
                        31: out_data <= in_data >> 31;
                        default: out_data <= in_data;
                    endcase
                    end
                end                
            end
        endcase
    endgenerate
endmodule
