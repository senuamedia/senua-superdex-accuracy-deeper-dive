# Run 104: J12 (Study 36, amendment 2)

4 December 2026 UTC, the beta EC2 host, builds L and P25 (which carries J12's patch, superdex-v110 b1e1ddd0), the joint
rig's `grad=1` built with the private diffsim headers, by `host.sh`; read by `read.sh` (`reading.txt`).

**J12 validated.** The arm (1.849 kg at 0.475 m) through a transmission of ratio 1.07 driven by a damped displacement
actuator (target 0.415, stiffness 5.1, damping 25.8), one step of 10 ms from -0.190 rad and 0.82 rad/s. R: on v1.1.0
SuperDex's back-propagation gives the angle's derivative with respect to its starting value as 0.172, against 0.999 by
central differences (83% off: the transmission's previous-step term is the current-step force). K: with J12 (the energy's
derivative with respect to the previous displacement) it gives 0.999183510331 against 0.999183510333; the speed
component agrees on both. S: without the transmission, B's gradients equal A's. I: A's equal L's; P25's parts in run 102.
