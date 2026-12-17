# Birthday Detector Circuit (`010110000`)

Designed Mealy FSM sequence detector for the pattern `0101_10000` (corresponding to **May 16**)

## Design Details
- **Target Sequence:** `0101_10000` (9 bits)
- **FSM Type:** Mealy (output `y` depends on current state and input `x`)
- **Mode:** Non-overlapping (active) / Overlapping (commented out in `s8`)
- **States:** `s0`–`s8` (4-bit encoding)

### Ports
| Port | Direction | Description |
| :--- | :--- | :--- |
| `clk` | input | Clock signal |
| `rst` | input | Synchronous active-high reset |
| `x` | input | Serial input bit stream |
| `y` | output | Pulses high (`1`) when `0101_10000` is detected |

## State Transitions (Current Implementation)
| State | `x = 0` | `x = 1` | Output `y` |
| :---: | :---: | :---: | :---: |
| `s0` | `s1` | `s0` | `0` |
| `s1` | `s1` | `s2` | `0` |
| `s2` | `s3` | `s2` | `0` |
| `s3` | `s3` | `s4` | `0` |
| `s4` | `s4` | `s5` | `0` |
| `s5` | `s6` | `s5` | `0` |
| `s6` | `s7` | `s6` | `0` |
| `s7` | `s8` | `s7` | `0` |
| `s8` | `s0` *(non-overlap)* / `s1` *(overlap)* | `s0` *(non-overlap)* / `s2` *(overlap)* | `1` when `x = 0`, else `0` |

## Verification

Verified the circuit using both overlapping and non-overlapping condition with same testbench by modifying the state transition in sequence detector module.

* Refer the attached waveforms.
