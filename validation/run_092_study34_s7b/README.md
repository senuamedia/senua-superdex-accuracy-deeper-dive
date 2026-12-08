# Run 092: S7's second form (Study 34, amendment 5)

4 December 2026 UTC, the geom EC2 host, builds L and P19 (`ports_v19.patch`, the set through S7's second form), by
`host.sh`; read by `read.sh` (`reading.txt`).

**S7 validated on its second form.** The ant at rest with zero commands applied before every step, sleeping on, the
shipped 4 iterations. R: on v1.1.0 it is never asleep in 400 steps (every `SetExternalForcesOnDofs` wakes it). K: with
the switch (a call with the forces already applied wakes nothing) it falls asleep at step 41 and stays asleep, 359 of
400 steps. S: with sleeping off, and with the moving ant (a new command every control step, 21,600 steps), B byte for
byte A's; the moving ant never sleeps on either. I: A's resting play byte for byte L's; P19's 17 parts byte for byte
run 059's L. S7's first form (stopped steps judged for rest) was not what kept the ant awake (run 089, trace).
