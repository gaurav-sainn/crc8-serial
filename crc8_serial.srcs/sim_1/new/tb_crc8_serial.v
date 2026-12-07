// ============================================================================
// Testbench Name: tb_crc8_serial
// Target Module : crc8_serial
// Description   : Tests 1-bit serial LFSR clock-by-clock for input 0xA5
// ============================================================================
`timescale 1ns / 1ps

module tb_crc8_serial;

    // -------------------------------------------------------------------------
    // Signals
    // -------------------------------------------------------------------------
    parameter CLK_PERIOD = 10; // 100 MHz clock (10 ns period)

    reg        clk;
    reg        rst_n;
    reg        init;
    reg        bit_valid;
    reg        data_bit;
    wire [7:0] crc_out;

    // -------------------------------------------------------------------------
    // Instantiate DUT (Device Under Test)
    // -------------------------------------------------------------------------
    crc8_serial #(
        .POLYNOMIAL(8'h0B),
        .INIT_VALUE(8'h00)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .init      (init),
        .bit_valid (bit_valid),
        .data_bit  (data_bit),
        .crc_out   (crc_out)
    );

    // -------------------------------------------------------------------------
    // 100 MHz Clock Generator
    // -------------------------------------------------------------------------
    initial begin
        clk = 0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // -------------------------------------------------------------------------
    // Test Procedure
    // -------------------------------------------------------------------------
    integer i;
    reg [7:0] test_byte;

    initial begin
        // Generate waveform file for GTKWave / ModelSim / Vivado
        $dumpfile("crc8_serial_waveform.vcd");
        $dumpvars(0, tb_crc8_serial);

        // Initialize signals
        rst_n     = 0;
        init      = 0;
        bit_valid = 0;
        data_bit  = 0;

        // Apply Reset
        #(CLK_PERIOD * 2);
        rst_n = 1;
        #(CLK_PERIOD);

        $display("\n================================================================================");
        $display("                   CRC-8 SERIAL (1-BIT PER CLOCK) TESTBENCH                     ");
        $display("================================================================================");

        // ---------------------------------------------------------------------
        // Test: Send byte 0xA5 (binary: 1010_0101) MSB-first across 8 clocks
        // ---------------------------------------------------------------------
        test_byte = 8'hA5; // 10100101_2

        $display("\nTransmitting Byte: 0x%02X (Binary: %08b) MSB-First", test_byte, test_byte);
        $display("+---------+-----------+----------------------+--------------------+-----------+");
        $display("|  Clock  | Input Bit | Feedback (fb=D7^In)  | Reg [D7...D0]      | Hex Value |");
        $display("+---------+-----------+----------------------+--------------------+-----------+");

        // Loop over each of the 8 bits (bit 7 down to bit 0)
        for (i = 7; i >= 0; i = i - 1) begin
            // Drive inputs on negative clock edge to avoid race conditions
            @(negedge clk);
            bit_valid <= 1'b1;
            data_bit  <= test_byte[i];

            // Sample and print outputs right after the positive clock edge
            @(posedge clk);
            #1; // Wait 1ns for flip-flops to update
            $display("|  CLK %0d  |     %0b     |     %0b ^ %0b = %0b        | %b_%b |   0x%02X    |",
                     8 - i,
                     data_bit,
                     dut.crc_out[7], data_bit, dut.fb,
                     crc_out[7:4], crc_out[3:0],
                     crc_out);
        end

        // End of byte transmission
        @(negedge clk);
        bit_valid <= 1'b0;
        data_bit  <= 1'b0;

        $display("+---------+-----------+----------------------+--------------------+-----------+");

        // ---------------------------------------------------------------------
        // Verify Final Value
        // ---------------------------------------------------------------------
        #(CLK_PERIOD);
        if (crc_out === 8'hEB) begin
            $display("\n  >> [PASS] Final CRC-8 matches expected value: 0xEB <<\n");
        end else begin
            $display("\n  >> [FAIL] Expected 0xEB, but got: 0x%02X <<\n", crc_out);
        end

        // ---------------------------------------------------------------------
        // Test: Loopback Verification (Zero Residual)
        // Streaming the 8 bits of 0x72 into the register should leave 0x00!
        // ---------------------------------------------------------------------
        $display("Streaming calculated CRC (0xEB) as next byte to verify Loopback (Zero Remainder)...");
        test_byte = 8'hEB; // The calculated CRC

        for (i = 7; i >= 0; i = i - 1) begin
            @(negedge clk);
            bit_valid <= 1'b1;
            data_bit  <= test_byte[i];

            @(posedge clk);
        end

        @(negedge clk);
        bit_valid <= 1'b0;
        data_bit  <= 1'b0;

        #(CLK_PERIOD);
        if (crc_out === 8'h00) begin
            $display("  >> [PASS] Receiver Loopback Verified! Final Remainder = 0x00 <<\n");
        end else begin
            $display("  >> [FAIL] Loopback failed, got: 0x%02X <<\n", crc_out);
        end

        $finish;
    end

endmodule