module syn_fifo_tb;
  
  reg clk, reset, write_en, read_en;
  reg [7:0] write_data;
  wire [7:0] read_data;
  wire full, empty;
  
  syn_fifo dut(.clk(clk),
               .reset(reset),
               .write_data(write_data),
               .write_en(write_en),
               .read_en(read_en),
               .read_data(read_data),
               .full(full),
               .empty(empty)
              );
  
  initial begin
    clk=0;
    forever #5 clk=~clk;
  end
  
  initial begin
    reset=1; write_data=8'b0; write_en=0; read_en=0;
    
    @(negedge clk); reset=0;
    
    //------WRITE ENABLED-----------
    @(negedge clk); write_data=8'hB5; write_en=1; read_en=0; //to change input
    @(posedge clk);  //DUT performs it's operation
    @(negedge clk); write_en=0; //read/write completed, request removed 
    
    //-----READ ENABLED----------
    @(negedge clk); read_en=1; write_en=0;
    @(posedge clk);
    @(negedge clk); read_en=0;
    
    //----MULTIPLE WRITES-----
    @(negedge clk); write_data=8'hD4; write_en=1; read_en=0;
    @(posedge clk);
    @(negedge clk); write_en=0;
    
    @(negedge clk); write_data=8'hC3; write_en=1; 
    @(posedge clk);
    @(negedge clk); write_en=0;
    
    @(negedge clk); write_data=8'hA1; write_en=1; 
    @(posedge clk);
    @(negedge clk); write_en=0;
    
    
    //------MULTIPLE READS---------
    @(negedge clk); write_en=0; read_en=1;
    @(posedge clk);
    @(negedge clk); read_en=0;
    
    @(negedge clk); read_en=1;
    @(posedge clk);
    @(negedge clk); read_en=0;
    
    @(negedge clk); read_en=1;
    @(posedge clk);
    @(negedge clk); read_en=0;
    
    //--------WRITE 8 ENTRIES--------
    @(negedge clk); write_en = 1; write_data = 8'h11; read_en=0;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h22;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h33;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h44;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h55;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h66;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h77;
    @(posedge clk);
    
    @(negedge clk); write_data = 8'h88;
    @(posedge clk);
    @(negedge clk); write_en=0;
    
    //-----FULL FLAG TEST---------
    @(negedge clk); write_en=1; read_en=0; write_data=8'h99;
    @(posedge clk); 
    @(negedge clk); write_en=0;
    
    //-----READ 8 entries-------
    @(negedge clk); read_en=1; write_en=0;
    @(posedge clk); 
    
    @(negedge clk);
    @(posedge clk);
    
    @(negedge clk);
    @(posedge clk);
    
    @(negedge clk);
    @(posedge clk);
    
    @(negedge clk);
    @(posedge clk);
    
    @(negedge clk);
    @(posedge clk);
    
    @(negedge clk);
    @(posedge clk);
    
    @(negedge clk);
    @(posedge clk);
    @(negedge clk); read_en=0;
    
    //----EMPTY TEST-------
    @(negedge clk); read_en=1;
    @(posedge clk);
    @(negedge clk); read_en=0;
    
    
    //-----SETUP FOR SIMULTANEOUS READ/WRITE-----
    @(negedge clk); write_en = 1; read_en = 0; write_data = 8'hD1;
    @(posedge clk);

    @(negedge clk); write_data = 8'hD2;
    @(posedge clk);

    @(negedge clk); write_en = 0;
    
    @(negedge clk); write_en = 1; read_en = 1; write_data = 8'hE3;
    @(posedge clk);
    
    @(negedge clk); write_en = 0; read_en = 0;
    
    #20;
    $finish;
    
  end
  
  initial begin
    $monitor("time=%0t reset=%b write_en=%b read_en=%b write_data=%h read_data=%h full=%b empty=%b",
         $time, reset, write_en, read_en, write_data, read_data, full, empty);
  end
  
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, syn_fifo_tb);
  end
  
endmodule
    