
`timescale 1ns/1ps
module mm_2x8_tb;

    // Parameters

    localparam int NRX = 8;
    localparam int I_H = 4 ; 
    localparam int MAX_LAYERS = 2;
    localparam int DW_INV_REAL = 32;
    localparam int DW_INV = DW_INV_REAL * 2 * MAX_LAYERS * MAX_LAYERS;
    localparam int DW_H_REAL = 16;
    localparam int DW_H = DW_H_REAL * 2 * NRX * MAX_LAYERS;
    localparam int DW_W_REAL = 32;
    localparam int DW_W = DW_W_REAL * 8 * 2 * MAX_LAYERS;
    localparam int CLOCK_PERIOD = 4;

    // Ports
    reg clk = 0;
    reg en = 1;
    reg [DW_INV - 1:0] inv_tdata;
    reg [DW_H - 1:0] h_tdata;
    logic [DW_W_REAL*2 - 1:0] m_tdata[MAX_LAYERS][NRX];
    logic reset_n = 0 ; 
    reg h_tvalid = 0;

    reg inv_tvalid = 0;

    reg m_tvalid ;


    mm_2x8 
    #(
      .NRX(NRX ),
      .MAX_LAYERS(MAX_LAYERS ),
      .DW_INV_REAL(DW_INV_REAL ),
      .DW_INV(DW_INV ),
      .DW_H_REAL(DW_H_REAL ),
      .DW_H(DW_H ),
      .DW_W_REAL(DW_W_REAL ),
      .DW_W (DW_W )
    )
    wn_2x2_2x8_dut (
      .clk (clk ),
      .reset_n(reset_n),
      .en(en),
      .inv_tdata (inv_tdata ),
      .inv_tvalid(inv_tvalid),
      .h_tdata (h_tdata ),
      .h_tvalid(h_tvalid),
      .m_tdata ( m_tdata),
      .m_tvalid (m_tvalid)
    );
  

    int fp;
    string line;

    initial begin
         reset_task(); 
        @(posedge clk);
        fork
        begin
         write_inv(1);
         $display("end of write");
        end
        begin
            write_h(1);
        end 
        // begin
        //     read_data(1);
        //     $display("end of read");
        // end                      
        join     
        $finish;              
    end

    always #(CLOCK_PERIOD / 2) clk = !clk;
    
    task automatic reset_task;
begin
    repeat (3) @(posedge clk);
    reset_n = ~reset_n;
end
endtask 

    // param write task
    task automatic write_inv;
        input int throttle;
        begin
            int fp;
            int wait_n;  // for throttling
            int status;
            string line;
            logic [DW_INV - 1:0] data;

            fp = $fopen("/home/vijaya/Pictures/mmse_4_layers/imse_1.csv", "r");
            if (fp == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
                $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end

            @(posedge clk);
            while ($fscanf(fp, "%h", data) == 1) begin
                inv_tdata <= data;
                inv_tvalid <= 1; 
                @(posedge clk);
                inv_tvalid <= 0;
                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end  // end of while loop
            $fclose(fp);
        end  // end of task begin
    endtask

    // param write task
    task automatic write_h;
        input int throttle;
        begin
            int fp,fp_1;
            int wait_n;  // for throttling
            int status;
		//logic last ;
            string line;
            logic last ; 
            logic [DW_H - 1:0] data;

            fp = $fopen("/home/vijaya/Pictures/mmse_4_layers/layer_2/input_lsb.txt", "r"); 
            fp_1 = $fopen("/home/vijaya/Pictures/mmse_4_layers/layer_2/input_msb.txt", "r"); 
            
            if (fp == 0 && fp_1 == 0) begin
                $fatal(1, "ERROR: could not open config file");
            end else begin
                // reading the header (1st line)
              //  $fgets(line, fp);
                // $display("INFO: csv header: %s", line);
            end

            @(posedge clk);            
            while (($fscanf(fp, "%h,%d", data[255:0],last) == 2) && ($fscanf(fp_1, "%h", data[511:256]) == 1)) begin
                h_tdata <= data;
                h_tvalid <= 1; 
                en <= 1 ; 
                @(posedge clk);
               h_tvalid <= 1;
                wait_n = $urandom % throttle;
                repeat (wait_n) begin
                    @(posedge clk);
                end
            end  // end of while loop
            $fclose(fp);
        end  // end of task begin
    endtask



endmodule
