# Run 151: Study 66b, viscous friction on the step's own normal force (C5 with C1)

7 December 2026, 01:03 to 01:17 UTC, run 143's clean host: v1.1.0 with the patch (C5's viscous change, SuperDex Evolved
1c6972e4) built from nothing. `host.sh` played, `read.sh` read; outputs in `run151/`.

**C5's viscous part not validated: much closer, not yet exact, and it costs 27 of Meta's tests.**

| Step | C1 alone | C1 and C5 | Known answer |
|---|---|---|---|
| 1/16 of 10 ms | 0.1435 | 0.2896 | 0.3 |
| 1/64 | 0.1184 | 0.2968 | 0.3 |

- **R66b held:** C1 alone leaves viscous friction 61% short in an impact.
- **K66b failed:** with C5 too it is 3.5% short at 1/16 and 1.07% at 1/64 (bound 1%), converging with the step. The known
  answer is the continuous law; a backward Euler step multiplies the speed by 1 / (1 + c_v dt f_N / m) rather than by
  the exponential, an error of order c_v dt f_N / m that is largest at the impact's peak force.
- **S66b-1 held:** with no viscous friction, C1 and C5 play byte for byte as C1.
- **S66b-2 failed:** 27 of Meta's `ContactAssembly` Viscous checks (Viscous, ViscousExplicit and ViscousPrevious over
  the body pairings) fail: viscous friction on the step's normal force is not the gradient of an energy within the step,
  the class of C1's cost.
