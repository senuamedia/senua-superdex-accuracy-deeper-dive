# Run 086: J5's second attempt (Study 32, amendment 3) and Study 31's C8 lines

4 December 2026 UTC, the first EC2 host, builds L and P14 (`ports_v14.patch`, the set through J5's second form), by
`host.sh`; read by `read.sh` (`reading.txt`).

**J5 validated (second attempt, fresh numbers, seed 3201).** R: v1.1.0's Newton-Euler terms give the arm's M as 1.087778
with an active limit of stiffness 6,466 (the registered prediction, 1.087778) against 0.441178 with none, and C -64.66.
K: with J5's second form (the clone's limits zeroed in place) M is 0.441178 and C 0 with the limit. S: the arm's motion
unchanged. I: the plays on A byte for byte L's; P14's 17 parts byte for byte run 059's L.

**C8 not validated.** R held: on v1.1.0 the held cube creeps relative to a floor moving at 0.55 m/s, 3,368 um/s at the
shipped step and 53,871 um/s at 1/16. K failed: with the patch the cube's speed relative to the floor is -550,000 um/s,
that is, it stands still in the world while the floor slides under it. Keeping the friction anchors held the cube to
points that did not move with the floor: the patch assumed a static collider's anchors are points in its own moving
frame, which this play shows false for a static plane given a velocity. S held (the floor at rest unchanged). The fix
must move the anchors with the collider's displacement each step; that is a new attempt, registered before it is played.
