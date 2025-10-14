`timescale  1ns/1ps

module mse_4_layers_tb (); 


parameter MAX_LAYERS = 4;
parameter NRX = 8 ;
parameter DW_H_REAL = 16;
parameter DW_H = DW_H_REAL * 2;
parameter  DW_IN_WIDTH = DW_H * MAX_LAYERS *  NRX ;
parameter DW_HH = DW_H * 8  ; 
parameter DW_NOISE = 24 ; 


reg clk  = 0 ;
reg reset_n = 0 ;
 logic [2:0         ]num_layers = 2;
 logic [DW_IN_WIDTH- 1 :0] s_data = 0 ;
 logic               s_valid = 0;
 logic [23:0] noise_data  = 0  ;
 logic              noise_valid  = 0 ; 
 logic  [DW_IN_WIDTH - 1 :0] hh_data; 
 logic                hh_valid; 



always #5 clk = ~clk;
task automatic reset_task();
begin
    repeat(10)@(posedge clk);
    reset_n = !reset_n;
end
endtask


mse_4_layers #(
    .MAX_LAYERS(MAX_LAYERS),
    .NRX(NRX),
    .DW_H_REAL(DW_H_REAL),
    .DW_H(DW_H),
    .DW_HH(DW_HH),
    .DW_IN_WIDTH(DW_IN_WIDTH)
)dut 
(
    .clk(clk),
    .reset_n(reset_n),
    .num_layers(4),
    .s_data(s_data),
   .s_valid(s_valid),
   .noise_data(noise_data),
   .noise_valid(noise_valid),
   .hh_data(hh_data),
   .hh_valid(hh_valid)
) ; 


task automatic write_H_data;
input int throttle;
begin
    int fp_lsb;
    int fp_msb;
    int wait_n;  // for throttling
    int status;
    int last ; 
    string line;
    logic [DW_IN_WIDTH - 1:0] data;
    //lsb filelist
    fp_lsb = $fopen("/home/vijaya/Pictures/mmse_4_layers/layer_2/input_lsb.txt", "r");
    if (fp_lsb == 0) begin
        $fatal(1, "ERROR: could not open config file");
    end else begin
    end
    //msb filelist
    fp_msb = $fopen("/home/vijaya/Pictures/mmse_4_layers/layer_2/input_msb.txt", "r");
    if (fp_msb == 0) begin
        $fatal(1, "ERROR: could not open config file");
    end else begin

    end
    @(posedge clk); 
    while ($fscanf(fp_lsb, "%h", data)  ==1 ) begin // && ($fscanf(fp_msb, "%h", data[511:256])  ==1 )) begin
        s_data <= data   ;
        s_valid <= 1;
         @(posedge clk);
            s_valid <= 0;
      
        wait_n = $urandom % throttle;
        repeat (wait_n) begin
            @(posedge clk);
        end
    end  // end of while loop
    $fclose(fp_lsb);
    $fclose(fp_msb);
end  // end of task begin
endtask

task automatic write_Noise_data;
input int throttle;
begin
    int fp_n;
    int wait_n;  // for throttling
    int status;
    string line;
    logic [24 - 1:0] data_noise;

    fp_n = $fopen("/home/vijaya/Pictures/mmse_4_layers/layer_2/noise_pow.csv", "r");
    if (fp_n == 0) begin
        $fatal(1, "ERROR: could not open config file");
    end else begin
        // reading the header (1st line)
        $fgets(line, fp_n);
        // $display("INFO: csv header: %s", line);
    end

    @(posedge clk);
    while ($fscanf(fp_n, "%h", data_noise) == 1) begin
        noise_data <= data_noise;
        noise_valid <= 1;
        @(posedge clk);       
            noise_valid <= 0;

        wait_n = $urandom % throttle;
     
        repeat (wait_n) begin
            @(posedge clk);
        end
    end  // end of while loop
    $fclose(fp_n);
end  // end of task begin
endtask


initial begin
     reset_task(); 
     fork
        write_Noise_data (1); 
        write_H_data (1) ; 
     join
end

















endmodule 