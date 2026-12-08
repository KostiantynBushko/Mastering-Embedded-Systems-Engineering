# Module 08 — Debugging & Testing

Finding the fault and preventing it from coming back.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Toolchain](#toolchain)
- [Notes](#notes)

## Objective

Instrument a system for observability, debug under JTAG and in production,
and build a test suite that runs on both host and target.

## Prerequisites

- Modules 01–07 (applied across the stack)

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | Debugging with GDB and OpenOCD |
| 2 | *planned* | Logging, tracing, and performance measurement |
| 3 | *planned* | Unit, integration, and hardware-in-the-loop testing |

## Key topics

1. **JTAG debugging** — OpenOCD/JLink setup, GDB remote targets, breakpoints
   in flash, and watchpoints.
2. **Core dumps** — enabling them, `gdb` post-mortem analysis, and extracting
   them from a field device.
3. **Logging** — `syslog` vs. journald vs. `dmesg`, log levels, rate limiting,
   and what to log in production.
4. **Tracing** — ftrace, tracefs, perf, and BPF for latency analysis.
5. **Profiling** — `perf`, `valgrind` on target, heap analysis, and finding
   the allocation that leaks.
6. **Testing pyramid** — host unit tests (Unity/CMock), integration tests in
   QEMU, and HIL on real hardware.
7. **CI** — building and testing in a container, and gating merges on the
   test suite.

## Toolchain

```shell
gdb --version
valgrind --version
```

## Notes

*Not started yet. Use `make new-note MODULE=08-debug-testing TITLE="..."`.*
