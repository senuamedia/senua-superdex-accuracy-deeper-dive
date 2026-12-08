# Run 101: C11's fix (Study 31, amendment 5)

4 December 2026 UTC, the gamma EC2 host, builds L and P24 (`ports_v24.patch`, superdex-v110 35ade415), fresh numbers
(seed 3103: cube 1.049 kg, friction 0.328, pushed with 2.394 N from 0.5 s), by `host.sh`; read by `read.sh`.

**C11 not validated as registered.** R held: on v1.1.0 under DIRK23 and symplectic DIRK12 the query's friction is up to
228% off the applied friction (and 41% off in the steady hold). K failed: with C11's fix the report is still 98% to 284%
off in the push's first steps, where a backward Euler reproduction of a DIRK step cannot match it whatever the friction
model. From 0.6 s on, though, the fix reports the applied friction within 5.2 in 10,000 at every step: it corrects the
steady report, which v1.1.0 gets 41% wrong. With N1 on, the query is still up to 19% off, a gap the fix does not reach
(the method then allows anchors). S held (backward Euler's plays and reports unchanged) and P24's 17 parts held. A
second registration would read the report outside the push's transient, which this study did not register.
