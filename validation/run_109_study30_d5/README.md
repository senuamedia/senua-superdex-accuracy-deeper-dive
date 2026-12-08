# Run 109: D5 (Study 30, amendment 5)

4 December 2026 UTC, the alpha EC2 host, builds L and P28 (superdex-v110 b37e5d0e, which carries D5's 0771043e), the
deformable rig's cloth patch with a contact skin 0.007 m below its midsurface (`skinoffset=0.007`, each skin node
weighted 1 to its own shell node), let go with the skin 0.01 m above the plane, by `host.sh`; read by `read.sh`.

**D5 validated.** R: on v1.1.0 the patch with the skin rests 0.489 mm above the plane, as without one: the skin's
reference positions are rebuilt from the skinning weights, so every skin node lands on the midsurface and the authored
7 mm offset is lost. K: with D5 (the skin keeps its authored reference positions) it rests 7.489 mm above the plane,
7,000,052 nm higher than A: the offset to 52 nm. S: the patch without a skin unchanged. I: A's play byte for byte L's,
and P28's 17 parts byte for byte run 059's L. Every step converged on every arm.
