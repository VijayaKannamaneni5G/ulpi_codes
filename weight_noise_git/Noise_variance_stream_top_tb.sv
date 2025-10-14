`timescale 1ns/1ps
module Noise_variance_stream_top_tb ( ) ; 

  parameter DW_DMRS = 2 ;
  parameter DW_REAL = 16 ;
  parameter DW_IN = DW_REAL * 2 ;
  parameter DATA_WIDTH = 32;
  parameter AXB_IN_REAL = 16;
  parameter A_SQ_OUT_WIDTH = 27;
  parameter OUT_WIDTH = 30 ;
  parameter NOISE_AVG_OUT = 27;
  parameter C_OUT_REAL = 24;
  parameter C_OUT_WIDTH = 48 ;

    logic  clk = 0 ;
    logic  reset_n = 0 ;
    
    logic  [DW_DMRS -1 :0]  dmrs_data = 0 ;
    logic                   dmrs_valid = 0 ;
    logic                   dmrs_last = 0 ;
    logic                   dmrs_ready;

    logic  [DATA_WIDTH -1 :0] rx_dmrs_data = 0 ;
    logic   rx_dmrs_valid = 0 ;
    logic   rx_dmrs_last = 0 ;
    logic  rx_dmrs_ready;

    logic  [DW_IN - 1:0] h_tdata = 0 ;
    logic  h_tvalid = 0 ;
    logic  h_tlast = 0 ;
    logic  h_tready; 

    logic [NOISE_AVG_OUT -1 :0 ] avg_noise_data ; 
    logic  avg_noise_valid ; 
    logic  avg_noise_ready = 0 ;
    logic  avg_noise_last  ; 

             logic  [DW_IN - 1:0] phasor_tdata = 0 ;
      logic                phasor_tvalid = 0 ;
      logic                phasor_tlast  =  0 ;
     logic                phasor_tready ; 


      Noise_variance_stream_top  #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_REAL(AXB_IN_REAL),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . OUT_WIDTH(OUT_WIDTH),
      .  C_OUT_REAL(C_OUT_REAL),
      . C_OUT_WIDTH(C_OUT_WIDTH),
      .NOISE_AVG_OUT(NOISE_AVG_OUT)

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
       .phasor_tdata(phasor_tdata),
       .phasor_tvalid(phasor_tvalid),
       .phasor_tlast(phasor_tlast),
       .phasor_tready(phasor_tready),
       .h_tdata(h_tdata),
       .h_tvalid(h_tvalid),
       .h_tlast(h_tlast),
       .h_tready(h_tready),
       .avg_noise_data(avg_noise_data),
       .avg_noise_valid(avg_noise_valid),
       .avg_noise_ready(avg_noise_ready),
       .avg_noise_last(avg_noise_last)   ,
       .TAF(6)
    ) ;

 parameter CLOCK_PERIOD = 10 ; 
    always #(CLOCK_PERIOD / 2) clk = !clk;

    // reset task
    task automatic reset_task;
        begin
            repeat (3) @(posedge clk);
            reset_n = ~reset_n;
        end
    endtask


    task automatic h_data_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DW_IN - 1:0] data;
            logic last;
            int fp;
            string line;

            fp = $fopen("/home/vijaya/Downloads/weight_noise/jun_3_test_case/h1/file_0_expanded.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
               // $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end
            wait (reset_n);
            @(posedge clk);
            while ($fscanf(fp, "%h,%d", data,last) == 2) begin
                h_tvalid <= 1;
                h_tdata  <= data;
                h_tlast <= last ; 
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

        task automatic dmrs_data_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DW_DMRS - 1:0] dmrs_data_i;
            logic last;
            int fp;
            string line;

            fp = $fopen("/home/vijaya/Downloads/weight_noise/jun_3_test_case/dmrs_seq_jun_3.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
               $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end
            wait (reset_n);
            @(posedge clk);
            while ($fscanf(fp, "%d,%d", dmrs_data_i,last) == 2) begin
                dmrs_valid <= 1;
                dmrs_data  <= dmrs_data_i;
                dmrs_last  <= last ; 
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

    task automatic rx_data_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DATA_WIDTH - 1:0] data;
            logic last;
            int fp;
            string line;

            fp = $fopen("/home/vijaya/Downloads/weight_noise/jun_3_test_case/y1/file0.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
              //  $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end
            wait (reset_n);
            @(posedge clk);
            while ($fscanf(fp, "%h,%d", data,last) == 2) begin
                rx_dmrs_valid <= 1;
                rx_dmrs_data  <= data;
                rx_dmrs_last <= last ; 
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

//  task automatic data_read;
//         input int backpr;
//         begin
//             int wait_n;
//             int fp;
//             string line;
//             wait (reset_n);
//             @(posedge clk);
//                 avg_noise_ready <= 1;
            
//          end
//     endtask
initial begin 
avg_noise_ready <= 0 ; 
#995 
avg_noise_ready <= 1 ; 
end 

  task automatic phasor_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DW_IN - 1:0] data;
            logic last_1 = 0; 
            int fp_1 ; 
            string line;   
            fp_1 = $fopen("/home/vijaya/Downloads/weight_noise/phasor_data.txt", "r");
          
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
            while ($fscanf(fp_1, "%h,%d", data,last_1) == 2) begin  
             // $display("the last is %d",last) ; 
                phasor_tvalid <= 1;
                phasor_tdata  <= data;
                phasor_tlast <= last_1 ; 
                @(posedge clk);
                while (!phasor_tready) @(posedge clk);
                phasor_tvalid <= 0;

                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end
        end
    endtask
initial begin
     reset_task (); 
     fork
        h_data_write(1);
        dmrs_data_write(1);
        rx_data_write(1);
        //data_read(1 );
        phasor_write(1);
     join 
     
end
endmodule 



































