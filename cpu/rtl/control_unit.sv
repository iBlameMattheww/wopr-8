module control_unit (
    input logic clk,
    input logic reset,

    input logic [4:0] opcode,
    input logic [7:0] psr,

    output logic alu_select,
    output logic [3:0] alu_op
);


  localparam logic [31:0] ALU_OPS = 32'b00000000_00111000_00111111_11000100;
  localparam logic [31:0] R_OPS = 32'b00000011_00101101_01101010_11000111;
  localparam logic [31:0] I_OPS = 32'b00000000_00010010_10010101_00000000;

  localparam logic [3:0] ALU_ADD   = 4'd0;
  localparam logic [3:0] ALU_SUB   = 4'd1;
  localparam logic [3:0] ALU_AND   = 4'd2;
  localparam logic [3:0] ALU_OR    = 4'd3;
  localparam logic [3:0] ALU_XOR   = 4'd4;
  localparam logic [3:0] ALU_NOT   = 4'd5;
  localparam logic [3:0] ALU_SHIFT = 4'd6;

  always_ff @(posedge clk) begin : ControlUnit
    if (reset) begin
      alu_op <= 4'd0;
    end else begin
      if (psr & 8'b11111100) begin
        // halt 
      end else begin
        if (ALU_OPS[opcode]) begin
          if (R_OPS[opcode]) begin
            alu_select <= 1;  // tell mult to use RS from register file
          end
          case (opcode)
            5'b10101, 5'b10100: begin
              alu_op = 4'd0;
            end
          endcase
        end
      end
    end
  end

endmodule
