# Sixty-ninth pre-registration: does a soft cube creep on a slope (D3)

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

**The item.** D3: a soft cube held on a slope below the friction limit creeps. Study 61's K61c failed (69.8 and 320.8
um/s with C3; v1.1.0 119.0 and 474.9 um/s). A trace of 7 December (`validation/trace_d3_sway`) found no creep behind
those numbers: every one of the 96 contacts keeps its friction anchor with zero slip from 1 s to 3 s; the cube sways
undamped at 7.4 Hz after the sudden tilt (presliding friction is elastic, as SuperDex documents, and the cube has no
material damping), and the statistic, the travel from 2 s to 3 s, samples two phases of that sway (playing 2.95 or
3.05 s instead of 3 s gives 9.7 and -48.5 um/s). This study decides D3 on v1.1.0 with two statistics that a sway
cannot fake: the centre of the sway, and the load applied quasi-statically.

**Plays** (the deform rig with this commit's `tiltramp`; v1.1.0, stock build L): Study 61's soft cube
(`case=soft_hold size=0.091 rho=1075 young=60000 mu=0.436 tilt=0.175 settle=0.5`) at dt 0.001 and 0.00025:
- **sudden**: the tilt at once (as registered in Study 61), 3 s;
- **ramped**: the tilt turned in over 1 s (`tiltramp=1`), 4 s.

**Lines:**
- **I69:** the rig with `tiltramp` unset plays Study 61's L plays byte for byte (run 143's `soft_*_L.txt`).
- **R69a (creep, by the sway's centre):** on the sudden plays, the centre of the sway (the mean of successive
  extrema, fitted over the last second, `cycles.awk`) moves more than 10 um/s at either step.
- **R69b (creep, under a quasi-static load):** on the ramped plays, the travel over the last second exceeds 10 um/s
  at either step.

**Decision:** D3's premise shown if R69a or R69b holds: a fix is then written and registered. If both fail, **D3 is
closed as not shown**: v1.1.0 holds the soft cube, and Study 61's and Study 35's readings were the sway.
