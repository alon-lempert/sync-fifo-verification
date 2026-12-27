# Synchronous FIFO Verification

Parameterized synchronous FIFO in SystemVerilog, verified with a class-based testbench.

## Repository structure
- `rtl/` - FIFO design
- `tb/` - testbench: generator, driver, monitor, scoreboard and functional coverage, plus a simple directed sanity test (`tb_sanity.sv`)
- `docs/` - verification plan

## Test scenarios
- Reset when the FIFO is partially full, empty and full
- Reset during write/read traffic
- Random fill and drain phases

## Error injection
Bugs were injected into the design to check that the scoreboard detects them. A stuck `full` flag was missed at first, because the random stimulus never filled the FIFO. After changing the constraints to favor writes, the bug was detected.

## Planned
- SVA assertions
- Functional coverage for reset
- Multiple WIDTH and DEPTH configurations

## Tools
Synopsys VCS on EDA Playground
