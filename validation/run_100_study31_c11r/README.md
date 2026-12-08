# Run 100: C11's R on L (Study 31, amendment 4)

4 December 2026 UTC, the beta EC2 host, SuperDex v1.1.0, the contact rig's `c11=1` on the registered cube (1.888 kg,
friction 0.559) pushed with 5.79 N from 0.5 s, under DIRK23 and symplectic DIRK12 at steps 1 and 1/16, by `host.sh`;
read by `read.sh` (`reading.txt`).

**R held.** Under DIRK23 at the shipped step the step applies -5.79 N of friction (exactly the push) while the contact
query, after `UpdateQueries`, reports -10.34 N: mu times the normal force, the full Coulomb limit for a cube that is not
sliding at that limit. The largest gaps: 211% (DIRK23, 1/1), 78% (DIRK23, 1/16), 187% (symplectic DIRK12, 1/1), 79%
(1/16). `UpdateQueries` reproduces the step under backward Euler, which allows elasto-plastic friction, after the
scene's own method cleared the anchors. C11's fix is played in run 101.
