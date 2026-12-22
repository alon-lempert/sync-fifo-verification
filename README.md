# Synchronous FIFO – RTL and Verification

A parameterized synchronous FIFO in SystemVerilog, with a class-based verification environment built from scratch (no UVM).

**Status:** in progress. The environment, scoreboard and first functional coverage model are working. Assertions and more tests are next.

## Design
- Parameters: `WIDTH` (data width) and `DEPTH` (number of entries, power of 2)
- Full/empty detection using pointers with an extra wrap bit
- Registered read data (1 cycle latency)
- Writes when full and reads when empty are ignored

## Testbench

```mermaid
flowchart LR
  GEN[Generator] -->|mailbox| DRV[Driver]
  DRV --> IF[fifo_if]
  IF <--> DUT[sync_fifo]
  IF --> MON[Monitor + Coverage]
  MON -->|mailbox| SCB[Scoreboard + Reference Model]
```

- **Generator:** random transactions, with weights that control the write/read ratio
- **Driver:** applies reset and drives the DUT inputs
- **Monitor:** samples the interface every clock and collects coverage
- **Scoreboard:** compares read data and full/empty flags to a queue-based reference model

## Current test
`tb_top.sv` runs a write-biased phase to fill the FIFO, then a read-biased phase to drain it (`WIDTH=8`, `DEPTH=4`).

The current coverage model reaches 100%. It covers full/empty flag transitions, write while full and read while empty. It does not yet include every coverage item in the verification plan.

## Checking the testbench
I injected bugs into the DUT to make sure the testbench catches them:
- **Inverted read data:** caught by the scoreboard
- **`full` flag stuck at 0:** missed at first, because the random traffic never filled the FIFO. After adding write-biased constraints and more transactions, the scoreboard caught it.

## Status
| Item | Status |
|---|---|
| RTL | Done |
| Class-based environment and scoreboard | Done |
| Fill/drain random test | Done |
| Functional coverage | Partial |
| SVA assertions | Planned |
| Reset during operation | Planned |
| Multiple `WIDTH`/`DEPTH` configurations | Planned |

## Files
- `rtl/sync_fifo.sv` – the design
- `tb/tb_top.sv` – main testbench
- `tb/tb_sanity.sv` – simple directed test for viewing waveforms
- `docs/verification_plan.md` – full verification plan

## How to run
On EDA Playground with Synopsys VCS:
1. Paste `rtl/sync_fifo.sv` into `design.sv`
2. Paste `tb/tb_top.sv` into `testbench.sv`
3. Add the other `tb/` files as tabs with the same names (except `tb_sanity.sv`)
4. Run
