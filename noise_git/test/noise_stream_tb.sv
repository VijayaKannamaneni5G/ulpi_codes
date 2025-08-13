 `timescale 1ns/1ps
 module noise_stream_tb () ; 

  parameter DW_DMRS = 2 ; 
  parameter DW_REAL = 16 ;
  parameter DW_IN = DW_REAL * 2 ;
  parameter DATA_WIDTH = 32;
  parameter AXB_IN_A = 4;
  parameter AXB_IN_REAL = 16;
  parameter AXB_IN_B = 1 ;
  parameter A_SQ_IN_A = 5;
  parameter A_SQ_IN_OUT = 8 ;
  parameter A_SQ_OUT_WIDTH = 21 ;
  parameter IN_ACC = 8;
  parameter OUT_WIDTH = 24 ;
  parameter OUT_ACC = 11;
  parameter  MAX_ACC = 24 ; 


    logic  clk = 0 ;
    logic  reset_n = 0 ;
    
    logic  [DW_DMRS -1 :0]  dmrs_data;
    logic                   dmrs_valid;
    logic                   dmrs_last;
    logic                  dmrs_ready;

    logic  [DATA_WIDTH -1 :0] rx_dmrs_data;
    logic   rx_dmrs_valid;
    logic   rx_dmrs_last;
    logic  rx_dmrs_ready;

    logic  [DW_IN - 1:0] h_tdata;
    logic  h_tvalid;
    logic  h_tlast ;
    logic  h_tready; 

     logic [OUT_WIDTH -1 :0 ] noise_data;
     logic  noise_valid;
      logic  noise_ready;
     logic  noise_last ; 
    
    
    noise_stream #(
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
      .  MAX_ACC (MAX_ACC)
    ) DUT(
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
       .noise_data(noise_data),
       .noise_valid(noise_valid),
       .noise_ready(noise_ready),
       .noise_last(noise_last),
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

            fp = $fopen("/home/vijaya/Downloads/updated/noise_stream/h_file0.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
                $fgets(line, fp);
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

            fp = $fopen("/home/vijaya/Downloads/updated/noise_stream/dmrs_data.csv", "r");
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

            fp = $fopen("/home/vijaya/Downloads/updated/noise_stream/c_file0.txt", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
                $fgets(line, fp);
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

 task automatic data_read;
        input int backpr;
        begin
            int wait_n;
            int fp;
            string line;
            wait (reset_n);
            @(posedge clk);
                noise_ready <= 1;
            
         end
    endtask


initial begin
     reset_task (); 
     fork
        h_data_write(1);
        dmrs_data_write(1);
        rx_data_write(1);
        data_read(1 );
     join 
     
end
endmodule 
