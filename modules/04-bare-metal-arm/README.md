# Module 04 — Bare-Metal ARM (Cortex-M)

Firmware from reset vector to blinking LED, with no operating system underneath.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Toolchain](#toolchain)
- [Notes](#notes)

## Objective

Bring up a Cortex-M board from scratch: startup code, memory layout, linker
script, peripheral configuration, and a working interrupt handler.

## Prerequisites

- Module 03 (embedded C fundamentals)
- Basic digital electronics: voltage levels, clocking, reset

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | Reset, vector table, and startup code |
| 2 | *planned* | Linker scripts and the memory map |
| 3 | *planned* | MMIO and the peripheral register model |

## Key topics

1. **Reset and vector table** — the Cortex-M boot sequence and the initial
   stack pointer value.
2. **Startup code** — `.data`/`.bss` initialisation, `SystemInit`,
   the jump to `main()`.
3. **Linker scripts** — `MEMORY`, `SECTIONS`, regions vs. segments, and where
   each section lands in flash and RAM.
4. **Memory-mapped I/O** — `volatile` register access, read-modify-write on
   peripheral registers, and memory barriers.
5. **Interrupts** — NVIC priority grouping, tail-chaining, and why
   `__attribute__((interrupt))` changes the epilogue.
6. **Clock trees** — PLL configuration, the relationship between source and
   bus frequencies, and calculating peripheral dividers.

## Toolchain

```shell
arm-none-eabi-gcc --version
arm-none-eabi-objdump -h build/app.elf
```

## Notes

*Not started yet. Use `make new-note MODULE=04-bare-metal-arm TITLE="..."`.*
