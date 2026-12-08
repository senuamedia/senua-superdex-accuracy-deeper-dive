# Run 097: Study 35 (amendment 2): D3's R on L, D6's measurement

4 December 2026 UTC, the alpha EC2 host, builds L and P22 (`ports_v22.patch`, superdex-v110 b1e1ddd0), by `host.sh`;
read by `read.sh` (`reading.txt`).

**D3 not decided.** On the registered numbers (soft cube of side 0.091 m, 60,000 Pa, friction 0.436, tilt 0.175 rad)
R held by its statistic (119 um/s over the last second at 1 ms; 475 at 0.25 ms), but the cube slips after the sudden
tilt and then rings about a settled offset (about 0.5 mm and 0.95 mm), exactly as the trace on other numbers showed: no
creep, so no fix is written. **D6 not measured**: the rig's tip hold needs a boundary condition on the tip's axial
position alone, and v1.1.0 (with D1) requires all of a rod node's displacement components together; D6 needs an axial
load at the tip instead. P22's 17 parts held (J12's patch changes nothing with its switch off).
