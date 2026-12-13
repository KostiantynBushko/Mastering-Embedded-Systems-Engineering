# Module 03 — C for Embedded Systems

The C subset that actually works on a microcontroller, and the rules that keep
it safe once the device is shipped.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Notes](#notes)

## Objective

Write C that behaves predictably on hardware: no undefined behaviour, no
hidden memory traffic, and no surprises from the compiler's optimiser.

## Prerequisites

- Comfortable with C syntax, pointers, and arrays
- Basic understanding of big/little-endian and two's complement

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | The embedded C subset: what to include, what to avoid |

## Key topics

1. **Memory model** — `volatile`, `const`, `restrict`, and why the compiler is
   allowed to reorder or elide accesses to non-volatile memory.
2. **Fixed-width types** — `stdint.h`, `size_t`, `ptrdiff_t`, and the
   guarantees you actually get.
3. **Bit manipulation** — portable shifts, masks, and endian-neutral
   serialisation of on-wire/on-flash structures.
4. **Alignment and padding** — `offsetof`, `_Alignof`, and why
   `memcpy` beats pointer casts for register blocks.
5. **Static analysis** — MISRA C rules, what they protect against, and which
   ones pay for themselves.

## Notes

*This module has not been started yet. Use `make new-note MODULE=03-c-embedded
TITLE="..."` to create the first one.*
