# Sixty-second pre-registration: a stretched rod's bending stiffness (D6)

Registered 6 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item

**D6** (run 103, measured, not decided): SuperDex's rod bends `(l/L)^2` stiffer when stretched by `l/L`. In
`fem_rod.cpp` the bending strain is `kInt l / L^2` (`kInt`, the integrated curvature binormal at a node; `l` and `L`,
its current and reference Voronoi lengths).

**The right answer.** In the theory of extensible rods (Reissner 1972; Simo 1985) the bending strain is the curvature
per reference length, `kInt / L`, and the bending moment is `EI` times it. Against the curvature of the stretched
centreline that is a stiffness of `EI l/L`. SuperDex's strain gives `EI (l/L)^3`.

**The fix** (`SUPERDEX_ROD_BEND_REFERENCE_LENGTH`, superdex-evolved 1879f512, off unless set): the strain `kInt / L`,
and the current length's term dropped from its derivative. At rest the two are the same.

## The known answer

The rod is run 103's: `case=rod_cantilever dt=0.01 n=64 len=0.560 lin=0.129 ei=2.7 ea=215 secs=4 clampmid=1` (clamped
across the wall), pulled at the tip with `tipforce=38.7` N along the rod, under gravity g = 9.8.

For a rod stretched uniformly by `lambda` (read from the play: the tip's mean x over the last second over 0.560 m), the
small sag `w` of the stretched cantilever obeys the beam-column equation `EIe w'''' - T w'' = q` on `0 <= x <= ell`,
with `ell = lambda L`, `q = lin g / lambda` (the rod's weight per stretched metre), `T` the pull, clamped at `x = 0`,
and at the tip no moment and no transverse force. With `a = sqrt(T / EIe)`, `A = -q ell / T` and
`B = (q / (T a) - A sinh(a ell)) / cosh(a ell)`, the tip's sag is

    w(ell) = q ell^2 / (2 T) + (A sinh(a ell) + B (cosh(a ell) - 1)) / a.

The reader checks this formula first: at `T = 0.001` N (nearer zero, floating point loses it) it gives the textbook cantilever's `q ell^4 / (8 EI)` within
1 in 10,000.
- With the fix, `EIe = EI lambda` (the extensible rod).
- As shipped, `EIe = EI lambda^3`.

## Builds, arms and plays

The clean host procedure of run 142 (Ubuntu 24.04, clang 18, Meta's v1.1.0 from its repository) with the patch at
the commit that registers this study. Every switch at `0` except those an arm names; D1's clamp
(`SUPERDEX_ROD_STRONG_BC=1`) on in every arm on P, as run 103.
- **A**: D1. **B**: D1 and D6.
- The pulled rod (`tipforce=38.7`) and the plain one (`tipforce=0`), on A and B.
- Meta's tests on P with D1 and D6, and with D1 alone.
- Every part of `tools/plays/play_clean.sh` with the twenty switches plus D6.

## Lines

- **R62 (the defect, as the analysis says):** on A, the pulled rod's sag (the tip's mean y over the last second) is
  within 1 in 100 of the answer with `EI lambda^3`, and more than 1 in 100 from the answer with `EI lambda`.
- **K62:** on B, the pulled rod's sag is within 1 in 100 of the answer with `EI lambda`.
- **S62a (at rest the same):** on B, the plain rod's sag is within 1 in 1,000 of A's and of the textbook `q L^4 / (8 EI)`.
- **S62b (its derivatives):** every one of Meta's tests that passes with D1 alone passes with D1 and D6 (among them
  SuperDex's own rod consistency checks of energy, residual and Hessian).
- **S62c (nothing else breaks):** with the twenty plus D6, no rule of the thirty-seventh registration that holds on run
  142's B fails.

## Decision

**D6 validated** if R62, K62, S62a, S62b and S62c hold. If R62's first half fails (v1.1.0's sag is not the `EI
lambda^3` answer), the analysis is wrong and the item is traced again before any decision.
