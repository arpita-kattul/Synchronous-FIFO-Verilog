`timescale 1ns / 1ps

module syn_fifo_sv_tb;

  logic clk, reset, write_en, read_en;
  logic [7:0] write_data;
  logic [7:0] read_data;
  logic full, empty;

  logic [7:0] expected_queue [$];

  syn_fifo dut(.clk(clk),
               .reset(reset),
               .write_data(write_data),
               .write_en(write_en),
               .read_en(read_en),
               .read_data(read_data),
               .full(full),
               .empty(empty)
              );

  //Clock generation
  initial begin
        clk=0;
        forever #5 clk=~clk;
    end

  //---------BASIC TASKS-----------------

  task automatic reset_fifo(input int n);
    reset=1; write_en=0; read_en=0; write_data=8'h00; expected_queue.delete();
    repeat(n) @(posedge clk);
    @(negedge clk); reset=0;
  endtask

  task automatic write_fifo(input logic [7:0] data);
    @(negedge clk); write_en=1; read_en=0; 
      write_data=data;
    @(negedge clk); write_en=0; 
    if(expected_queue.size()<8)
      expected_queue.push_back(data);
  endtask

  task automatic read_fifo(output logic [7:0] data);
    @(negedge clk); read_en=1; write_en=0; 
    @(negedge clk); data=read_data; read_en=0; 
  endtask

  task automatic simultaneous_rw(input logic [7:0] write, output logic [7:0] read);
    @(negedge clk); write_en=1; read_en=1;
    write_data=write;
    @(negedge clk); write_en=0; read_en=0;read=read_data;
  endtask

  //-----TEST-1: INITIAL RESET-----------
  task automatic test_initial_reset();
    $display("\n----- TEST 1: INITIAL RESET -----");

    reset_fifo(2);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Reset check PASS");
    else
      $display("Reset check FAIL");
  endtask

  //------TEST 2: SINGLE WRITE----------------
  task automatic test_single_write();

    $display("\n----- TEST 2: SINGLE WRITE -----");

    reset_fifo(2);

    write_fifo(8'hAB);

    if(full === 0 && empty === 0 && expected_queue.size() == 1)
      $display("Write flag check PASS");
    else
      $display("Write flag check FAIL");

  endtask

  //-------------TEST 3: SINGLE WRITE & READ----------------
  task automatic test_single_rw();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    $display("\n----- TEST 3: SINGLE WRITE AND READ -----");

    reset_fifo(2);

    write_fifo(8'hAB);

    if(full === 0 && empty === 0 && expected_queue.size() == 1)
      $display("Write flag check PASS");
    else
      $display("Write flag check FAIL");

    read_fifo(received_data);

    expected_data = expected_queue.pop_front();

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask


  //------------TEST 4: MULTIPLE WRITES & READS---------
   task automatic test_multiple_rw();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    bit [7:0] arr[5] =
      '{8'h10, 8'h20, 8'h30, 8'h40, 8'h50};

    $display("\n----- TEST 5: MULTIPLE WRITES AND READS -----");

    reset_fifo(2);

    foreach(arr[i]) begin
      write_fifo(arr[i]);
    end

    if(full === 0 && empty === 0 &&
       expected_queue.size() == 5)
      $display("Write flag check PASS");
    else
      $display("Write flag check FAIL");

    repeat(5) begin

      read_fifo(received_data);

      expected_data = expected_queue.pop_front();

      if(expected_data === received_data)
        $display("PASS: Expected = %h, Received = %h",
                 expected_data, received_data);
      else
        $display("FAIL: Expected = %h, Received = %h",
                 expected_data, received_data);

    end

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask

  //--------------TEST 5: OVERFLOW------------------
  task automatic test_overflow();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    bit [7:0] arr[8] =
      '{8'h10, 8'h20, 8'h30, 8'h40,
        8'h50, 8'h60, 8'h70, 8'h80};

    $display("\n----- TEST 6: OVERFLOW -----");

    reset_fifo(2);

    foreach(arr[i]) begin
      write_fifo(arr[i]);
    end

    if(full === 1 && empty === 0 &&
       expected_queue.size() == 8)
      $display("Full check PASS");
    else
      $display("Full check FAIL");

    // Attempt to write when FIFO is full

    write_fifo(8'h99);

    if(full === 1 && empty === 0 &&
       expected_queue.size() == 8)
      $display("Overflow flag check PASS");
    else
      $display("Overflow flag check FAIL");

    repeat(8) begin

      read_fifo(received_data);

      expected_data = expected_queue.pop_front();

      if(expected_data === received_data)
        $display("PASS: Expected = %h, Received = %h",
                 expected_data, received_data);
      else
        $display("FAIL: Expected = %h, Received = %h",
                 expected_data, received_data);

    end

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask

  //-------------------TEST 5: UNDERFLOW--------------
  task automatic test_underflow();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    $display("\n----- TEST 7: UNDERFLOW -----");

    reset_fifo(2);

    write_fifo(8'h99);

    read_fifo(received_data);

    expected_data = expected_queue.pop_front();

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Empty check PASS");
    else
      $display("Empty check FAIL");

    // Attempt to read when FIFO is empty

    read_fifo(received_data);

    if(expected_data === received_data)
      $display("Underflow data check PASS");
    else
      $display("Underflow data check FAIL");

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask

  //---------------TEST 7: POINTER WRAPAROUND----------
  task automatic test_wraparound();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    bit [7:0] arr[10] =
      '{8'h10, 8'h20, 8'h30, 8'h40, 8'h50,
        8'h60, 8'h70, 8'h80, 8'h90, 8'hA0};

    $display("\n----- TEST 8: POINTER WRAPAROUND -----");

    reset_fifo(2);

    // Write first six elements

    for(int i = 0; i < 6; i++) begin
      write_fifo(arr[i]);
    end

    // Read four elements

    repeat(4) begin

      read_fifo(received_data);

      expected_data = expected_queue.pop_front();

      if(expected_data === received_data)
        $display("PASS: Expected = %h, Received = %h",
                 expected_data, received_data);
      else
        $display("FAIL: Expected = %h, Received = %h",
                 expected_data, received_data);

    end

    if(full === 0 && empty === 0 &&
       expected_queue.size() == 2)
      $display("First read check PASS");
    else
      $display("First read check FAIL");

    // Write remaining four elements

    for(int i = 6; i < 10; i++) begin
      write_fifo(arr[i]);
    end

    if(full === 0 && empty === 0 &&
       expected_queue.size() == 6)
      $display("Second write check PASS");
    else
      $display("Second write check FAIL");

    // Read remaining six elements

    repeat(6) begin

      read_fifo(received_data);

      expected_data = expected_queue.pop_front();

      if(expected_data === received_data)
        $display("PASS: Expected = %h, Received = %h",
                 expected_data, received_data);
      else
        $display("FAIL: Expected = %h, Received = %h",
                 expected_data, received_data);

    end

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask

  //-------------TEST 8: SIMULTANEOUS RW-FULL --------------
  task automatic test_rw_full();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    bit [7:0] arr[8] =
      '{8'h10, 8'h20, 8'h30, 8'h40,
        8'h50, 8'h60, 8'h70, 8'h80};

    int old_size;

    $display("\n----- TEST 10: SIMULTANEOUS RW - FULL -----");

    reset_fifo(2);

    foreach(arr[i]) begin
      write_fifo(arr[i]);
    end

    if(full === 1 && empty === 0 &&
       expected_queue.size() == 8)
      $display("Full check PASS");
    else
      $display("Full check FAIL");

    old_size = expected_queue.size();

    simultaneous_rw(8'h99, received_data);

    if(old_size > 0)
      expected_data = expected_queue.pop_front();

    if(old_size < 8)
      expected_queue.push_back(8'h99);

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 0 &&
       expected_queue.size() == 7)
      $display("Simultaneous RW flag check PASS");
    else
      $display("Simultaneous RW flag check FAIL");

    repeat(7) begin

      read_fifo(received_data);

      expected_data = expected_queue.pop_front();

      if(expected_data === received_data)
        $display("PASS: Expected = %h, Received = %h",
                 expected_data, received_data);
      else
        $display("FAIL: Expected = %h, Received = %h",
                 expected_data, received_data);

    end

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask

  //-------------------TEST 9: SIMULTANEOUS RW-EMPTY----------------------
  task automatic test_rw_empty();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    int old_size;

    $display("\n----- TEST 11: SIMULTANEOUS RW - EMPTY -----");

    reset_fifo(2);

    // Establish a known read_data value

    write_fifo(8'hAB);

    read_fifo(received_data);

    expected_data = expected_queue.pop_front();

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Empty check PASS");
    else
      $display("Empty check FAIL");

    old_size = expected_queue.size();

    simultaneous_rw(8'h99, received_data);

    if(old_size > 0)
      expected_data = expected_queue.pop_front();

    if(old_size < 8)
      expected_queue.push_back(8'h99);

    // read_data should retain AB

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 0 &&
       expected_queue.size() == 1)
      $display("Simultaneous RW flag check PASS");
    else
      $display("Simultaneous RW flag check FAIL");

    // Read the remaining element

    read_fifo(received_data);

    expected_data = expected_queue.pop_front();

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask


  //-----------------TEST 10: RESET WITH STORED DATA------------
  task automatic test_reset();

    logic [7:0] expected_data;
    logic [7:0] received_data;

    bit [7:0] arr[4] =
      '{8'h10, 8'h20, 8'h30, 8'h40};

    $display("\n----- TEST 12: RESET WITH STORED DATA -----");

    reset_fifo(2);

    for(int i = 0; i <= 3; i++) begin
      write_fifo(arr[i]);
    end

    if(full === 0 && empty === 0 &&
       expected_queue.size() == 4)
      $display("Initial check PASS");
    else
      $display("Initial check FAIL");

    reset_fifo(2);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Reset check PASS");
    else
      $display("Reset check FAIL");

    write_fifo(8'h99);

    read_fifo(received_data);

    expected_data = expected_queue.pop_front();

    if(expected_data === received_data)
      $display("PASS: Expected = %h, Received = %h",
               expected_data, received_data);
    else
      $display("FAIL: Expected = %h, Received = %h",
               expected_data, received_data);

    if(full === 0 && empty === 1 &&
       expected_queue.size() == 0)
      $display("Final check PASS");
    else
      $display("Final check FAIL");

  endtask


  //MAIN INITIAL BLOCK
  initial begin

    test_initial_reset();
    test_single_write();
    test_single_rw();
    test_multiple_rw();

    test_overflow();
    test_underflow();
    test_wraparound();

    test_rw_full();
    test_rw_empty();

    test_reset();

    $display("\n----- ALL 10 TESTS EXECUTED -----");

    $finish;
  end
endmodule
