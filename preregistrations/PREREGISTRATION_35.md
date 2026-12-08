# Thirty-fifth pre-registration: deformable materials (D3, D6)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Evidence on other numbers: Study 24 (D3). The deformable rig's option for a rod
stretched onto its length before it is let go (D6) is committed before the run.

## The items

| Item | Defect | What this study does |
|---|---|---|
| D3 | A soft cube on a tilt it should hold still creeps (2.8 mm/s at a 1 ms step); why is not traced | **Trace, then fix.** Run 085a traces the creep on these numbers (the contact samples, the anchors, the friction force each step) before any fix; the fix is written from what it shows, behind `SUPERDEX_SOFT_HOLD`, and committed to the run's folder before run 085b plays it. The lines below do not change with what the trace finds. |
| D6 | A rod's bending stiffness grows with its stretch squared (bending uses l/L squared; 44% at 20% stretch) | **A measurement.** It may be SuperDex's intent; this study measures it and records it for Meta. No fix is played. |

## Numbers

Seed 35: `tools/draw.sh 35 SOFT_SIZE:0.06:0.12:0.001 SOFT_RHO:900:1300:1 YOUNG:50000:200000:1000 MU:0.4:0.6:0.001
TILT:0.15:0.3:0.001 ROD_LIN:0.08:0.15:0.001 ROD_EI:2.5:5:0.1 ROD_LEN:0.4:0.6:0.001 STRETCH:1.05:1.25:0.01`: a soft cube
of side 0.091 m, density 1,075 kg/m3, Young's modulus 60,000 Pa, on a tilt of 0.175 rad with friction 0.436 (it holds:
tan 0.175 = 0.1768 < 0.436); a rod of 0.129 kg/m, EI 2.7 N m2, 0.560 m, stretched by 1.18.

## What is played (runs 085a, 085b)

Builds L and P (L with the D3 fix). The deformable rig's soft hold on the tilt at steps 1 ms and 0.25 ms, 3 s (settled
0.5 s first), on L (085a, with its trace) and on L, A, B (085b). The rod as a cantilever, clamped across the wall, 64
elements, unstretched and stretched by 1.18 (its rest length 0.560 / 1.18 m, held at 0.560 m by its clamp and a second
exact clamp on its tip's axial position only), on L and on P with D1 on (Study 26's switch, if validated).

## The lines

**D3** - R: on L, the soft cube creeps more than 100 um/s (mean over its last second) at 1 ms. K: on B, at most 10 um/s
at both steps. I, S, G as the rules (S: on B, the rigid cube's holds byte for byte A's).

**D6** (measured, not decided) - the stretched rod's tip sag over the unstretched one's, against 1 / 1.18^2 = 0.718 (the
claim) and against 1 (stiffness independent of stretch); written to the record with the formula SuperDex uses.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

1. **D3 is traced on other numbers**: run 085a traces seed 3501's draw of the same specs, not this study's, so the fix
   is not shaped on its own known-answer plays. D3's S plays the rigid cube's hold (the contact rig, `h0=0 secs=2
   mu=0.436`, the cube of Study 28's numbers) on A and B; I and G use play_25.sh's parts on A and on B.
2. **D6 is a measurement against SuperDex's own formula**: the stretched rod (EA drawn as `ROD_EA:150:300:1` with seed
   35 after the others: see the run) is read for its bending stiffness factor, against the factor the code's l/L^2 gives
   for that state, with the tension's own stiffening and the weight per length computed beside it; no right answer of
   0.718 or 1 is claimed.

## Amendment 2 (4 December 2026, before any play of this study's registered numbers)

1. **D3: no fix is written.** The trace on seed 3501 (`validation/trace_d3`) shows no steady creep to fix (a slip after
   the sudden tilt, then ringing about a step-dependent offset). D3's registered play is run on L alone (run 097), at 1
   ms and 0.25 ms as registered; its R is read. If R fails, D3 is recorded as not read; if it holds, the defect it shows
   is traced before any fix is written.
2. **D6 is measured on the patched build with D1 on** (`SUPERDEX_ROD_STRONG_BC`): v1.1.0 refuses boundary conditions on
   a rod, so it cannot hold the tip's axial position alone. Build P22 (the set through superdex-v110 b1e1ddd0, J12's
   patch). EA from the draw: 215 N. The rod as registered (0.129 kg/m, EI 2.7 N m2, 0.560 m, 64 elements, clamped across
   the wall, 4 s, dt 0.01, recommended settings), with the rig's `stretch=1.18` (made at 0.560 / 1.18 m, its tip's axial
   position ramped out to 0.560 m over 0.5 s and held) and `stretch=1` (made at 0.560 m, its tip's axial position held
   where it is: the same constraints, no stretch), and the plain cantilever (no tip hold). The tip's sag is the mean tip
   height over the last 0.5 s. Written to the record beside: SuperDex's bending factor for the stretched state (its
   l/L squared: 1.18^2), the tension EA (S - 1) = 38.7 N and its own stiffening of the sag, and the weight per stretched
   length. Nothing is decided.

## Amendment 3 (4 December 2026, after run 097's D6 plays failed at the clamp, before any further D6 play)

v1.1.0 holds a rod node by boundary conditions only on all its components, so the tip cannot be held on its axial
position alone. **D6 is measured with the rod stretched by load instead**: the deformable rig's `tipforce=` pulls the tip
along the rod with EA (S - 1) = 215 x 0.18 = 38.7 N, ramped in over 0.5 s, and the rod as registered otherwise (made at
0.560 m, 64 elements, clamped across the wall, 4 s, dt 0.01). Played on L (its clamp by node constraints) and on P25
with D1 on (its clamp by boundary conditions), each pulled and plain (run 103). Read: the tip's sag (mean height over the
last 0.5 s), the tip's axial movement (its stretch), and SuperDex's bending factor for the measured stretch, (l/L)^2;
the tension's own stiffening is computed beside. Nothing is decided.
