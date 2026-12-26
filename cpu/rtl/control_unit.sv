module control_unit (
    input logic clk,
    input logic reset,

    input logic illegal_instruction,
    input logic [4:0] opcode,
    input logic [7:0] sp,
    input logic [7:0] psr,

    output logic register_write_enable,
    output logic flag_write_enable,
    output logic alu_select,
    output logic memory_address_select,
    output logic memory_read_enable,
    output logic memory_write_enable,
    output logic stack_overflow,
    output logic stack_underflow,
    output logic return_high_write_enable,
    output logic pc_target_select,
    output logic halted,

    output logic [1:0] writeback_select,
    output logic [1:0] memory_data_select,
    output logic [1:0] pc_operation,
    output logic [1:0] sp_operation,

    output logic [3:0] alu_op
);


  typedef enum logic [2:0] {
    DECODE_EXECUTE,
    MEMORY_WRITEBACK,
    CALL_WRITE_HIGH,
    RET_READ_LOW,
    RET_COMPLETE,
    HALTED
  } state_t;

  state_t current_state, next_state;


  localparam logic [31:0] ALU_OPS = 32'b00000000_00111000_00111111_11000100;
  localparam logic [31:0] R_OPS = 32'b00000011_00101101_01101010_11000111;
  localparam logic [31:0] I_OPS = 32'b00000000_00010010_10010101_00000000;

  localparam logic [7:0] STACK_TOP = 8'hDF;
  localparam logic [7:0] STACK_MIN = 8'h80;

  localparam logic [3:0] ALU_ADD   = 4'd0;
  localparam logic [3:0] ALU_SUB   = 4'd1;
  localparam logic [3:0] ALU_AND   = 4'd2;
  localparam logic [3:0] ALU_OR    = 4'd3;
  localparam logic [3:0] ALU_XOR   = 4'd4;
  localparam logic [3:0] ALU_NOT   = 4'd5;
  localparam logic [3:0] ALU_SHIFT = 4'd6;

  localparam logic [1:0] WB_ALU = 2'd0;
  localparam logic [1:0] WB_IMM8 = 2'd1;
  localparam logic [1:0] WB_MEM = 2'd2;
  localparam logic [1:0] WB_REGISTER = 2'd3;

  localparam logic [1:0] PC_HOLD = 2'd0;
  localparam logic [1:0] PC_INCREMENT = 2'd1;
  localparam logic [1:0] PC_LOAD = 2'd2;

  localparam logic [1:0] SP_HOLD = 2'd0;
  localparam logic [1:0] SP_INCREMENT = 2'd1;
  localparam logic [1:0] SP_DECREMENT = 2'd2;

  localparam logic [1:0] MEM_ADDRESS_SELECT_RD = 2'd0;
  localparam logic [1:0] MEM_ADDRESS_SELECT_RS = 2'd1;
  localparam logic [1:0] MEM_ADDRESS_SELECT_SP = 2'd2;
  localparam logic [1:0] MEM_ADDRESS_SELECT_SP_NEXT = 2'd3;

  localparam logic [1:0] MEM_DATA_SELECT_RS = 2'd0;
  localparam logic [1:0] MEM_DATA_SELECT_IMM8 = 2'd1;
  localparam logic [1:0] MEM_DATA_SELECT_RET_LOW = 2'd2;
  localparam logic [1:0] MEM_DATA_SELECT_RET_HIGH = 2'd3;

  localparam logic PC_TARGET_DECODER = 1'b0;
  localparam logic PC_TARGET_RETURN  = 1'b1;


  always_ff @(posedge clk) begin : ControlUnit
    if (reset)
      current_state <= DECODE_EXECUTE;
    else
      current_state <= next_state;
    end

    always_comb begin
      next_state = current_state;

      // Default signal assignments
      register_write_enable = 1'b0;
      flag_write_enable = 1'b0;
      alu_select = 1'b0;
      memory_read_enable = 1'b0;
      memory_write_enable = 1'b0;
      halted = 1'b0;
      writeback_select = WB_ALU;
      memory_data_select = MEM_DATA_SELECT_RS;
      memory_address_select = MEM_ADDRESS_SELECT_RD;
      pc_operation = PC_HOLD;
      sp_operation = SP_HOLD;
      alu_op = ALU_ADD;
      stack_underflow = 1'b0;
      stack_overflow = 1'b0;
      return_high_write_enable = 1'b0;
      pc_target_select = PC_TARGET_DECODER;

      case (current_state)
        DECODE_EXECUTE: begin
          if (ALU_OPS[opcode]) begin
            alu_select = R_OPS[opcode]; // 1 is for R-type instructions used in the mult

            writeback_select = WB_ALU;
            register_write_enable = 1'b1;
            flag_write_enable = 1'b1;
            pc_operation = PC_INCREMENT;

            case (opcode)
              5'b10101, 5'b10100:   // ADD instruction
                alu_op = ALU_ADD;
            
              5'b10011:   // SUB instruction
                alu_op = ALU_SUB;

              5'b01101, 5'b01100:   // AND instruction
                alu_op = ALU_AND;

              5'b01011, 5'b01010:   // OR instruction
                alu_op = ALU_OR;

              5'b01001, 5'b01000:   // XOR instruction
                alu_op = ALU_XOR;

              5'b00111:   // NOT instruction
                alu_op = ALU_NOT;

              5'b00110:   // SHIFT instruction
                alu_op = ALU_SHIFT;

              5'b00010: begin   // CMP instruction
                alu_op = ALU_SUB;               // CMP instruction uses subtraction to set flags
                register_write_enable = 1'b0;   // CMP instruction does not write to a register
              end

              default: begin
              end
              
            endcase

          end else begin
            // Handle non-ALU operations here
            case (opcode)
              5'b10010: begin   // LOAD instruction
                memory_address_select = MEM_ADDRESS_SELECT_RS;
                memory_read_enable = 1'b1;
                next_state = MEMORY_WRITEBACK;
              end

              5'b10001: begin   // LDI instruction
                writeback_select = WB_IMM8;
                register_write_enable = 1'b1;
                pc_operation = PC_INCREMENT;
              end

              5'b10000: begin   // STORE instruction
                memory_address_select = MEM_ADDRESS_SELECT_RD;
                memory_data_select = MEM_DATA_SELECT_RS;
                memory_write_enable = 1'b1;
                pc_operation = PC_INCREMENT;
              end

              5'b01111: begin   // STI instruction
                memory_address_select = MEM_ADDRESS_SELECT_RD;
                memory_data_select = MEM_DATA_SELECT_IMM8;
                memory_write_enable = 1'b1;
                pc_operation = PC_INCREMENT;
              end

              5'b01110: begin   // MOVE instruction
                writeback_select = WB_REGISTER;
                register_write_enable = 1'b1;
                pc_operation = PC_INCREMENT;
              end

              5'b00101: begin   // JMP instruction
                pc_operation = PC_LOAD;
              end

              5'b00100: begin   // JZ instruction
                pc_operation = psr[0] ? PC_LOAD : PC_INCREMENT;   // PSR[0] is the zero flag
              end

              5'b00011: begin   // JNZ instruction
                pc_operation = psr[0] ? PC_INCREMENT : PC_LOAD;
              end

              5'b00001: begin   // NOP instruction
                pc_operation = PC_INCREMENT;
              end

              5'b11001: begin   // PUSH instruction
                if (sp < STACK_MIN) begin
                  stack_overflow = 1'b1;
                  halted = 1'b1;
                  next_state = HALTED;
                end else begin
                  memory_address_select = MEM_ADDRESS_SELECT_SP;
                  memory_data_select = MEM_DATA_SELECT_RS;
                  memory_write_enable = 1'b1;

                  sp_operation = SP_DECREMENT;
                  pc_operation = PC_INCREMENT;
                end
              end

              5'b11000: begin   // POP instruction
                if (sp >= STACK_TOP) begin
                  stack_underflow = 1'b1;
                  halted = 1'b1;
                  next_state = HALTED;
                end else begin
                  memory_address_select = MEM_ADDRESS_SELECT_SP_NEXT;
                  memory_read_enable = 1'b1;

                  sp_operation = SP_INCREMENT;
                  next_state = MEMORY_WRITEBACK;    // 2 cycle operation for POP instruction. Uses same writeback logic as LOAD
                end
              end

              5'b10111: begin   // CALL instruction
                if (sp < STACK_MIN + 1'd1) begin
                  stack_overflow = 1'b1;
                  halted = 1'b1;
                  next_state = HALTED;
                end else begin
                  memory_address_select = MEM_ADDRESS_SELECT_SP;
                  memory_data_select = MEM_DATA_SELECT_RET_LOW;
                  memory_write_enable = 1'b1;

                  sp_operation = SP_DECREMENT;
                  next_state = CALL_WRITE_HIGH;
                end
              end

              5'b10110: begin   // RET instruction
                if (sp > STACK_TOP - 8'd2) begin
                  stack_underflow = 1'b1;
                  halted = 1'b1;
                  next_state = HALTED;
                end else begin
                  memory_address_select = MEM_ADDRESS_SELECT_SP_NEXT;
                  memory_read_enable = 1'b1;

                  sp_operation = SP_INCREMENT;
                  next_state = RET_READ_LOW;   // 3 cycle operation for RET instruction. 
                end
              
              end
              
              default: begin
              end
            endcase
          end
        end

        MEMORY_WRITEBACK: begin
          writeback_select = WB_MEM;
          register_write_enable = 1'b1;
          pc_operation = PC_INCREMENT;

          next_state = DECODE_EXECUTE;
        end

        CALL_WRITE_HIGH: begin
          memory_address_select = MEM_ADDRESS_SELECT_SP;
          memory_data_select = MEM_DATA_SELECT_RET_HIGH;
          memory_write_enable = 1'b1;

          sp_operation = SP_DECREMENT;
          pc_operation = PC_LOAD;

          next_state = DECODE_EXECUTE;
        end

        RET_READ_LOW: begin
          return_high_write_enable = 1'b1;

          memory_address_select = MEM_ADDRESS_SELECT_SP_NEXT;
          memory_read_enable = 1'b1;

          sp_operation = SP_INCREMENT;
          next_state = RET_COMPLETE;   // Continue RET operation in next cycle
        end

        RET_COMPLETE: begin
          pc_target_selection = PC_TARGET_RETURN;
          pc_operation = PC_LOAD;

          next_state = DECODE_EXECUTE;
        end

        HALTED: begin

        end

        default: begin
          next_state = HALTED;
        end

      endcase
    end

endmodule
