// ============================================================
// Project: SystemVerilog Matrix Addition
// Module: MatrixAlu
// Description: Performs element-wise addition on two 4x4
//              matrices containing 16-bit elements.
// ============================================================

module MatrixAlu (
    input  logic         Clk,
    output logic [255:0] Dataout,
    input  logic [255:0] DataIn,
    input  logic [15:0]  address,
    input  logic         nRead,
    input  logic         nWrite,
    input  logic         nReset
);

    // Module address selection
    parameter AluEn = 3;

    // Local register addresses
    localparam logic [11:0] REG_SOURCE_0 = 12'd0;
    localparam logic [11:0] REG_SOURCE_1 = 12'd1;
    localparam logic [11:0] REG_RESULT   = 12'd2;
    localparam logic [11:0] REG_STATUS   = 12'd3;

    // Supported operation command
    localparam logic [255:0] CMD_ADD = 256'd3;

    // Matrix configuration
    localparam ELEMENT_WIDTH = 16;
    localparam ELEMENT_COUNT = 16;

    // Internal ALU registers
    logic [255:0] S0;
    logic [255:0] S1;
    logic [255:0] Result;
    logic [255:0] Status;

    always_ff @(negedge Clk or negedge nReset) begin

        // Asynchronous active-low reset
        if (!nReset) begin
            S0      <= 256'h0;
            S1      <= 256'h0;
            Result  <= 256'h0;
            Status  <= 256'h0;
            Dataout <= 256'h0;
        end

        // Respond only when the ALU address is selected
        else if (address[15:12] == AluEn) begin

            // Register write operations
            if (!nWrite) begin

                case (address[11:0])

                    REG_SOURCE_0: begin
                        S0 <= DataIn;
                    end

                    REG_SOURCE_1: begin
                        S1 <= DataIn;
                    end

                    REG_STATUS: begin

                        Status <= DataIn;

                        // Execute element-wise matrix addition
                        if (DataIn == CMD_ADD) begin

                            for (int i = 0; i < ELEMENT_COUNT; i++) begin

                                Result[i * ELEMENT_WIDTH +: ELEMENT_WIDTH] <=
                                    S0[i * ELEMENT_WIDTH +: ELEMENT_WIDTH] +
                                    S1[i * ELEMENT_WIDTH +: ELEMENT_WIDTH];

                            end
                        end
                    end

                    default: begin
                    end

                endcase
            end

            // Register read operations
            if (!nRead) begin

                case (address[11:0])

                    REG_SOURCE_0: Dataout <= S0;
                    REG_SOURCE_1: Dataout <= S1;
                    REG_RESULT:   Dataout <= Result;
                    REG_STATUS:   Dataout <= Status;

                    default:      Dataout <= 256'h0;

                endcase
            end
        end
    end

endmodule