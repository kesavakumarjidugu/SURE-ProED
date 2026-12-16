# Verification Report: Dual-Port RAM Testbench (`dpram_tb`)

## 1. Objective
The objective of this testbench (`dpram_tb.v`) is to functionally verify a parameterized synchronous Dual-Port RAM (`ram_dp`) with independent read and write ports. The verification environment validates:
- Directed read and write transactions across distinct memory addresses.
- Full-depth sequential write and read operations across all 256 memory locations (`DataDepth = 256`).
- Automated self-checking data integrity using scoreboard counters.

---

## 2. Testbench Architecture & Signal Configuration

### 2.1 Design Parameters
The testbench configures the Device Under Test (DUT) with the following parameters:

| Parameter | Value | Description |
| :--- | :--- | :--- |
| `DataWidth` | `8` | Width of each memory word (8 bits) |
| `DataDepth` | `256` | Total number of addressable memory locations |
| `AddrWidth` | `8` | Width of the address bus (2⁸ = 256 locations) |
| `MaskEnable` | `0` | Disables byte/bit-level masking for full-word writes |

### 2.2 Clock Generation
Two independent, 180-degree phase-inverted clocks with a **4 ns period** (250 MHz) drive the write and read ports:
- **`write_clk`**: Initialized to `0` and toggled every `#2 ns` (rising edges at `2 ns, 6 ns, 10 ns, ...`).
- **`read_clk`**: Initialized to `1` and toggled every `#2 ns` (rising edges at `4 ns, 8 ns, 12 ns, ...`).

Using phase-shifted clocks prevents simultaneous rising-edge setup/hold conflicts on shared addresses during concurrent read/write operations.

---

## 3. Functional Verification Phases

### Phase 1: Directed Manual Testing (`0 ns – 20 ns`)
The first `initial` block applies deterministic stimulus to verify basic port control:
1. **Initialization (`0 ns`)**: De-asserts `write_en` and `read_en` and resets address/data buses to `8'h00`.
2. **Sequential Writes & Reads (`4 ns – 16 ns`)**:
   - Writes `8'h56` to `8'h00`, `8'h23` to `8'h01`, and `8'h11` to `8'h02`.
   - Simultaneously asserts `read_en` to read back addresses `8'h00`, `8'h01`, and `8'h02` to verify synchronous read latency and output behavior.
3. **Write-Disable Verification (`16 ns`)**: De-asserts `write_en = 0` while driving `8'h56` onto `write_data` at address `8'h02` to ensure memory contents are preserved when write enable is low.

### Phase 2: Automated Full-Memory Sweep (`30 ns – 1060 ns`)
Three concurrent `initial` blocks automate full-range verification across all 256 addresses:

1. **Automated Write Loop (Port A)**
   - Starts at `30 ns` and asserts `write_en = 1`.
   - Synchronizes to `@(posedge write_clk)` with a `#1 ns` post-edge delay (preventing simulation race conditions) to write incrementing values (`0` to `255`) into addresses `0x00` to `0xFF`.
   - De-asserts `write_en` once all 256 locations are written.

2. **Automated Read Loop (Port B)**
   - Starts at `34 ns` (one clock cycle after writing begins so each address is written before being read).
   - Synchronizes to `@(posedge read_clk)` with a `#1 ns` offset to sequentially drive `read_addr` from `0` to `255`.

3. **Self-Checking Scoreboard (`TEST GENERATOR`)**
   - **Latency Synchronization**: Waits one initial `@(posedge read_clk)` cycle (`36 ns`) for the first read address to be registered, accounting for the RAM's 1-cycle synchronous read latency.
   - **Mid-Cycle Sampling**: On each subsequent `@(posedge read_clk)`, waits `#2 ns` so the DUT's non-blocking `read_data` output settles before evaluation.
   - **Comparison & Tracking**: Compares `read_data` against the expected value `k` across all 256 addresses, incrementing 9-bit counters (`[AddrWidth:0]`) `true` for matches and `false` for mismatches.

---

## 4. Simulation Output & Results
Upon completing all 256 comparisons, the testbench prints a summary report to the Vivado Tcl Console and halts simulation via `$stop`:

```text
---------------------
MEMORY TEST COMPLETED
ADDRESSES TESTED  :         256
ERRORS            :           0
RESULTS           : PASS
```

- **`ADDRESSES TESTED`**: Total number of verified memory locations (`256`).
- **`ERRORS`**: Total number of data mismatches detected (`0` on passing runs).
- **`RESULTS`**: Evaluates `true == DataDepth` to report `PASS` or `FAIL`.

* Refer images attached for TCL console output and Waveforms. 
