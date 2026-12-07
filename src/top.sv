// ============================================================
// Project: SystemVerilog Matrix Addition
// Module: Top
// Description: Integrates the main memory, matrix ALU,
//              and simulation testbench.
// ============================================================

module top ();

    // Data interfaces.
    logic [255:0] MemDataOut;
    logic [255:0] MatrixDataOut;
    logic [255:0] TestDataOut;

    // Control signals.
    logic Clk;
    logic nRead;
    logic nWrite;
    logic nReset;

    // System address bus.
    logic [15:0] address;

    // Main memory instance.
    MainMemory U2 (
        .Clk     (Clk),
        .Dataout (MemDataOut),
        .DataIn  (TestDataOut),
        .address (address),
        .nRead   (nRead),
        .nWrite  (nWrite),
        .nReset  (nReset)
    );

    // Matrix arithmetic logic unit.
    MatrixAlu U4 (
        .Clk     (Clk),
        .Dataout (MatrixDataOut),
        .DataIn  (TestDataOut),
        .address (address),
        .nRead   (nRead),
        .nWrite  (nWrite),
        .nReset  (nReset)
    );

    // Testbench acting as the execution controller.
    TestMatrix UTEST (
        .Clk           (Clk),
        .MemDataOut    (MemDataOut),
        .MatrixDataOut (MatrixDataOut),
        .TestDataOut   (TestDataOut),
        .address       (address),
        .nRead         (nRead),
        .nWrite        (nWrite),
        .nReset        (nReset)
    );

    // Generate a waveform file for GTKWave.
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, top);
    end

endmodule