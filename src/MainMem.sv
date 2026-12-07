// ============================================================
// Project: SystemVerilog Matrix Addition
// Module: MainMemory
// Description: Stores input matrices and computation results
//              using a 256-bit memory interface.
// ============================================================

parameter MainMemEn  = 0;
parameter RegisterEn = 1;
parameter InstrMemEn = 2;
parameter AluEn      = 3;
parameter ExecuteEn  = 4;

module MainMemory (
    input  logic         Clk,
    output logic [255:0] Dataout,
    input  logic [255:0] DataIn,
    input  logic [15:0]  address,
    input  logic         nRead,
    input  logic         nWrite,
    input  logic         nReset
);

    localparam MEMORY_DEPTH = 12;

    // Physical memory containing twelve 256-bit locations.
    logic [255:0] MainMemory[12];

    always_ff @(negedge Clk or negedge nReset) begin

        // Initialize memory when reset is asserted.
        if (!nReset) begin

           MainMemory[0] <= 256'h0001_0002_0003_0004_0005_0006_0007_0008_0009_000a_000b_000c_000d_000e_000f_0010;

           MainMemory[1] <= 256'h0020_001f_001e_001d_001c_001b_001a_0019_0018_0017_0016_0015_0014_0013_0012_0011;
            // Initialize unused memory locations.
            for (int i = 2; i < MEMORY_DEPTH; i++) begin
                MainMemory[i] = 256'h0;
            end

            Dataout <= 256'h0;

        end else if (address[15:12] == MainMemEn) begin

            // Prevent access outside the memory range.
            if (address[11:0] < MEMORY_DEPTH) begin

                // Memory read operation.
                if (!nRead) begin
                    Dataout <= MainMemory[address[11:0]];
                end

                // Memory write operation.
                if (!nWrite) begin
                    MainMemory[address[11:0]] <= DataIn;
                end

            end
        end
    end

endmodule