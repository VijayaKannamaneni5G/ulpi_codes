`timescale  1ns/1ps
module Noise_variance_16_streams_tb (); 
  parameter DW_DMRS = 2 ;
  parameter DW_REAL = 16 ;
  parameter DW_IN = DW_REAL * 2 ;
  parameter DATA_WIDTH = 32;
  parameter AXB_IN_A = 4;
  parameter AXB_IN_REAL = 16;
  parameter AXB_IN_B = 1 ;
  parameter A_SQ_IN_A = 5;
  parameter A_SQ_IN_OUT = 8 ;
  parameter A_SQ_OUT_WIDTH = 21;
  parameter IN_ACC = 8;
  parameter OUT_WIDTH = 24 ;
  parameter OUT_ACC = 11;
  parameter  MAX_ACC = 24;
  parameter NOISE_AVG_OUT = 21 ;  
  parameter NUM_STRMS = 16 ; 
  parameter CLOCK_PERIOD = 10  ; 
  logic clk = 0 ;
  logic reset_n = 0 ; 
  logic [5 : 0 ] TAF = 0 ;
  logic [2:0] num_layers = 0;
  logic   [NUM_STRMS-1 :0] [DW_DMRS -1 :0]  dmrs_data = {16{2'b00}} ;
  logic   [NUM_STRMS-1 :0]                  dmrs_valid = 16'd0 ; //{16{1'b0}};
  logic   [NUM_STRMS-1 :0]                  dmrs_last ={16{1'b0}} ;
  logic   [NUM_STRMS-1 :0]                  dmrs_ready;

  logic  [NUM_STRMS-1 :0] [DATA_WIDTH -1 :0]rx_dmrs_data = {16{32'd0}};
  logic  [NUM_STRMS-1 :0]                   rx_dmrs_valid = {16{1'b0}};
  logic  [NUM_STRMS-1 :0]                   rx_dmrs_last ={16{1'b0}};
  logic  [NUM_STRMS-1 :0]                   rx_dmrs_ready;

  logic   [NUM_STRMS-1 :0] [DW_IN - 1:0]    h_tdata ={16{32'd0}};
  logic   [NUM_STRMS-1 :0]                  h_tvalid ={16{1'd0}};
  logic   [NUM_STRMS-1 :0]                  h_tlast = {16{1'd0}};
  logic   [NUM_STRMS-1 :0]                  h_tready; 
  
  logic  [OUT_WIDTH -1 :0 ] noise_stream_data;
  logic                     noise_stream_valid;
  logic                     noise_stream_ready = 1'b0;
  logic                     noise_stream_last ;   

   
   
      Noise_variance_16_streams  #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_A (AXB_IN_A),
      . AXB_IN_REAL(AXB_IN_REAL),
      . AXB_IN_B (AXB_IN_B),
      . A_SQ_IN_A(A_SQ_IN_A),
      . A_SQ_IN_OUT(A_SQ_IN_OUT),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . IN_ACC (IN_ACC),
      . OUT_WIDTH(OUT_WIDTH),
      . OUT_ACC ( OUT_ACC),
      .  MAX_ACC (MAX_ACC),
      . NOISE_AVG_OUT (NOISE_AVG_OUT),
      .NUM_STRMS(NUM_STRMS)
      ) dut(
        .clk(clk),
        .reset_n(reset_n),
        .dmrs_data(dmrs_data),
       .dmrs_valid(dmrs_valid),
       .dmrs_last(dmrs_last),
       .dmrs_ready(dmrs_ready),
       .rx_dmrs_data(rx_dmrs_data),
       .rx_dmrs_valid(rx_dmrs_valid),
       .rx_dmrs_last(rx_dmrs_last),
       .rx_dmrs_ready(rx_dmrs_ready),
       .h_tdata(h_tdata),
       .h_tvalid(h_tvalid),
       .h_tlast(h_tlast),
       .h_tready(h_tready),
       .noise_stream_data(noise_stream_data),
       .noise_stream_valid(noise_stream_valid),
       .noise_stream_ready(noise_stream_ready),
       .noise_stream_last(noise_stream_last)   ,
       .TAF(6'd6),
       .num_layers(3'd2)
    ) ;



   initial begin
        $timeformat(-9, 2, " ns", 20);
        noise_stream_ready = 0;
        reset_task();
        fork  // full throughput test
            // begin
            //     param_write(1);
            //     $display("end of param write");
            // end
            begin
                y_write(1);
                $display("end of y write");
            end
            begin
                h_write(1);
                $display("end of hx write");
            end
            begin
                dmrs_write(1);
                $display("end of dmrs read");
            end
            begin
                noise_pow(1);
                $display("end of noise read");
            end
        join
        $display("info: end of full tput test");
        
    //     repeat (10) @(posedge clk);
    //   //  $finish;
    end

    always #(CLOCK_PERIOD / 2) clk = !clk;
   // reset task
    task automatic reset_task;
        begin
            repeat (3) @(posedge clk);
            reset_n = ~reset_n;
        end
    endtask
    

     task automatic y_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [15:0] [DATA_WIDTH - 1:0] data;
            logic last ; 
            int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
            fp_1 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file0.txt", "r");
            fp_2 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file1.txt", "r");
            fp_3 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file2.txt", "r");
            fp_4 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file3.txt", "r");
            fp_5 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file4.txt", "r");
            fp_6 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file5.txt", "r");
            fp_7 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file6.txt", "r");
            fp_8 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y1/file7.txt", "r");
            fp_9 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file0.txt", "r");
            fp_10 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file1.txt", "r");
            fp_11 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file2.txt", "r");
            fp_12 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file3.txt", "r");
            fp_13 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file4.txt", "r");
            fp_14 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file5.txt", "r");
            fp_15 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file6.txt", "r");
            fp_16 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/y2/file7.txt", "r");

            if (fp_1 == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end 
             wait (reset_n);
            @(posedge clk);
          while (($fscanf(fp_1, "%h,%d", data[0],last) == 2)&&($fscanf(fp_2, "%h", data[1]) == 1)&& 
                   ($fscanf(fp_3, "%h", data[2]) == 1)&&($fscanf(fp_4, "%h", data[3]) == 1)&&
                   ($fscanf(fp_5, "%h", data[4]) == 1)&&($fscanf(fp_6, "%h", data[5]) == 1)&&
                   ($fscanf(fp_7, "%h", data[6]) == 1)&&($fscanf(fp_8, "%h", data[7]) == 1)&&
                   ($fscanf(fp_9, "%h", data[8]) == 1) && ($fscanf(fp_10, "%h", data[9]) == 1) &&
                    ($fscanf(fp_11, "%h", data[10]) == 1)&&   ($fscanf(fp_12, "%h", data[11]) == 1)&&
                   ($fscanf(fp_13, "%h", data[12]) == 1)&&($fscanf(fp_14, "%h", data[13]) == 1)&&
                   ($fscanf(fp_15, "%h", data[14]) == 1)&&($fscanf(fp_16, "%h", data[15]) == 1)) begin
                    
                rx_dmrs_valid <=16'hffff;
                rx_dmrs_data  <= data;
                rx_dmrs_last <= {16{last}} ; 
                @(posedge clk);
                while (!rx_dmrs_ready) @(posedge clk);
                rx_dmrs_valid <= 0;

                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end
        end
    endtask

    task automatic h_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [15:0][DW_IN - 1:0] data;
            logic last ; 
            int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
            string line;   
            fp_1 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_0_expanded.txt", "r");
            fp_2 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_1_expanded.txt", "r");
            fp_3 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_2_expanded.txt", "r");
            fp_4 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_3_expanded.txt", "r");
            fp_5 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_4_expanded.txt", "r");
            fp_6 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_5_expanded.txt", "r");
            fp_7 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_6_expanded.txt", "r");
            fp_8 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h1/file_7_expanded.txt", "r");
            fp_9 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_0_expanded.txt", "r");
            fp_10 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_1_expanded.txt", "r");
            fp_11 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_2_expanded.txt", "r");
            fp_12 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_3_expanded.txt", "r");
            fp_13 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_4_expanded.txt", "r");
            fp_14 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_5_expanded.txt", "r");
            fp_15 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_6_expanded.txt", "r");
            fp_16 = $fopen("/home/vijaya/Downloads/updated/noise_stream/jun_3_test_case/h2/file_7_expanded.txt", "r");

            if (fp_1 == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end 
            // end else begin
            //     // reading the header (1st line)
            //     $fgets(line, fp);
            //     // $display("INFO: csv header: %s", line);
            // end
            wait (reset_n);
            @(posedge clk);
            while (($fscanf(fp_1, "%h,%d", data[0],last) == 2)&&($fscanf(fp_2, "%h", data[1]) == 1)&& 
                   ($fscanf(fp_3, "%h", data[2]) == 1)&&($fscanf(fp_4, "%h", data[3]) == 1)&&
                   ($fscanf(fp_5, "%h", data[4]) == 1)&&($fscanf(fp_6, "%h", data[5]) == 1)&&
                   ($fscanf(fp_7, "%h", data[6]) == 1)&&($fscanf(fp_8, "%h", data[7]) == 1)&&
                   ($fscanf(fp_9, "%h", data[8]) == 1) && ($fscanf(fp_10, "%h", data[9]) == 1) &&
                    ($fscanf(fp_11, "%h", data[10]) == 1)&&   ($fscanf(fp_12, "%h", data[11]) == 1)&&
                   ($fscanf(fp_13, "%h", data[12]) == 1)&&($fscanf(fp_14, "%h", data[13]) == 1)&&
                   ($fscanf(fp_15, "%h", data[14]) == 1)&&($fscanf(fp_16, "%h", data[15]) == 1)) begin
                    
                h_tvalid <= 16'hffff;
                h_tdata  <= data;
                h_tlast <= {16{last}} ; 
                @(posedge clk);
                while (!h_tready) @(posedge clk);
                h_tvalid <= 0;

                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end
        end
    endtask

   

             task automatic dmrs_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DW_DMRS - 1:0] dmrs_data_i;
            logic last;
            int fp;
            string line;
            fp = $fopen("/home/vijaya/Pictures/Vijaya_backup/weight_noise_top/jun_3_test_case/dmrs_seq_jun_3.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
                $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end
            wait (reset_n);
            @(posedge clk);
            while ($fscanf(fp, "%b,%d", dmrs_data_i,last) == 2) begin
                dmrs_valid <= 16'hffff;
                dmrs_data  <= {16{dmrs_data_i}} ; //{dmrs_data[0],dmrs_data[1]};
                dmrs_last  <= {16{last}} ; 
                @(posedge clk); 
                while (!dmrs_ready) @(posedge clk);
                dmrs_valid <= 0;

                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end
        end
    endtask

         task automatic noise_pow;
        input int backpr;
        begin
            int wait_n;
            int fp;
            string line;
            logic rd_last, ref_last;
       
            
            real real_diff, real_rxed, real_expected;

            // fp = $fopen("stim_out.csv", "r");
            // if (fp == 0) begin
            //     $fatal(1, "ERROR: could not open config file");
            // end else begin
            //     // reading the header (1st line)
            //     $fgets(line, fp);
            //     // $display("INFO: csv header: %s", line);
            // end

             wait (reset_n);
             @(posedge clk);
            // while ($fscanf(fp, "%h", expected) == 1) begin
               noise_stream_ready <= 1;
            //     @(posedge clk
        end 
     endtask 
endmodule 


