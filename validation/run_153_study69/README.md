# Run 153: Study 69, does a soft cube creep on a slope (D3)

7 December 2026, 01:57 UTC, a clean host with stock v1.1.0 built from nothing. `host.sh` played, `read.sh` read;
outputs in `run153/`.

**D3 closed as not shown.** v1.1.0 holds the soft cube on the slope.

| Step | Sudden tilt: the sway's centre, last second | Sudden tilt: Study 61's statistic | Ramped tilt: travel, last second |
|---|---|---|---|
| 1 ms | 0.74 um/s | 119.0 um/s | 0.0 um/s |
| 0.25 ms | 0.18 um/s | 474.9 um/s | -0.2 um/s |

- **I69 held:** with `tiltramp` unset, the rig plays Study 61's v1.1.0 plays byte for byte.
- **R69a failed:** the centre of the cube's 7.4 Hz sway moves less than 1 um/s, against 10.
- **R69b failed:** with the tilt turned in over a second, the cube travels at most 0.2 um/s over the last second.
- Study 61's statistic (119.0 and 474.9 um/s, reproduced) is the undamped sway sampled at the end of the play
  (`trace_d3_sway`), not creep.
