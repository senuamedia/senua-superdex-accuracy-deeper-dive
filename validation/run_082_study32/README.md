# Run 082: Study 32, articulation and its API (J4, J5, J6, J7, J10)

4 December 2026 UTC, the first EC2 host, builds L and P11 (`ports_v11.patch`, the set through J10), by `host.sh`, with
the options the registration's amendment 1 lists; read by `read.sh` (`reading.txt`) after amendments 1 and 2.

- **J4 validated.** v1.1.0's Newton-Euler terms give the chain's C as 2.8e-14 and 1.4e-14 N m; with J4 (C from the mass
  matrix's derivative) -0.0309229 and 0.0515150 at dt 0.01 and 0.001, against the double pendulum's -0.030923 and
  0.051515; M 0.651860, 0.136887, 0.036521 as it should be. The chain's motion unchanged (S).
- **J5 not validated.** R held (an active limit puts k dt^2 into M: 0.472060 against 0.285260 with no limit), but with
  J5's switch M is still 0.472060 and C -18.68: the patch, which destroys the clone's joint-limit constraints, did not
  act. To trace before J5 is played again (whether this rig's limit reaches the clone as a constraint the getter
  returns).
- **J6 validated.** Through link transforms v1.1.0 brings 3.95, -3.95 and 10.233185 rad back as -2.333, 2.333 and -2.333;
  with J6 each comes back as set to the printed digit. Targets set directly unchanged (S).
- **J7 validated.** Pushed into a limit at 0 with -5.91 N m and let go, with joint friction 2.44 N m: v1.1.0 ends 707
  urad past the stop (mean over 1 s to 1.5 s); with J7 it ends at the stop (0). The same play with no limit unchanged.
- **J10 validated.** A cube under a rotation lock with damping 0.0006 and no stiffness: v1.1.0's spin jumps up by 2.27
  rad/s where the rotation crosses pi; with J10 it only falls (largest one-step change -4,112 urad/s) through 4.23 rad.
  The same lock with no damping unchanged.

I: the 11 plays on A byte for byte L's, and P11's 17 parts (262 plays) byte for byte run 059's L. With all five
switches on together, the 262 standing plays are byte for byte A's (reported).
