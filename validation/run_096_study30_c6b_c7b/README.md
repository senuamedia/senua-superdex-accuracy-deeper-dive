# Run 096: C6's second form and C7 with C6 on (Study 30, amendment 4)

4 December 2026 UTC, the joints EC2 host, builds L and P21 (`ports_v21.patch`, superdex-v110 5c39ce05), by `host.sh`;
read by `read.sh` (`reading.txt`).

**C6 not validated: its second form does not act either.** B is byte for byte A on every cloth play (seed 3002: landing
23,253 and 16,407 per 10,000 against mu = 4,580 on A and B alike). The trace in `validation/trace_cloud_contact` shows
why: on the cloth floor no sample has more than one contact, so there is nothing for one law per sample to merge; and
the excess the landing statistic shows is not friction (with C1 every contact's friction is within mu) but normal
forces tilted by the point cloud's sphere-centre normals. S held (the plane's plays unchanged) and P21's 17 parts held.

**C7 not read** (C6 not validated, as amendment 3 sets). Its switch moves the cloth readings by under 1.1%, and the
excess it was registered against is the tilted normals, not the grid gradient. C6 and C7 each need a play their own
mechanism decides: C6 one where samples do touch several collider points (a collider radius larger than the node
spacing), C7 one where the grid gradient alone sets the contact normal; and the point-cloud normals are a new
candidate item.

**Correction (same day, `validation/trace_c6_detection`):** the tilted normal forces are not the point cloud's
sphere-centre normals. On the cloth floor every contact is a cloth node against the cube's distance field (no
point-cloud collider takes part), so C6 cannot act there at any radius; the excess is the cube's edges meeting cloth
nodes that are all held in place. There is no new point-cloud item. C6 needs a pair whose collider is a point cloud (a
deformable body against a shell's or rod's point cloud); C7 a play where the grid gradient's length is the only change.
