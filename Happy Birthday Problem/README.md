Happy Birthday Sequence Detector Using Verilog

This project implements a digital birthday sequence detector using Verilog HDL. 
The birth month and birth date are combined to generate a 9-bit binary birthday pattern. 
The pattern is transmitted serially and received through a shift register. 
A comparator continuously compares the received sequence with the selected birthday pattern. 
When the complete sequence matches, the birthday detection output becomes HIGH for one clock cycle. Otherwise, the output remains LOW.


| Birth Month | December (12) |
| Birth Date | 3 |
| Birthday Pattern | 110000011 |
| Hexadecimal Pattern | 183 |


| `o_tx_serial` | Serial transmitted data |
| `o_tx_valid` | Transmission valid signal |
| `o_birthday_pattern` | Selected birthday pattern |
| `o_detected_sequence` | Successfully detected sequence |
| `o_birthday_detected` | Birthday detection output |

For December 3:
- Expected birthday sequence: `110000011`
- Received sequence: `110000011`
- Detection output: HIGH (1) when the complete sequence matches.
- Detection output: LOW (0) at all other times.

The detected sequence remains stored after detection.

