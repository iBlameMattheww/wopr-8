module psr (
    input logic clk,
    input logic reset,

    // ALU flags 
    input logic Z,
    input logic C,
    input logic flag_write_enabled,

    // Processor status symbols
    input logic stack_underflow,
    input logic stack_overflow,
    input logic illegal_instruction,
    input logic halted,
    input logic illegal_memory_address,

    output logic [7:0] psr
);


  always_ff @(posedge clk) begin : ProcessorStatusRegister
    if (reset) begin
      psr <= 8'd0;
    end else begin
      // Z and C are non sticky bits
      if (flag_write_enabled) begin
        psr[0] <= Z;
        psr[1] <= C;
      end

      // Sticky bit flags
      if (stack_underflow) begin
        psr[2] <= stack_underflow;
      end

      if (stack_overflow) begin
        psr[3] <= stack_overflow;
      end

      if (illegal_instruction) begin
        psr[4] <= illegal_instruction;
      end

      if (halted) begin
        psr[5] <= halted;
      end

      if (illegal_memory_address) begin
        psr[6] <= illegal_memory_address;
      end
    end
  end


endmodule
