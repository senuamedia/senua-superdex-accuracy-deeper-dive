# Run 107: P3 (Study 38, amendment 2): the lazy first Hessian

4 December 2026 UTC, the gamma EC2 host with nothing else running, builds L and P26 (superdex-v110 56111118), the scene
player on Meta's three scenes and the ant at rest, 5 plays of A and 5 of B alternating, by `host.sh`; read by `read.sh`.

**P3 not validated: the same physics, no faster.** Every B play's encoders are byte for byte A's (and A's L's), but the
median wall time changes by -4.8% (cart_pole, slower), -0.9% (half_cheetah), -0.9% (ant) and +0.7% (the ant at rest).
With the scene reloaded every episode (P1's cost, file cache off as shipped) the solve is a small part of the time, and
skipping the first Hessian when a step converges at once does not show. Recorded, not recommended.
