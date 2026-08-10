module syn_fifo(
  input clk,
  input reset,
  input [7:0]write_data,
  input write_en,
  input read_en,
  output reg [7:0]read_data,
  output full,
  output empty
);
  
  reg [7:0] memory [0:7];
  reg [2:0] write_ptr, read_ptr;
  reg [3:0] count;
  
  always @(posedge clk) begin
    if(reset) begin
      count<=0;
      write_ptr<=0;
      read_ptr<=0;
    end
    
    else begin
      if(write_en && !read_en && count!=8) begin
        memory[write_ptr]<=write_data;
        write_ptr<=write_ptr+1;
        count<=count+1;
      end
      
      else if(read_en && !write_en && count!=0) begin
        read_data<=memory[read_ptr];
        read_ptr<=read_ptr+1;
        count<=count-1;
      end
      
      else if(read_en && write_en) begin
        if(count==0) begin
          memory[write_ptr]<=write_data;
          write_ptr<=write_ptr+1;
          count <= count + 1;
        end
        
        else if(count==8) begin
          read_data<=memory[read_ptr];
          read_ptr<=read_ptr+1;
          count <= count - 1;
        end
        
        else begin
          memory[write_ptr]<=write_data;
          write_ptr<=write_ptr+1;
          read_data<=memory[read_ptr];
          read_ptr<=read_ptr+1;
        end
      end
    end
  end
  
  assign full=(count==8);
  assign empty=(count==0);
  
endmodule
        
          
        
        
    
    
  
  
  