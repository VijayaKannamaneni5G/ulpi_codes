`timescale  1ns/1ps
module noise_variance_16_streams_tb #(parameter case_id = 2);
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
  parameter NOISE_OUT = 32 ; 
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

  logic  [NUM_STRMS-1 :0] [DW_IN - 1:0]    phasor_tdata  = {16{32'd0}};  
  logic  [NUM_STRMS-1 :0]                  phasor_tvalid = {16{1'd0}};
  logic  [NUM_STRMS-1 :0]                  phasor_tlast  = {16{1'd0}}; 
  logic  [NUM_STRMS-1 :0]                  phasor_tready ; 
  logic  signed [NOISE_OUT -1 :0 ] noise_stream_data;
  logic                     noise_stream_valid;
  logic                     noise_stream_ready = 1'b0;
  logic                     noise_stream_last ;   

   
   
      noise_variance_16_streams  #(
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
      .NOISE_OUT(NOISE_OUT)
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
            begin 
                phasor_write(1) ; 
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
            string f1,f2,f3,f4,f5,f6,f7,f8,f9,f10,f11,f12,f13,f14,f15,f16;
            int fp_1,fp_2,fp_3,fp_4,fp_5,fp_6,fp_7,fp_8,fp_9,fp_10,fp_11,fp_12,fp_13,fp_14,fp_15,fp_16;
           // /home/vijaya/Downloads/weight_noise/layer_2_testcase/Testcase_14/Stream1symb3evendata.txt
            f1  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream1symb3evendata.txt",case_id);
            f2  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream2symb3evendata.txt",case_id);
            f3  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream3symb3evendata.txt",case_id);
            f4  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream4symb3evendata.txt",case_id);
            f5  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream5symb3evendata.txt",case_id);
            f6  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream6symb3evendata.txt",case_id);
            f7  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream7symb3evendata.txt",case_id);
            f8  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream8symb3evendata.txt",case_id);
            f9  = $sformatf("../layer_2_testcase/Testcase_%0d/Stream1symb3odddata.txt", case_id);
            f10 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream2symb3odddata.txt", case_id);
            f11 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream3symb3odddata.txt", case_id);
            f12 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream4symb3odddata.txt", case_id);
            f13 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream5symb3odddata.txt", case_id);
            f14 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream6symb3odddata.txt", case_id);
            f15 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream7symb3odddata.txt", case_id);
            f16 = $sformatf("../layer_2_testcase/Testcase_%0d/Stream8symb3odddata.txt", case_id);
                  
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
            f1  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr1cdm1symb1.txt", case_id);
            f2  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr2cdm1symb1.txt", case_id);
            f3  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr3cdm1symb1.txt", case_id);
            f4  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr4cdm1symb1.txt", case_id);
            f5  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr5cdm1symb1.txt", case_id);
            f6  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr6cdm1symb1.txt", case_id);
            f7  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr7cdm1symb1.txt", case_id);
            f8  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr8cdm1symb1.txt", case_id);
            f9  = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr1cdm2symb1.txt", case_id);
            f10 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr2cdm2symb1.txt", case_id);
            f11 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr3cdm2symb1.txt", case_id);
            f12 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr4cdm2symb1.txt", case_id);
            f13 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr5cdm2symb1.txt", case_id);
            f14 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr6cdm2symb1.txt", case_id);
            f15 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr7cdm2symb1.txt", case_id);
            f16 = $sformatf("../layer_2_testcase/Testcase_%0d/combinedchanStr8cdm2symb1.txt", case_id);

        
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
            f1 = $sformatf("../layer_2_testcase/Testcase_%0d/TOCvector_symb1_even.txt",case_id);
            f2 =  $sformatf("../layer_2_testcase/Testcase_%0d/TOCvector_symb1_odd.txt",case_id);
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
            f1  = $sformatf("../layer_2_testcase/Testcase_%0d/DMRSseq_1_pos3.txt", case_id);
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

    // initial begin 
    //     noise_stream_ready <= 0 ; 
    //    #10
    //     noise_stream_ready <= 1 ; 

    // end 
    //      task automatic noise_pow;
    //     input int backpr;
    //     begin
    //         int wait_n,fp;
    //         string line;
    //         logic rd_last, ref_last;
       

	// 	 string f1;
            
    //         fp = $fopen("/home/vijaya/Downloads/weight_noise/noise_testcase_1.txt","w");
    //          if (fp == 0) begin
    //              $fatal(1, "ERROR: could not open config file");
    //          //end else begin
    //              // reading the header (1st line)
    //              //$fgets(line, fp);
    //         //     // $display("INFO: csv header: %s", line);
    //          end

    //          while(1)
    //  		 begin
    //  		 	noise_stream_ready<=1;
    //    			 @(posedge clk);
    //     		if (noise_stream_valid)
    //    				 begin
    //       			$fwrite(fp,"%h\n", noise_stream_data);

    //       			if (noise_stream_last)
    //       			begin

    //       			noise_stream_ready=0;
	// 			@(posedge clk);
	// 			@(posedge clk);
	// 			@(posedge clk);
	// 			$stop();
    //         			break;

    //       			end
    //     			end
    //   			end

    //  	 $fclose(fp);
    //     end 
    //  endtask 
    real   diff= 0 ; 
    real   nmse = 0 ; 
    real  diff_sq = 0 ; 
    real   data_sq = 0 ; 
task  noise_pow ; 
 input int throttle ; 
begin 
    int wait_n ; 
    logic signed  [31:0] data ;  
    int fp ;
    int count ; 
    string line,f1 ; 
   f1  = $sformatf("../layer_2_testcase/Testcase_%0d/noiseVar_symb1.txt", case_id);
   fp = $fopen(f1,"r") ;
   if (fp == 0) begin
      $fatal(1, "ERROR: could not open config file");
   end 
   wait(reset_n) ; 
    @(posedge clk) ; 
   while(($fscanf(fp,"%h",data) ==1 )) begin 
       noise_stream_ready <= 1 ; 
       @(posedge clk); 
       while(~noise_stream_valid) @(posedge clk ) ; 
       noise_stream_ready <= 0 ; 
         if((noise_stream_ready && noise_stream_valid ) ) begin 
             diff = data - noise_stream_data ;
             diff_sq = diff_sq +(real'(diff) * real'(diff)) ; 
             data_sq =  data_sq + (real'(data )* real'(data)) ; 
             if(diff <= 2) begin 
                count <= count + 1 ; 
             $display("matched count :%d,data :%h, nosie_data :%h\n",count,data,noise_stream_data ) ;      
             $display("the diff is %f\n",diff);  
            end 
            else begin 
                count <= count + 1 ; 
                 $display("not matched count :%d,data :%h, nosie_data :%h\n",count,data,noise_stream_data ) ; 
                   $display("the diff is %f\n",diff);  
               $stop ; 
            end 
        end 
        else begin 
            $display("no valid data\n");
            $stop ; 
        end 
        wait_n = $urandom % throttle ; 
        repeat(wait_n)begin 
            @(posedge clk); 
        end 
    end 
    nmse = diff_sq/data_sq ; 
    $display("the nmse is %7.15f is",nmse) ; 
end 
endtask
 endmodule 


