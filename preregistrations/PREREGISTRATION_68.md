# Sixty-eighth pre-registration: D2 with its ghost moving with the wall

Registered 7 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

**The item.** D2: v1.1.0 cannot clamp a rod at node 0 exactly; holding nodes 0 and 1 makes a cantilever stiff by
(1 - 1/N)^2. D2's end term (a bend-twist stencil at node 0 against a ghost edge behind the clamp, stiffness doubled)
failed in run 108: the step was unstable (`trace_d2_shape`). **The cause** (found on 7 December): SuperDex recentres a
rod's local frame on a middle node every step (`RecenterSolutionUsingPivotNode`, a translation), and node 0 is held in
world space, so it has a local displacement; the ghost took none, so the ghost edge turned by each step's shift over the
element length, and the term pulled with a moment of stiffness 2 EI / h one step late. **The fix** (SuperDex Evolved
9ccae65a): the ghost moves with node 0, so the ghost edge is the rest edge exactly. With recentring off, the original
term already passes, which is the causal check.

**Plays:** run 108's, unchanged, on P built from this commit's patch: its three cantilevers (`lin=0.114 ea=196 ei=5.0
len=0.581`, `lin=0.138 ea=235 ei=3.4 len=0.425`, `lin=0.142 ea=270 ei=4.0 len=0.450`) at 32, 64 and 128 elements,
`case=rod_cantilever dt=0.01 abstol=1e-4 reltol=1e-8`, every switch at 0 except: cm0_B1 (`clampmid=0`, D1), n0_B1
(`clampnode0=1`, D1), n0_B2 (`clampnode0=1`, D1 and D2), cm1_B1 (`clampmid=1`, D1), cm1_B2 (`clampmid=1`, D1 and D2);
`play_clean.sh`'s deform part with no switch (A) and with D1 and D2 in its recommended configuration (B2); Meta's suites
with D1, and with D1 and D2.

**Lines (run 108's, unchanged, and two more):**
- **R:** cm0_B1 at 64 elements sags at most 0.99 of the textbook (the registered clamp is stiff).
- **K:** n0_B2 within 1 in 1,000 of the textbook at 64 and 128 elements and 1 in 200 at 32, every cantilever.
- **S:** cm1_B2 within 1 in 10,000 of cm1_B1, every cantilever.
- **S-deform:** the deform part's shell and soft plays on B2 are A's byte for byte.
- **S-suites:** every one of Meta's tests that passes with D1 passes with D1 and D2.

**Decision:** D2 validated if R, K, S, S-deform and S-suites hold.
