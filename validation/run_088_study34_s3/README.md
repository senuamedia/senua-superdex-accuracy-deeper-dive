# Run 088: Study 34's S3 setting lines

4 December 2026 UTC, the joints EC2 host, SuperDex v1.1.0 as shipped (L), the scene player on Meta's three scenes with
the commands of seeds 34101 to 34103 (`actions/34/`), backward Euler, shipped settings, at the shipped 4 iterations and
at 16, by `host.sh`; read by `read.sh` (`reading.txt`).

**S3's setting (16 iterations) not validated.** R held: at the shipped 4 iterations the half_cheetah's solve stops short
of convergence on 18,593 of 21,600 steps (86.1%), the ant's on 16,009 (74.1%), cart_pole's on 21 (0.1%); the worst
residuals left are 712 and 2,650. K failed: at 16 iterations the half_cheetah still stops on 2,136 steps (9.9%) and the
ant on 579 (2.7%), against the registered 1 in 1,000; none diverged, and cart_pole converges on every step within 9.
The first record validated 200 iterations (its Study 14); 16 is not enough on these commands. The stop reason, S3's
second half, is played on its own patch.
