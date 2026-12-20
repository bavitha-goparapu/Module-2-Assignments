Happy Birthday Sequence Detector Using Verilog

This project implements a digital birthday sequence detector using Verilog HDL. 
The birth month and birth date are combined to generate a 9-bit binary birthday pattern. 
The pattern is transmitted serially and received through a shift register. 
A comparator continuously compares the received sequence with the selected birthday pattern. 
When the complete sequence matches, the birthday detection output becomes HIGH for one clock cycle. Otherwise, the output remains LOW.

For December 3:
- Expected birthday sequence: `110000011`
- Received sequence: `110000011`
- Detection output: HIGH (1) when the complete sequence matches.
- Detection output: LOW (0) at all other times.

The detected sequence remains stored after detection.

