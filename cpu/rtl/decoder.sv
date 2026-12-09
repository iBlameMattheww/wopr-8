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

  end

endmodule
