# Run 083: Study 33's J11 lines (32-bit)

4 December 2026 UTC, the joints EC2 host, builds P12 (64-bit, `ports_v12.patch`, the set through J11), L32 and P12_32
(SuperDex's 32-bit default), by `host.sh`; read by `read.sh` (`reading.txt`) under amendment 1 (dt 0.01).

**J11 validated.** One arm, no gravity, no friction, released at 0.013 rad/s, 1 s. R: on v1.1.0 in 32-bit, from 2,602
rad the speed read back is 24,414 urad/s, 88% fast (float32's spacing at 2,602 rad, about 244 urad, rounds each step's
130 urad up). K: with J11 (the joint moved back by whole turns at each step's start) 13,015 urad/s from 2,602 rad and
13,000 from 0, within 1 in 100. S: the play from 0 rad byte for byte A's. I: both 32-bit plays on A byte for byte
L32's, and P12's 17 parts (262 plays, 64-bit) byte for byte run 059's L.
