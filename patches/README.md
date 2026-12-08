# Patches

For SuperDex v1.1.0, in [`v1.1.0/`](v1.1.0/). Apply one of them to a clean v1.1.0:

- [`superdex_universal.patch`](v1.1.0/superdex_universal.patch): every fix and every performance patch.
- [`superdex_performance.patch`](v1.1.0/superdex_performance.patch): the exact speed-ups alone, for stock physics.

How to apply them, the switches, and what has been checked: [`v1.1.0/README.md`](v1.1.0/README.md).

The first audit's patches for v1.0.0, and their ledger, are in its own repository:
[senua-superdex-accuracy/patches](https://github.com/senuamedia/senua-superdex-accuracy/tree/main/patches). Records here
made before 8 December name `v1.1.0/superdex_evolved.patch`, the fixes alone, at the SuperDex Evolved commit each
record states; the universal patch replaced it on 8 December, so that the fixes are never applied without the
performance work. With `SUPERDEX_PERFORMANCE=0` the universal patch runs the fixes alone.
