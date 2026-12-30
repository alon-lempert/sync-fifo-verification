# Synchronous FIFO Verification

Parameterized synchronous FIFO in SystemVerilog, verified with a class-based testbench.

## Repository structure
- `rtl/` - FIFO design
- `tb/` - testbench: generator, driver, monitor, scoreboard, functional coverage and SVA assertions, plus a simple directed sanity test (`tb_sanity.sv`)
- `docs/` - verification plan

## Test scenarios
- Reset when the FIFO is partially full, empty and full
- Reset during write/read traffic
- Random fill and drain phases

## Error injection
Bugs were injected into the design to check that the scoreboard detects them. A stuck `full` flag was missed at first, because the random stimulus never filled the FIFO. After changing the constraints to favor writes, the bug was detected.

Three reset bugs were also injected: `rd_data` not cleared, a write pointer with synchronous instead of asynchronous reset, and writes not blocked during reset. The scoreboard detected all three. The first assertion missed the last bug, because the outputs were wrong only after reset was released. A second assertion that checks the next clock was added, and it detected the bug.

## Planned
- SVA assertions for flags, overflow/underflow protection and read latency
- Functional coverage for the remaining features in the verification plan
- Multiple WIDTH and DEPTH configurations

## Tools
Synopsys VCS on EDA Playground
