# Module 05 — RTOS

Scheduling, synchronisation, and the timing analysis that decides whether a
real-time system actually meets its deadlines.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Toolchain](#toolchain)
- [Notes](#notes)

## Objective

Design and reason about a concurrent firmware built on FreeRTOS (or Zephyr),
and demonstrate that worst-case execution time fits inside the deadline.

## Prerequisites

- Module 03 (embedded C)
- Module 04 (bare-metal ARM — interrupts and timers)

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | Kernel concepts: tasks, states, and the tick |
| 2 | *planned* | Queues, semaphores, and mutexes |
| 3 | *planned* | Priorities, inversion, and deadline analysis |

## Key topics

1. **Task model** — states, transitions, the idle task, and what the tick
   actually costs you.
2. **Communication** — queues vs. mailboxes vs. event groups; choosing by
   latency and copy cost.
3. **Synchronisation** — mutexes vs. binary semaphores, priority inversion and
   the priority-inheritance protocol.
4. **Timing** — WCET, deadline miss, rate monotonic analysis, and D/R
   admission tests for a fixed-priority system.
5. **Interrupt context** — what may and may not be called from an ISR, and
   deferring work safely.
6. **Zephyr comparison** — the same problems solved with a different model.

## Toolchain

```shell
# FreeRTOS + Cortex-M
arm-none-eabi-gcc --version
```

## Notes

*Not started yet. Use `make new-note MODULE=05-rtos TITLE="..."`.*
