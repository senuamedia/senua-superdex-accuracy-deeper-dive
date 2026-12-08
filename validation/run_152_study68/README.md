# Run 152: Study 68, D2 with its ghost moving with the wall

7 December 2026, 01:39 to 01:53 UTC, run 143's clean host: v1.1.0 with the patch (D2's fix, SuperDex Evolved 9ccae65a)
built from nothing. `host.sh` played, `read.sh` read (run 108's R, K and S lines unchanged); outputs in `run152/`.

**D2 validated.** A rod can now be clamped at node 0 exactly.

| Cantilever | Elements | Textbook (nm) | Nodes 0 and 1 held (v1.1.0's clamp) | Node 0 with D2 | Off by |
|---|---|---|---|---|---|
| 1 | 32 | 3,182,552 | 2,987,019 | 3,186,029 | 1.1 in 1,000 |
| 1 | 64 | 3,182,552 | 3,084,164 | 3,183,703 | 3.6 in 10,000 |
| 1 | 128 | 3,182,552 | 3,133,295 | 3,183,123 | 1.8 in 10,000 |
| 2 | 32 / 64 / 128 | 1,622,154 | 1,522,354 / 1,571,950 / 1,596,993 | 1,623,808 / 1,622,623 / 1,622,327 | 1.0 in 1,000 / 2.9 / 1.1 in 10,000 |
| 3 | 32 / 64 / 128 | 1,783,259 | 1,673,699 / 1,728,128 / 1,755,665 | 1,785,136 / 1,783,833 / 1,783,507 | 1.1 in 1,000 / 3.2 / 1.4 in 10,000 |

- **R held:** v1.1.0's clamp (nodes 0 and 1 held) is stiff by (1 - 1/N)^2, 0.969 of the textbook at 64 elements.
- **K held:** with D2, every cantilever within 1 in 1,000 at 64 and 128 elements and 1 in 200 at 32; at most 3 Newton
  iterations a step (run 108: up to 200, and divergence at 128 elements).
- **S held:** across the wall, D2 changes nothing (within 1 in 10,000; in fact byte for byte); the deform part's shell
  and soft plays are unchanged; every one of Meta's tests that passes with D1 passes with D1 and D2.

The cause, found on 7 December: SuperDex recentres a rod's local frame on a middle node every step; node 0 is held in
world space, so it has a local displacement; the ghost behind the clamp took none, so the wall turned by each step's
shift and the term pulled a step late. The ghost now moves with node 0. Run 108's conclusion (the model over-stiffens)
was wrong; the shapes (`trace_d2_shape`) and this run show it.
