# Run 099: Study 28's N1 lines

4 December 2026 UTC, the gamma EC2 host, builds L and P23 (`ports_v23.patch`, superdex-v110 8ae0a2c1, the set through
N1), by `host.sh`; read by `read.sh` (`reading.txt`).

**N1 not validated, though it removes the creep.** The hold (cube 1.776 kg, friction 0.436, pushed at 0.58 of mu m g
from 0.5 s) under DIRK23, symplectic DIRK12 and SDIRK22: on v1.1.0 the cube creeps at 10,558 um/s in all six plays
(those methods use velocity-regularised friction). With N1 (elasto-plastic friction, the anchors advanced from a
collision detection pass at the step-end state) the cube no longer creeps: DIRK23 at the shipped step holds exactly,
and elsewhere the mean speed is within 49 um/s of zero. But under the energy-conserving methods the cube oscillates on
its anchors' elastic spring at up to 8.5 mm/s, undamped, and K (at most 10 um/s, the mean from 1 s to 2 s) failed at
16, 49 and 18 um/s because that window catches the oscillation mid-cycle. S held (backward Euler, BDF2 and DIRK22
unchanged; P23's 17 parts unchanged with N1 on) and I held. A second registration would read the hold's drift over
whole oscillation periods, and record the undamped anchor oscillation as its own finding.
