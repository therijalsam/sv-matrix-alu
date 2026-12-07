// ============================================================
// Project: SystemVerilog Matrix Addition
// Module: TestMatrix
// Description: Simulates matrix transfers, ALU execution,
//              and result storage.
// ============================================================

module TestMatrix (
    output logic         Clk,
    input  logic [255:0] MemDataOut,
    input  logic [255:0] MatrixDataOut,
    output logic [255:0] TestDataOut,
    output logic [15:0]  address,
    output logic         nRead,
    output logic         nWrite,
    output logic         nReset
);

    parameter MainMemEn = 0;
    parameter AluEn     = 3;

    // Main memory addresses.
    localparam logic [15:0] MEM_MATRIX_A =
        {MainMemEn[3:0], 12'h000};

    localparam logic [15:0] MEM_MATRIX_B =
        {MainMemEn[3:0], 12'h001};

    localparam logic [15:0] MEM_RESULT =
        16'h0002;

    // Matrix ALU register addresses.
    localparam logic [15:0] ALU_SOURCE_0 =
        {AluEn[3:0], 12'h000};

    localparam logic [15:0] ALU_SOURCE_1 =
        {AluEn[3:0], 12'h001};

    localparam logic [15:0] ALU_RESULT =
        {AluEn[3:0], 12'h002};

    localparam logic [15:0] ALU_STATUS =
        {AluEn[3:0], 12'h003};

    // Matrix addition command.
    localparam logic [255:0] CMD_ADD = 256'd3;

    initial begin

        // Initialize the simulation signals.
        Clk     = 0;
        nReset  = 1;
        nRead   = 0;
        nWrite  = 1;
        address = 16'h0000;

        // Reset the memory and ALU.
        #5 nReset = 0;
        #7 nReset = 1;

        // Transfer matrix A to the first ALU register.
        #10;
        TestDataOut = MemDataOut;
        nRead       = 1;
        nWrite      = 0;
        address     = ALU_SOURCE_0;

        // Read matrix B from main memory.
        #10;
        TestDataOut = MemDataOut;
        nRead       = 0;
        nWrite      = 1;
        address     = MEM_MATRIX_B;

        // Transfer matrix B to the second ALU register.
        #10;
        TestDataOut = MemDataOut;
        nRead       = 1;
        nWrite      = 0;
        address     = ALU_SOURCE_1;

        // Complete the register write.
        #10 nWrite = 1;

        // Send the addition command to the ALU.
        #10;
        TestDataOut = CMD_ADD;
        nRead       = 1;
        nWrite      = 0;
        address     = ALU_STATUS;

        // Allow the arithmetic operation to complete.
        #10 nWrite = 1;

        // Read the computed matrix.
        #10;
        nRead   = 0;
        address = ALU_RESULT;

        // Transfer the result back to main memory.
        #10;
        TestDataOut = MatrixDataOut;
        address     = MEM_RESULT;
        nWrite      = 0;

        // Complete the memory write operation.
        #10 nWrite = 1;

        // End the simulation.
        #10 $finish;

    end

    // Generate a clock with a period of 10 time units.
    always #5 Clk = ~Clk;

endmodule