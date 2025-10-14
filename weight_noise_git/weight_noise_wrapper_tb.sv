`timescale  1ns/1ps 

module weight_noise_wrapper_tb#(parameter case_id = 2);

  parameter DW_DMRS = 2 ;
  parameter DW_REAL = 16 ;
  parameter DW_IN = DW_REAL * 2 ;
  parameter DATA_WIDTH = 32;
  parameter AXB_IN_REAL = 16;
  parameter A_SQ_OUT_WIDTH = 27;
  parameter OUT_WIDTH = 30 ;
  parameter NOISE_AVG_OUT = 27 ;
  parameter C_OUT_REAL = 24;
  parameter C_OUT_WIDTH = 48;
  parameter NOISE_OUT = 32;
  parameter int NUM_STRMS = 16;
  parameter int NRX = 8;
  parameter int MAX_LAYERS = 2;
  parameter int DW_H_REAL = 16;
  parameter int DW_H = DW_H_REAL * 2 * NRX * MAX_LAYERS;
  parameter int DW_W_REAL = 32;
  parameter int I_W = 16;
  parameter int DW_W = DW_W_REAL * 2 * NRX * MAX_LAYERS;
  parameter int DW_NV = 24;
  parameter int I_NV = 8;
  parameter int DW_INV_REAL = 32 ;
  parameter int DW_INV = DW_INV_REAL * 2 *2* MAX_LAYERS ; 


logic  clk = 0 ;
logic reset_n = 0;
logic [5 : 0 ] TAF = 6 ;
logic [2:0] num_layers = 2  ;
 logic  [NUM_STRMS-1 :0] [DW_DMRS -1 :0]  dmrs_data = {16{0}};
 logic  [NUM_STRMS-1 :0]                  dmrs_valid = {16{0}} ;
 logic  [NUM_STRMS-1 :0]                  dmrs_last={16{0}};
 logic  [NUM_STRMS-1 :0]                  dmrs_ready;

 logic [NUM_STRMS-1 :0] [DATA_WIDTH -1 :0]rx_dmrs_data = {16{32'd0}};
 logic [NUM_STRMS-1 :0]                   rx_dmrs_valid = {16{0}};
 logic [NUM_STRMS-1 :0]                   rx_dmrs_last = {16{0}};
 logic [NUM_STRMS-1 :0]                   rx_dmrs_ready;

 logic  [NUM_STRMS-1 :0] [DW_IN - 1:0]    h_tdata = {16{0}};
 logic  [NUM_STRMS-1 :0]                  h_tvalid={16{0}};
 logic  [NUM_STRMS-1 :0]                  h_tlast = {16{0}};
 logic  [NUM_STRMS-1 :0]                  h_tready; 

 logic  [NUM_STRMS-1 :0] [DW_IN - 1:0]    phasor_tdata = {16{0}};
 logic  [NUM_STRMS-1 :0]                  phasor_tvalid = {16{0}};
 logic  [NUM_STRMS-1 :0]                  phasor_tlast = {16{0}};
 logic  [NUM_STRMS-1 :0]                  phasor_tready ; //= {16{0}}; 

 logic [DW_H -1 :0] mmse_h_tdata;
 logic mmse_h_tvalid;
 logic mmse_h_tready;
 logic mmse_h_tlast ; 

    logic [NUM_STRMS - 1 : 0][DATA_WIDTH*2-1:0]m_tdata  ;
      logic [NUM_STRMS -1 :0] m_tvalid   ; 
       logic [NUM_STRMS -1 :0] m_tready  ;  
      logic [NUM_STRMS -1 :0] m_tlast    ;


parameter CLOCK_PERIOD = 10 ; 
     weight_noise_wrapper  #(
      .DW_DMRS (DW_DMRS),
      . DW_REAL (DW_REAL),
      . DW_IN (DW_IN),
      . DATA_WIDTH ( DATA_WIDTH),
      . AXB_IN_REAL(AXB_IN_REAL),
      . A_SQ_OUT_WIDTH(A_SQ_OUT_WIDTH),
      . OUT_WIDTH(OUT_WIDTH),
      . NOISE_AVG_OUT (NOISE_AVG_OUT),
      .NUM_STRMS(NUM_STRMS),
      .C_OUT_REAL(C_OUT_REAL),
      .C_OUT_WIDTH(C_OUT_WIDTH),
      .NOISE_OUT(NOISE_OUT),
      .NRX(NRX) ,
      .MAX_LAYERS(MAX_LAYERS),
      .DW_H_REAL(DW_H_REAL), 
      .DW_H(DW_H),
      .DW_W_REAL(DW_W_REAL),
      .I_W (I_W),
      .DW_W(DW_W),
      .DW_NV(DW_NV),
      .I_NV(I_NV),
      .DW_INV_REAL (DW_INV_REAL),
      .DW_INV (DW_INV)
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
       .phasor_tdata(phasor_tdata),
       .phasor_tvalid(phasor_tvalid),
       .phasor_tlast(phasor_tlast) ,
       .phasor_tready(phasor_tready), 
       .TAF(TAF),
       .num_layers(num_layers),
       .mmse_h_tdata(mmse_h_tdata),
       .mmse_h_tvalid(mmse_h_tvalid),
       .mmse_h_tready(mmse_h_tready),
       .mmse_h_tlast(mmse_h_tlast),
       .m_tdata(m_tdata),
       .m_tvalid(m_tvalid),
       .m_tready(m_tready),
       .m_tlast(m_tlast)
    ) ;


     always #(CLOCK_PERIOD / 2) clk = !clk;
   // reset task
    task automatic reset_task;
        begin
            repeat (3) @(posedge clk);
            reset_n = ~reset_n;
        end
    endtask
initial begin 
    reset_task (); 
    fork
        y_write (1); 
        h_write(1); 
        phasor_write(1);
        dmrs_write(1);
        write_H_data(1);
        read_output_compare(1);
    join 
end 
   task automatic y_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [15:0] [DATA_WIDTH - 1:0] data;
            logic last ; 
            string f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16;
            int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
            f1  = $sformatf("../layer_2_testcase/Testcase%0d/Stream1symb3evendata.txt",case_id);
            f2  = $sformatf("../layer_2_testcase/Testcase%0d/Stream2symb3evendata.txt",case_id);
            f3  = $sformatf("../layer_2_testcase/Testcase%0d/Stream3symb3evendata.txt",case_id);
            f4  = $sformatf("../layer_2_testcase/Testcase%0d/Stream4symb3evendata.txt",case_id);
            f5  = $sformatf("../layer_2_testcase/Testcase%0d/Stream5symb3evendata.txt",case_id);
            f6  = $sformatf("../layer_2_testcase/Testcase%0d/Stream6symb3evendata.txt",case_id);
            f7  = $sformatf("../layer_2_testcase/Testcase%0d/Stream7symb3evendata.txt",case_id);
            f8  = $sformatf("../layer_2_testcase/Testcase%0d/Stream8symb3evendata.txt",case_id);
            f9  = $sformatf("../layer_2_testcase/Testcase%0d/Stream1symb3odddata.txt", case_id);
            f10 = $sformatf("../layer_2_testcase/Testcase%0d/Stream2symb3odddata.txt", case_id);
            f11 = $sformatf("../layer_2_testcase/Testcase%0d/Stream3symb3odddata.txt", case_id);
            f12 = $sformatf("../layer_2_testcase/Testcase%0d/Stream4symb3odddata.txt", case_id);
            f13 = $sformatf("../layer_2_testcase/Testcase%0d/Stream5symb3odddata.txt", case_id);
            f14 = $sformatf("../layer_2_testcase/Testcase%0d/Stream6symb3odddata.txt", case_id);
            f15 = $sformatf("../layer_2_testcase/Testcase%0d/Stream7symb3odddata.txt", case_id);
            f16 = $sformatf("../layer_2_testcase/Testcase%0d/Stream8symb3odddata.txt", case_id);
                  
         fp_1  = $fopen(f1, "r");
         fp_2  = $fopen(f2, "r");
         fp_3  = $fopen(f3, "r");
         fp_4  = $fopen(f4, "r");
         fp_5  = $fopen(f5, "r");
         fp_6  = $fopen(f6, "r");
         fp_7  = $fopen(f7, "r");
         fp_8  = $fopen(f8, "r");
         fp_9  = $fopen(f9, "r");
         fp_10 = $fopen(f10, "r");
         fp_11 = $fopen(f11, "r");
         fp_12 = $fopen(f12, "r");
         fp_13 = $fopen(f13, "r");
         fp_14 = $fopen(f14, "r");
         fp_15 = $fopen(f15, "r");
         fp_16 = $fopen(f16, "r");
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
            string f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16;
            int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
            f1  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr1cdm1symb1.txt", case_id);
            f2  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr2cdm1symb1.txt", case_id);
            f3  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr3cdm1symb1.txt", case_id);
            f4  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr4cdm1symb1.txt", case_id);
            f5  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr5cdm1symb1.txt", case_id);
            f6  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr6cdm1symb1.txt", case_id);
            f7  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr7cdm1symb1.txt", case_id);
            f8  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr8cdm1symb1.txt", case_id);
            f9  = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr1cdm2symb1.txt", case_id);
            f10 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr2cdm2symb1.txt", case_id);
            f11 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr3cdm2symb1.txt", case_id);
            f12 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr4cdm2symb1.txt", case_id);
            f13 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr5cdm2symb1.txt", case_id);
            f14 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr6cdm2symb1.txt", case_id);
            f15 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr7cdm2symb1.txt", case_id);
            f16 = $sformatf("../layer_2_testcase/Testcase%0d/combinedchanStr8cdm2symb1.txt", case_id);

        
         fp_1  = $fopen(f1, "r");
         fp_2  = $fopen(f2, "r");
         fp_3  = $fopen(f3, "r");
         fp_4  = $fopen(f4, "r");
         fp_5  = $fopen(f5, "r");
         fp_6  = $fopen(f6, "r");
         fp_7  = $fopen(f7, "r");
         fp_8  = $fopen(f8, "r");
         fp_9  = $fopen(f9, "r");
         fp_10 = $fopen(f10, "r");
         fp_11 = $fopen(f11, "r");
         fp_12 = $fopen(f12, "r");
         fp_13 = $fopen(f13, "r");
         fp_14 = $fopen(f14, "r");
         fp_15 = $fopen(f15, "r");
         fp_16 = $fopen(f16, "r");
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


  task automatic phasor_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DW_IN - 1:0] data[2];
            logic last_1 = 0; 
            int fp_1,fp_2 ; 
            string f1,f2 ; 
            string line;   
            f1 = $sformatf("../layer_2_testcase/Testcase%0d/TOCvector_symb1_even.txt",case_id);
            f2 =  $sformatf("../layer_2_testcase/Testcase%0d/TOCvector_symb1_odd.txt",case_id);
            fp_1 = $fopen(f1,"r") ; 
            fp_2 = $fopen(f2,"r") ; 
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
             while (($fscanf(fp_1, "%h,%d", data[0],last_1) == 2)&&($fscanf(fp_2, "%h", data[1]) == 1)) begin 
             // $display("the last is %d",last) ; 
                phasor_tvalid <= 16'hffff;
                phasor_tdata[7:0]  <= {8{data[0]}} ;
                 phasor_tdata[15:8]  <= {8{data[1]}} ;
                phasor_tlast <= {16{last_1}} ; 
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

     task automatic dmrs_write;
        input int throttle;
        begin
            int wait_n;  // for throttling
            logic [DW_DMRS - 1:0] dmrs_data_i;
            logic last;
            int fp;
            string f1 ; 
            string line;
            f1  = $sformatf("../layer_2_testcase/Testcase%0d/DMRSseq_1_pos3.txt", case_id);
            fp = $fopen(f1, "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
              //  $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end
            wait (reset_n);
            @(posedge clk);
            while ($fscanf(fp, "%b,%d", dmrs_data_i,last) == 2) begin
                dmrs_valid <= 16'hffff;
                dmrs_data  <= {16{dmrs_data_i[0],dmrs_data_i[1]}};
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
task automatic write_H_data;
input int throttle;
begin
    int fp_lsb;
    int fp_msb;
    int wait_n;  // for throttling
    int status;
    int last ; 
    string line;
    logic [511:0] data_1 ; 
    logic [31 :0] data[15:0];
    //lsb filelist
         int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
         string f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16;
         f1  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr1layer1symb1.txt", case_id);
         f2  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr2layer1symb1.txt", case_id);
         f3  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr3layer1symb1.txt", case_id);
         f4  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr4layer1symb1.txt", case_id);
         f5  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr5layer1symb1.txt", case_id);
         f6  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr6layer1symb1.txt", case_id);
         f7  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr7layer1symb1.txt", case_id);
         f8  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr8layer1symb1.txt", case_id);
         f9  = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr1layer3symb1.txt", case_id);
         f10 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr2layer3symb1.txt", case_id);
         f11 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr3layer3symb1.txt", case_id);
         f12 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr4layer3symb1.txt", case_id);
         f13 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr5layer3symb1.txt", case_id);
         f14 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr6layer3symb1.txt", case_id);
         f15 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr7layer3symb1.txt", case_id);
         f16 = $sformatf("../layer_2_testcase/Testcase%0d/ChnlEstmStr8layer3symb1.txt", case_id);

         fp_1  = $fopen(f1, "r");
         fp_2  = $fopen(f2, "r");
         fp_3  = $fopen(f3, "r");
         fp_4  = $fopen(f4, "r");
         fp_5  = $fopen(f5, "r");
         fp_6  = $fopen(f6, "r");
         fp_7  = $fopen(f7, "r");
         fp_8  = $fopen(f8, "r");
         fp_9  = $fopen(f9, "r");
         fp_10 = $fopen(f10, "r");
         fp_11 = $fopen(f11, "r");
         fp_12 = $fopen(f12, "r");
         fp_13 = $fopen(f13, "r");
         fp_14 = $fopen(f14, "r");
         fp_15 = $fopen(f15, "r");
         fp_16 = $fopen(f16, "r");

    // fp_lsb = $fopen("../layer_2/input_lsb.txt", "r");
    // if (fp_lsb == 0) begin
    //     $fatal(1, "ERROR: could not open config file");
    // end else begin
    //   //  reading the header (1st line)
    //    // $fgets(line, fp_lsb);
    //    // $display("INFO: csv header: %s", line);
    // end
    // //msb filelist
    // fp_msb = $fopen("../layer_2/input_msb.txt", "r");
    // if (fp_msb == 0) begin
    //     $fatal(1, "ERROR: could not open config file");
    // end else begin
    //     // reading the header (1st line)
    //    //  $fgets(line, fp_msb);
    //     // $display("INFO: csv header: %s", line);
    // end
    @(posedge clk);
    while (($fscanf(fp_1, "%h,%0d", data[0],last) == 2)&&($fscanf(fp_2, "%h", data[1]) == 1) &&
                   ($fscanf(fp_3, "%h", data[2]) == 1)&&($fscanf(fp_4, "%h", data[3]) == 1)&&
                   ($fscanf(fp_5, "%h", data[4]) == 1)&&($fscanf(fp_6, "%h", data[5]) == 1)&&
                   ($fscanf(fp_7, "%h", data[6]) == 1)&&($fscanf(fp_8, "%h", data[7]) == 1)&&
                   ($fscanf(fp_9, "%h", data[8]) == 1)&&($fscanf(fp_10, "%h", data[9]) == 1)&& 
                   ($fscanf(fp_11, "%h", data[10]) == 1)&&($fscanf(fp_12, "%h", data[11]) == 1)&&
                   ($fscanf(fp_13, "%h", data[12]) == 1)&&($fscanf(fp_14, "%h", data[13]) == 1)&&
                   ($fscanf(fp_15, "%h", data[14]) == 1)&&($fscanf(fp_16, "%h", data[15]) == 1)) begin
                    
        mmse_h_tdata <={data[15],data[14],data[13],data[12],data[11],data[10],data[9],data[8],data[7],data[6],data[5],data[4],data[3],data[2],data[1],data[0]};  
        //mmse_h_tdata <= {256'd0,data[7],data[6],data[5],data[4],data[3],data[2],data[1],data[0]};  
        mmse_h_tvalid <= 1;
        mmse_h_tlast <= last ; 
        @(posedge clk);
               
            while (!mmse_h_tready) @(posedge clk);
            mmse_h_tvalid <= 0;
      
        wait_n = $urandom % throttle;
        repeat (wait_n) begin
            @(posedge clk);
        end
    end  // end of while loop
    $fclose(fp_lsb);
    $fclose(fp_msb);
end  // end of task begin
endtask

    real diff1_re=0,diff2_re,diff3_re,diff4_re,diff5_re,diff6_re,diff7_re,diff8_re,diff1_im=0,diff2_im,diff3_im,diff4_im,diff5_im,diff6_im,diff7_im,diff8_im;
    real diff_sq1=0,diff_sq2,diff_sq3,diff_sq4,diff_sq5,diff_sq6,diff_sq7,diff_sq8;
    real nmse;
    real diff9_re,diff10_re,diff11_re,diff12_re,diff13_re,diff14_re,diff15_re,diff16_re,diff9_im,diff10_im,diff11_im,diff12_im,diff13_im,diff14_im,diff15_im,diff16_im;
    real diff_sq9,diff_sq10,diff_sq11,diff_sq12,diff_sq13,diff_sq14,diff_sq15,diff_sq16;

        real diff_sq=0,data_sq=0;


task automatic read_output_compare(input int throttle); 
begin 
    int wait_n ; 
    string f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16;
    string rf1,rf2,rf3,rf4,rf5,rf6,rf7,rf8,rf9,rf10,rf11,rf12,rf13,rf14,rf15,rf16;
    int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
    int fp1,fp2,fp3,fp4,fp5,fp6,fp7,fp8,fp9,fp10,fp11,fp12,fp13,fp14,fp15,fp16;
    int count ; 
    string line ; 
    logic signed [31:0] data_imag [15:0];
    logic signed [31:0] data_real [15:0];


   rf1 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str1symb1.txt", case_id);
   rf2 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str2symb1.txt", case_id);
   rf3 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str3symb1.txt", case_id);
   rf4 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str4symb1.txt", case_id);
   rf5 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str5symb1.txt", case_id);
   rf6 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str6symb1.txt", case_id);
   rf7 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str7symb1.txt", case_id);
   rf8 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer1str8symb1.txt", case_id);
   rf9 =  $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str1symb1.txt", case_id);
   rf10 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str2symb1.txt", case_id);
   rf11 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str3symb1.txt", case_id);
   rf12 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str4symb1.txt", case_id);
   rf13 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str5symb1.txt", case_id);
   rf14 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str6symb1.txt",case_id); 
   rf15 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str7symb1.txt", case_id);
   rf16 = $sformatf("../layer_2_testcase/Testcase%0d/mmse_wt_layer2str8symb1.txt",case_id);
   
  


   fp1 = $fopen(rf1, "r");
   fp2 = $fopen(rf2, "r");
   fp3 = $fopen(rf3, "r");
   fp4 = $fopen(rf4, "r");
   fp5 = $fopen(rf5, "r");
   fp6 = $fopen(rf6, "r");
   fp7 = $fopen(rf7, "r");
   fp8 = $fopen(rf8, "r");
   fp9 = $fopen(rf9, "r");
   fp10 = $fopen(rf10, "r");
   fp11 = $fopen(rf11, "r");
   fp12 = $fopen(rf12, "r");
   fp13 = $fopen(rf13, "r");
   fp14 = $fopen(rf14, "r");
   fp15 = $fopen(rf15, "r");
   fp16 = $fopen(rf16, "r");

   if (fp1 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
   
   if (fp2 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
  
   if (fp3 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
 
   if (fp4 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
 
   if (fp5 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
  
   if (fp6 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
 
   if (fp7 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp8 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
  
   if (fp9 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
 
   if (fp10 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp11 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp12 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp13 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp14 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 
 
   if (fp15 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end
   if (fp16 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   f1 = $sformatf("../layer_2_testcase/Testcase%0d/final_str1.txt", case_id);
   f2 = $sformatf("../layer_2_testcase/Testcase%0d/final_str2.txt", case_id);
   f3 = $sformatf("../layer_2_testcase/Testcase%0d/final_str3.txt", case_id);
   f4 = $sformatf("../layer_2_testcase/Testcase%0d/final_str4.txt", case_id);
   f5 = $sformatf("../layer_2_testcase/Testcase%0d/final_str5.txt", case_id);
   f6 = $sformatf("../layer_2_testcase/Testcase%0d/final_str6.txt", case_id);
   f7 = $sformatf("../layer_2_testcase/Testcase%0d/final_str7.txt", case_id);
   f8 = $sformatf("../layer_2_testcase/Testcase%0d/final_str8.txt", case_id);
   f9 = $sformatf("../layer_2_testcase/Testcase%0d/final_str9.txt", case_id);
   f10 = $sformatf("../layer_2_testcase/Testcase%0d/final_str10.txt", case_id);
   f11 = $sformatf("../layer_2_testcase/Testcase%0d/final_str11.txt", case_id);
   f12 = $sformatf("../layer_2_testcase/Testcase%0d/final_str12.txt", case_id);
   f13 = $sformatf("../layer_2_testcase/Testcase%0d/final_str13.txt", case_id);
   f14 = $sformatf("../layer_2_testcase/Testcase%0d/final_str14.txt", case_id);
   f15 = $sformatf("../layer_2_testcase/Testcase%0d/final_str15.txt", case_id);
   f16 = $sformatf("../layer_2_testcase/Testcase%0d/final_str16.txt", case_id);

   fp_1 = $fopen(f1, "w");
   fp_2 = $fopen(f2, "w");
   fp_3 = $fopen(f3, "w");
   fp_4 = $fopen(f4, "w");
   fp_5 = $fopen(f5, "w");
   fp_6 = $fopen(f6, "w");
   fp_7 = $fopen(f7, "w");
   fp_8 = $fopen(f8, "w");
   fp_9 = $fopen(f9, "w");
   fp_10 = $fopen(f10, "w");
   fp_11 = $fopen(f11, "w");
   fp_12 = $fopen(f12, "w");
   fp_13 = $fopen(f13, "w");
   fp_14 = $fopen(f14, "w");
   fp_15 = $fopen(f15, "w");
   fp_16 = $fopen(f16, "w");


   if (fp_1 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_2 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_3 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_4 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_5 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_6 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_7 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_8 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_9 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_10 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_11 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_12 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_13 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_14 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_15 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   if (fp_16 == 0) begin
      $fatal(1, "ERROR: could not open reference file");
   end 

   wait(reset_n) ; 
    @(posedge clk) ; 
    while (($fscanf(fp1, "%h", {data_imag[0],data_real[0]}) == 1)&&($fscanf(fp2, "%h", {data_imag[1],data_real[1]}) == 1)&& 
                   ($fscanf(fp3, "%h", {data_imag[2],data_real[2]}) == 1)&&($fscanf(fp4, "%h", {data_imag[3],data_real[3]}) == 1)&&
                   ($fscanf(fp5, "%h", {data_imag[4],data_real[4]}) == 1)&&($fscanf(fp6, "%h", {data_imag[5],data_real[5]}) == 1)&&
                   ($fscanf(fp7, "%h", {data_imag[6],data_real[6]}) == 1)&&($fscanf(fp8, "%h", {data_imag[7],data_real[7]}) == 1)&&
                   ($fscanf(fp9, "%h", {data_imag[8],data_real[8]}) == 1)&&($fscanf(fp10, "%h", {data_imag[9],data_real[9]}) == 1)&& 
                   ($fscanf(fp11, "%h", {data_imag[10],data_real[10]}) == 1)&&($fscanf(fp12, "%h", {data_imag[11],data_real[11]}) == 1)&&
                   ($fscanf(fp13, "%h", {data_imag[12],data_real[12]}) == 1)&&($fscanf(fp14, "%h", {data_imag[13],data_real[13]}) == 1)&&
                   ($fscanf(fp15, "%h", {data_imag[14],data_real[14]}) == 1)&&($fscanf(fp16, "%h", {data_imag[15],data_real[15]}) == 1)) begin
       @(posedge clk); 
       while(~m_tvalid) @(posedge clk ) ; 
         if((m_tready && m_tvalid ) ) begin 
             diff1_im = $signed (data_imag[0])  - $signed(m_tdata[0][63:32]) ;
             diff2_im = $signed (data_imag[1])  - $signed(m_tdata[1][63:32]) ;
             diff3_im = $signed (data_imag[2])  - $signed(m_tdata[2][63:32]) ;
             diff4_im = $signed (data_imag[3])  - $signed(m_tdata[3][63:32]) ;
             diff5_im = $signed (data_imag[4])  - $signed(m_tdata[4][63:32]) ;
             diff6_im = $signed (data_imag[5])  - $signed(m_tdata[5][63:32]) ;
             diff7_im = $signed (data_imag[6])  - $signed(m_tdata[6][63:32]) ;
             diff8_im = $signed (data_imag[7])  - $signed(m_tdata[7][63:32]) ;

             diff1_re = $signed (data_real[0])  -  $signed(m_tdata[0][31:0]) ;
             diff2_re = $signed (data_real[1])  -  $signed(m_tdata[1][31:0]) ;
             diff3_re = $signed (data_real[2])  -  $signed(m_tdata[2][31:0]) ;
             diff4_re = $signed (data_real[3])  -  $signed(m_tdata[3][31:0]) ;
             diff5_re = $signed (data_real[4])  -  $signed(m_tdata[4][31:0]) ;
             diff6_re = $signed (data_real[5])  -  $signed(m_tdata[5][31:0]) ;
             diff7_re = $signed (data_real[6])  -  $signed(m_tdata[6][31:0]) ;
             diff8_re = $signed (data_real[7])  -  $signed(m_tdata[7][31:0]) ;


             diff_sq1 = diff_sq1+(real'(diff1_re) * real'(diff1_re)) + (real'(diff1_im) * real'(diff1_im)); 
             data_sq  = data_sq+ (real'(data_imag[0])*real'(data_imag[0])) + (real'(data_real[0]) * real'(data_real[0]));
             diff_sq2 = (real'(diff2_re) * real'(diff2_re)) + (real'(diff2_im) * real'(diff2_im)); 
             diff_sq3 = (real'(diff3_re) * real'(diff3_re)) + (real'(diff3_im) * real'(diff3_im)); 
             diff_sq4 = (real'(diff4_re) * real'(diff4_re)) + (real'(diff4_im) * real'(diff4_im)); 
             diff_sq5 = (real'(diff5_re) * real'(diff5_re)) + (real'(diff5_im) * real'(diff5_im)); 
             diff_sq6 = (real'(diff6_re) * real'(diff6_re)) + (real'(diff6_im) * real'(diff6_im)); 
             diff_sq7 = (real'(diff7_re) * real'(diff7_re)) + (real'(diff7_im) * real'(diff7_im)); 
             diff_sq8 = (real'(diff8_re) * real'(diff8_re)) + (real'(diff8_im) * real'(diff8_im)); 

            //$display("stream1 info start");$
            // if(diff_sq1 < 1e-6) begin 
                count = count + 1 ; 
              $fdisplay(fp_1," %d,%h,%h\n",count,{data_imag[0],data_real[0]},m_tdata[0] ) ; 
             $fdisplay(fp_2," %d,%h,%h\n",count,{data_imag[1],data_real[1]},m_tdata[1] ) ;   
             $fdisplay(fp_3," %d,%h,%h\n",count,{data_imag[2],data_real[2]},m_tdata[2] ) ;   
             $fdisplay(fp_4," %d,%h,%h\n",count,{data_imag[3],data_real[3]},m_tdata[3] ) ; 
             $fdisplay(fp_5," %d,%h,%h\n",count,{data_imag[4],data_real[4]},m_tdata[4] ) ;   
             $fdisplay(fp_6," %d,%h,%h\n",count,{data_imag[5],data_real[5]},m_tdata[5] ) ;   
             $fdisplay(fp_7," %d,%h,%h\n",count,{data_imag[6],data_real[6]},m_tdata[6] ) ; 
             $fdisplay(fp_8," %d,%h,%h\n",count,{data_imag[7],data_real[7]},m_tdata[7] ) ;   
             $fdisplay(fp_9," %d,%h,%h\n",count,{data_imag[8],data_real[8]},m_tdata[8] ) ;  
             $fdisplay(fp_10," %d,%h,%h\n",count,{data_imag[9],data_real[9]},m_tdata[9] ) ; 
             $fdisplay(fp_11," %d,%h,%h\n",count,{data_imag[10],data_real[10]},m_tdata[10] ) ;   
             $fdisplay(fp_12," %d,%h,%h\n",count,{data_imag[11],data_real[11]},m_tdata[11] ) ;   
             $fdisplay(fp_13," %d,%h,%h\n",count,{data_imag[12],data_real[12]},m_tdata[12] ) ;  
             $fdisplay(fp_14," %d,%h,%h\n",count,{data_imag[13],data_real[13]},m_tdata[13] ) ; 
             $fdisplay(fp_15," %d,%h,%h\n",count,{data_imag[14],data_real[14]},m_tdata[14] ) ;   
             $fdisplay(fp_16," %d,%h,%h\n",count,{data_imag[15],data_real[15]},m_tdata[15] ) ;   
   
        end 
        else begin 
            $display("no valid data\n");
            //$stop ; 
        end 
        wait_n = $urandom % throttle ; 
        repeat(wait_n)begin 
            @(posedge clk); 
        end 
    end 
    $display("THE NMSE is %7.15f is\n",nmse) ; 
    nmse = diff_sq1/data_sq ; 
    $display("THE NMSE is %7.15f is\n",nmse) ; 
    $finish;
end 


endtask

initial begin 
    m_tready = 16'd0 ; 
    #10
    m_tready = 16'hffff ; 
  
    
    // m_tready = 0 ; 
    // #10 
    // m_tready = 1 ; 
   // #200 
    // m_tready = 0 ; 
    // #100 
    // m_tready = 1 ; 
end 

endmodule 
