# Run 098: C9's and C10's R on L (Study 31, amendment 3)

4 December 2026 UTC, the gamma EC2 host, SuperDex v1.1.0, the deformable rig's soft hold on the registered numbers (the
soft cube of side 0.066 m, friction 0.559, the hold as a tilt of 0.30346 rad = atan(0.56 mu) from 0.5 s, 2 s, dt 0.01
and 0.000625), on a held soft block, on a rigid box on the plane, and on the plane (the control), by `host.sh`; read by
`read.sh` (`reading.txt`).

No floor shows creep. At dt 0.01 the cube shifts 0.30 to 0.40 mm at the tilt and then sticks exactly. At 0.000625 it
rings about a settled offset on every floor, the plane included. **C9 not read** (R failed: 0.0 and 2.0 um/s on the
soft block). **C10 not decided**: its R held by the registered statistic (the net movement from 1 s to 2 s, -160.7 um/s
on the box) only because that statistic catches the ringing mid-cycle (the control on the plane reads -100.9 um/s the
same way); the timeline shows no creep, so the two-law premise is not shown and no fix is written. Deciding C10 needs a
statistic that separates creep from ringing.
