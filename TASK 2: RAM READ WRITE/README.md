Dual-Port RAM and Memory Verification

1. Objective
Design and verify a 32-bit × 256-location Dual-Port RAM using the Verilog RAM implementation 
- RAM architecture and memory organization.
- Clocked memory read and write operations.
- Synchronous read latency.
- Testbench development.
- Waveform analysis.

2. RAM Specifications

 Parameter            Value 

 Data Width          32 bits 
 Memory Depth        256 locations 
 Address Width       8 bits 
 Total Capacity      8192 bits (1024 bytes) 
 Port A              Write 
 Port B              Read 
 Mask Enable          0 
 Read Operation      Synchronous 
 Write Operation     Synchronous 

3. RAM Architecture

The RAM consists of 256 memory locations, with each location storing 32 bits of data.
- Port A is used to write data into memory.
- Port B is used to read data from memory.
- Write and read operations use independent clocks.
- Data is written on the positive edge of the write clock.
- Data is read and registered on the positive edge of the read clock.

 **Basic RAM Operation**

The testbench demonstrates:
1. Writing data to an address using Port A.
2. Reading the same address using Port B.
3. Writing different data to another address.
4. Reading the second address.
5. Accessing different addresses through the two ports.

Example:

 Address  Written Data  Expected Read Data 

 10       12345678      12345678 
 20       ABCDEF12      ABCDEF12 
 30       11223344      11223344 
 40       55667788      55667788 


4. Read Latency

The RAM uses synchronous registered read operation.
The read operation is performed on the positive edge of `read_clk`.
Sequence:
1. Apply the read address.
2. Enable the read operation using `read_en`.
3. Wait for the positive edge of `read_clk`.
4. The corresponding memory data appears at `read_data` after that edge.

Read latency: One active read-clock edge.

**Conclusion**

The 32-bit × 256-location RAM was implemented using the generic Verilog RAM architecture.

The testbench successfully demonstrates basic read and write operations and performs automatic verification of all 256 memory locations.

The expected and received data are compared for every address. A zero error count confirms successful memory verification.

Thus, the RAM design and its read/write functionality are verified through simulation.
