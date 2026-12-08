# CRC-8 Serial (1-bit Input)

## Overview
This project implements a serial 8-bit CRC shift register. It accepts one data bit per valid clock edge; therefore, one input byte requires eight enabled bit clocks.

## RTL architecture
- `crc8_serial.v` — parameterized serial CRC update logic.
- `tb_crc8_serial.v` — testbench that streams a byte MSB first and performs a CRC loopback check.

### Interface
| Signal | Direction | Width | Description |
|---|---|---:|---|
| `clk` | Input | 1 | Clock |
| `rst_n` | Input | 1 | Asynchronous active-low reset |
| `init` | Input | 1 | Synchronous reload of initial CRC |
| `bit_valid` | Input | 1 | Enables one serial-bit update |
| `data_bit` | Input | 1 | Serial input bit |
| `crc_out` | Output | 8 | Current CRC state |

## Working principle
The feedback bit is `crc_out[7] XOR data_bit`. When `bit_valid` is high, the register shifts left and conditionally XORs the polynomial mask. The RTL default parameters are `POLYNOMIAL = 8'h0B` and `INIT_VALUE = 8'h00`; the supplied testbench also explicitly selects polynomial mask `8'h0B`.

## Supplied test sequence
The testbench uses a 10 ns clock period. It sends byte `8'hA5` MSB first over eight valid clock cycles and expects the CRC state to become `8'hEB`. It then streams `8'hEB` as the following byte and checks whether the resulting remainder is `8'h00`. The testbench prints the input bit, feedback calculation, register state, and hexadecimal CRC value for each bit.

## Run the simulation
Compile `crc8_serial.v` and `tb_crc8_serial.v`, select `tb_crc8_serial` as the simulation top, and run to completion.

## Important configuration note
The separate `crc8_parallel` project uses polynomial mask `8'h07` in its supplied testbench, whereas this serial project uses `8'h0B`. They are not directly equivalent configurations. Do not compare their outputs as though they implement the same CRC until the polynomial and all CRC conventions are aligned.

## Scope and limitations
The supplied testbench contains one payload vector and one loopback check. It does not include an independent reference model or randomized bit-stream testing.

## Future improvements
- Add multiple payload vectors and exhaustive short-message tests.
- Add an independent CRC reference model.
- Create a matched serial-versus-parallel test using identical polynomial, seed, bit order, and finalization settings.
