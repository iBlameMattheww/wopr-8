`timescale 1ns / 1ps


module decoder_tb;

  logic instruction;

  logic opcode;
  logic rd;
  logic rs;
  logic shamt;
  logic dir;
  logic immediate;
  logic address;
  logic illegal_instruction;


  decoder dut (
      .instruction(instruction),

      .opcode(opcode),
      .rd(rd),
      .rs(rs),
      .shamt(shamt),
      .dir(dir),
      .immediate(immediate),
      .address(address),
      .illegal_instruction(illegal_instruction)
  );


  task write_to_decoder(input logic instruction_input);
    begin
      instruction = instruction_input;
      #1;
    end
  endtask


  task check_decoder_result(input logic [15:0] instruction_input, input logic [4:0] expected_opcode,
                            input logic [2:0] expected_rd, input logic [2:0] expected_rs,
                            input logic [2:0] expected_shamt, input logic expected_dir,
                            input logic [7:0] expected_immediate,
                            input logic [10:0] expected_address,
                            input logic expected_illegal_instruction);
    begin
      write_to_decoder(instruction_input);

      if (expected_opcode !== opcode) begin
        $error("Result mismatch on opcode: expected 0x%02h, actual 0x%02h", expected_opcode,
               opcode);
      end

      if (expected_rd !== rd) begin
        $error("Result mismatch on rd: expected 0x%02h, actual 0x%02h", expected_rd, rd);
      end

      if (expected_rs !== rs) begin
        $error("Result mismatch on rs: expected 0x%02h, actual 0x%02h", expected_rs, rs);
      end

      if (expected_shamt !== shamt) begin
        $error("Result mismatch on shamt: expected 0x%02h, actual 0x%02h", expected_shamt, shamt);
      end

      if (expected_dir !== dir) begin
        $error("Result mismatch on dir: expected 0x%02h, actual 0x%02h", expected_dir, dir);
      end

      if (expected_immediate !== immediate) begin
        $error("Result mismatch on immediate: expected 0x%02h, actual 0x%02h", expected_immediate,
               immediate);
      end

      if (expected_address !== address) begin
        $error("Result mismatch on address: expected 0x%02h, actual 0x%02h", expected_address,
               address);
      end

      if (expected_illegal_instruction !== illegal_instruction) begin
        $error("Result mismatch on illegal_instruction: expected 0x%02h, actual 0x%02h",
               expected_illegal_instruction, illegal_instruction);
      end
    end
  endtask


  initial begin
    check_decoder_result(16'b10101011_00101010,  // Add, rd = 3, rs = 1, shamt = 2, dir = 1
                         5'b10101, 3'b011, 3'b001, 3'b010, 1'b1, 8'd0, 11'd0, 1'b0);
  end


  initial begin
    $dumpfile("build/decoder_tb.vcd");
    $dumpvars(0, decoder_tb);
  end

endmodule


