module decoder (
    input logic [15:0] instruction,

    output logic [4:0] opcode,

    output logic [2:0] rd,
    output logic [2:0] rs,
    output logic [2:0] shamt,
    output logic dir,

    output logic [ 7:0] immediate,
    output logic [10:0] address,

    output logic illegal_instruction
);


  localparam logic [31:0] R_OPS = 32'b00000011_00101101_01101010_11000111;
  localparam logic [31:0] I_OPS = 32'b00000000_00010010_10010101_00000000;
  localparam logic [31:0] J_OPS = 32'b00000000_11000000_00000000_00111000;


  always_comb begin : DecoderCombinational
    rd = 3'd0;
    rs = 3'd0;
    shamt = 3'd0;
    dir = 1'd0;
    immediate = 8'd0;
    address = 11'd0;
    illegal_instruction = 1'd0;

    opcode = instruction[15:11];
    if (R_OPS[opcode]) begin
      if (instruction[0]) begin
        illegal_instruction = 1'd1;  // Bit 0 is reserved and must be 0 
      end else begin
        rd = instruction[10:8];
        rs = instruction[7:5];
        shamt = instruction[4:2];
        dir = instruction[1];
      end
    end else if (I_OPS[opcode]) begin
      rd = instruction[10:8];
      immediate = instruction[7:0];
    end else if (J_OPS[opcode]) begin
      address = instruction[10:0];
    end else begin
      illegal_instruction = 1'd1;
    end
  end

endmodule
