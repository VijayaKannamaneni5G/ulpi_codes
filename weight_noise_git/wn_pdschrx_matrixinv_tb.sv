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
* Change List
* --------------
* Date (dd/mm/yy)    	  Author 		        Description of Change
* ------------------------------------------------------------------
* 11-05-2022            Nikhil              Initial Version
*/
//************************************************************************************************//

`timescale 1ns/1ps 

module wn_pdschrx_matrixinv_tb;

    // Parameters
    localparam int NRX = 1;
    localparam int MAX_LAYERS = 2;
    localparam int I_IN = 8;
    localparam int DW_IN_REAL = 32;
    localparam int DW_IN = DW_IN_REAL * MAX_LAYERS * MAX_LAYERS * MAX_LAYERS;
    localparam int DW_OUT_REAL = 32;
    localparam int I_OUT = 17;
    localparam int DW_OUT = DW_OUT_REAL * MAX_LAYERS * MAX_LAYERS * MAX_LAYERS;
    localparam int DW_DET = 32;
    localparam int CLOCK_PERIOD = 4;

    // Ports
    reg clk = 0;
    reg en = 1;
    reg [DW_IN - 1:0] s_tdata = 0;
    reg [1:0] num_layers = 2;
    reg s_tvalid = 0;
    wire [DW_OUT - 1:0] m_tdata;
    wire m_tvalid;
    reg m_tready;
    reg reset_n = 0 ; 
    logic [DW_OUT_REAL - 1:0] data[8];
    logic [DW_OUT_REAL - 1:0] data_rxed[8];


      task automatic reset_task;
        begin
            repeat (3) @(posedge clk);
            reset_n = ~reset_n;
        end
    endtask
    //
    
    wn_pdschrx_matrixinv 
    #(
      .NRX(NRX ),
      .MAX_LAYERS(MAX_LAYERS ),
      .I_IN(I_IN),
      .DW_IN_REAL(DW_IN_REAL ),
      .DW_IN(DW_IN ),
      .DW_OUT_REAL(DW_OUT_REAL ),
      .I_OUT(I_OUT),
      .DW_OUT(DW_OUT ),
      .DW_DET (DW_DET )
    )
    dut (
      .clk (clk ),
      .en(en),
      .reset_n(reset_n),
      .num_layers(num_layers),
      .s_tdata (s_tdata ),
      .s_tvalid(s_tvalid),
      .m_tdata (m_tdata),
      .m_tvalid(m_tvalid)
    );  

    int fp;
    string line;

    initial begin
	reset_task(); 
        @(posedge clk);
        fork
        begin
         write_data(1);
         $display("end of write");
        end
      //  begin
          //  read_data(1);
          //  $display("end of read");
       // end                      
        join     
      //  $finish;              
    end

    always #(CLOCK_PERIOD / 2) clk = !clk;

    // param write task
    task automatic write_data;
        input int throttle;
        begin
            int fp;
            int wait_n;  // for throttling
            int status;
            string line;
            logic [DW_IN - 1:0] data;

            fp = $fopen("/home/vijaya/Pictures/Vijaya_backup/weight_noise_top/jun_3_test_case/inv.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
               $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end
            wait(reset_n);
            @(posedge clk);
            while ($fscanf(fp, "%h", data) == 1) begin
                s_tdata <= data;
                s_tvalid <= 1; 
                @(posedge clk);
                s_tvalid <= 0;
                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end  // end of while loop
            $fclose(fp);
        end  // end of task begin
    endtask

    function logic [DW_OUT - 1:0] wn_abs(input logic signed [DW_OUT - 1:0] in);
        if(in > 0)
            wn_abs = in;
        else 
            wn_abs = -1 * in;
    endfunction

   /* task automatic read_data;
        input int backpr;
        begin
            int wait_n;
            logic [DW_OUT_REAL - 1:0] diff;
            
            int fp;
            int count;
            int cmp_count;
            string line;
            
            fp = $fopen("stim_out.csv", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
                $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end

            @(posedge clk);
            `ifdef NUM_LAYERS_IS_1
                while ($fscanf(fp, "%h", data[0]) == 1) begin
                cmp_count = 1;
            `else
                while ($fscanf(fp, "%h, %h, %h, %h, %h, %h, %h, %h,", data[7], data[6], data[5], data[4], data[3], data[2], data[1], data[0]) == 8) begin
                cmp_count = 8;
            `endif
                m_tready <= 1;
                @(posedge clk);
                while (!m_tvalid) @(posedge clk);
                m_tready <= 0;
                
                // compare data
                for (int i = 0; i < cmp_count; i++) begin
                    data_rxed[i] = m_tdata[DW_OUT_REAL * i +: DW_OUT_REAL];
                    diff = wn_abs(data[i] - data_rxed[i]);
                    if (diff > 16) begin
                        $display("%d, %d: expected: %h, value: %h. diff = %d", count, i, data[i], data_rxed[i], diff);
                        $stop;
                    end else begin
//                        $display("%d, %d: expected: %h, value: %h", count, i, data[i], data_rxed[i]);
                    end
                end
                
                count = count + 1;

                wait_n = $urandom % backpr;
                repeat (wait_n) begin
                    //!                   $display("info: %t waiting ...", $time);
                    @(posedge clk);
                end
            end
        end
    endtask */

endmodule

