// ============================================================================
// Module Name: crc8_serial
// Description: Serial 1-bit CRC-8 (Takes 8 clock cycles for 1 byte)
//              Matches the 8-row table 1-to-1 in real hardware time!
// ============================================================================
`timescale 1ns / 1ps

module crc8_serial #(
    parameter [7:0] POLYNOMIAL = 8'h0B, // x^8 + x^3 + x + 1
    parameter [7:0] INIT_VALUE = 8'h00
)(
    input  wire       clk,
    input  wire       rst_n,      // Active-low async reset
    input  wire       init,       // Active-high sync re-seed
    input  wire       bit_valid,  // High when serial bit is valid
    input  wire       data_bit,   // 1-bit input (MSB first)
    output reg  [7:0] crc_out     // Current flip-flop state [D7..D0]
);

    wire fb;
    // Feedback bit: D7 XOR Data_In
    assign fb = crc_out[7] ^ data_bit;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            crc_out <= INIT_VALUE;
        end else if (init) begin
            crc_out <= INIT_VALUE;
        end else if (bit_valid) begin
            // Shift left and conditionally XOR with 0x0B
            crc_out <= {crc_out[6:0], 1'b0} ^ (fb ? POLYNOMIAL : 8'h00);
        end
    end

endmodule