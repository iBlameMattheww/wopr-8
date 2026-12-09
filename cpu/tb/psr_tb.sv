`timescale 1ns / 1ps


module psr_tb;

  logic clk;
  logic reset;

  logic Z;
  logic C;
  logic flag_write_enabled;

  logic stack_underflow;
  logic stack_overflow;
  logic illegal_instruction;
  logic halted;
  logic illegal_memory_address;

  logic [7:0] psr;


  psr dut (
      .clk  (clk),
      .reset(reset),

      .Z(Z),
      .C(C),
      .flag_write_enabled(flag_write_enabled),

      .stack_underflow(stack_underflow),
      .stack_overflow(stack_overflow),
      .illegal_instruction(illegal_instruction),
      .halted(halted),
      .illegal_memory_address(illegal_memory_address),

      .psr(psr)
  );


  initial clk = 1'b0;
  always #5 clk = ~clk;


  task reset_psr();
    begin
      reset = 1;
      flag_write_enabled = 0;
      @(posedge clk);
      #1;
      reset = 0;
    end
  endtask


  task check_psr_result(input logic [7:0] expected);
    begin
      if (psr !== expected) begin
        $error("Result mismatch: expected psr 0x%02h, actual psr 0x%02h", expected, psr);
      end else begin
        $display("PASS: expected psr 0x%02h, actual psr 0x%02h", expected, psr);
      end
    end
  endtask


  task write_enabled();
    begin
      @(negedge clk);

      flag_write_enabled = 1;

      @(posedge clk);
      #1;
    end
  endtask


  task write_to_psr(input int bit_index, input logic value);
    begin
      @(negedge clk);

      case (bit_index)
        0: Z = value;
        1: C = value;
        2: stack_underflow = value;
        3: stack_overflow = value;
        4: illegal_instruction = value;
        5: halted = value;
        6: illegal_memory_address = value;
        default: $error("Invalid PSR bit index");
      endcase

      @(posedge clk);
      #1;
    end
  endtask


  task write_stack_overflow_and_halt_on_same_cc(input logic value);
    begin
      @(negedge clk);

      stack_overflow = value;
      halted = value;

      @(posedge clk);
      #1;
    end
  endtask


  initial begin
    reset_psr();
    check_psr_result(8'd0);

    #100;
    write_to_psr(0, 1);
    check_psr_result(8'd0);  // write hasn't been enabled yet

    #100;
    write_enabled();
    write_to_psr(0, 1);
    write_to_psr(1, 1);
    check_psr_result(8'd3);

    #100;
    write_to_psr(0, 0);
    check_psr_result(8'd2);

    #100;
    write_to_psr(2, 1);
    check_psr_result(8'd6);

    #100;
    write_to_psr(2, 0);  // stack_underflow is a sticky bit
    check_psr_result(8'd6);

    #100;
    reset_psr();
    check_psr_result(8'd0);
    write_to_psr(1, 1);
    check_psr_result(8'd0);

    #100;
    write_stack_overflow_and_halt_on_same_cc(1);
    check_psr_result(8'b00101000);

    #20000;
    $finish;
  end


  initial begin
    $dumpfile("build/psr_tb.vcd");
    $dumpvars(0, psr_tb);
  end


endmodule
