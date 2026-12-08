# Thirty-seventh pre-registration: every validated fix together, end to end

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration.

## The question

Do the fixes validated alone (Studies 25 to 36), played together on fresh numbers, hold every rule the first record and
this record set, and change nothing else beyond the gate's floor? The first record's twenty-third registration asked the
same of its patches A to G on v1.0.0 (its end-to-end decision did not fire); this asks it of v1.1.0 with the whole set.

## What is played (run 087)

Builds L and P (L with every patch of the studies whose fixes were validated, the patch set's single file committed to
the run's folder with its sha256 before any play; each fix behind its own switch, as validated). The numbers: drawn by
`play_25.sh`'s draw procedure on seed 37 (`tools/plays/play_37.sh` is `play_25.sh` with seed 37 and every validated
switch and setting in its configuration, committed before the run), with Meta's scenes on new commands (seeds 37101 to
37103). Played on L, on A (every switch off) and on B (every validated switch and setting on), every part.

## The lines

- **K:** every rule of `measure/runners/sx_study25_run.sh`'s measuring (the twenty-third's rules) on B, with the
  answers derived by `measure/runners/answers.sh` from play_37.sh's numbers; plus each validated study's K line on its
  own plays repeated here on the seed-37 numbers.
- **I:** every play on A byte for byte L's.
- **G:** the gate on every play of B against A outside the plays where some fix acts (as the rules say).
- **Decision:** the set is validated end to end when every K rule and I hold, and G where it is ruled. A failed rule is
  traced to the fix or fixes it involves and recorded; no fix is changed inside this study.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

**Numbers:** play_37.sh's numbers are drawn by play_25.sh's draw procedure on seed 37 and written into this
registration by an amendment before any play (with Meta's scenes' commands, seeds 37101 to 37103). The per-study K lines
repeated here are those whose quantities play_37.sh draws; the others are not repeated.

## Amendment 2 (4 December 2026, before any play of this study)

1. **The numbers** (`tools/plays/play_37.sh`, committed with this amendment): play_25.sh's draw procedure with the
   twenty-third's and the twenty-fifth's values marked as taken, then seed 37:

   ```
   S1_CUBE="mass=0.815 radius=0.0438"; S1_H0=0.083; S1_VX=2.96; S1_VXCHAIN=1.03; S1_MU=0.414; S1_VSLIDE=3.38
   S1_MUHOLD=0.469; S1_HOLD=2.2475418; S1_SLIP=4.4950836; S1_LIFT=23.961
   S2_MU=0.356; S2_VSTOP=1.12; S2_H0=0.071; S2_PAIR="massa=2.598 ra=0.308 massb=0.449 rb=0.0288"; S2_MUP=0.466
   S2_CARRY=6.9575198; S2_SLIP=20.8725594; S2_VSIDE=1.34; S2_VTOP=0.98
   PAIR_A="massa=4.055 ra=0.297 massb=0.608 rb=0.0259 mu=0.379 pusha=25.9789719"
   PAIR_B="massa=3.35 ra=0.298 massb=0.728 rb=0.034 mu=0.352 pusha=21.1012032"
   ARM="mass=2.367 radius=0.049 arm=0.382"; W1=1.75; W2=4.21; W3=5.78
   JT1=3.67; JT2=1.34; JT4=14.1778; JT5C=1.67; JT5T=2.65
   LIM="lo=-0.305 hi=3 limitk=2325"; LD1=16.3; LD2=166; LANGLE0=-0.33; LLIFT=17.7222024
   LONG=20
   CHAIN="mass1=1.048 mass2=0.858 radius=0.0475 arm1=0.292 len1=0.541 arm2=0.21"
   CFREE="angle2=-0.807 omega1=2.42 omega2=-0.73"; CSWING="angle1=0.334 angle2=-0.677"
   AXES="0.5,-0.57,-0.9 0.41,-0.61,-0.56 0.68,-0.83,-0.39 0.95,-0.96,-0.79 0.52,-0.14,0.9"
   ANGLES="7.05,-4 9.95,-7 9.82,-9 2.22,-9 1.74,-9 3.58,-10 9.45,-12 1.09,-14"
   CL_CUBE="mass=1.061 radius=0.0308"; CL_H0=0.063; CL_VX=3.12; CL_MU=0.412; CL_VSLIDE=3.65; CL_MUHOLD=0.401
   CL_HOLD=2.50171068; CL_SLIP=5.00342136; CL_LIFT=31.1934
   ROD="lin=0.132 ea=247 ei=2.8 len=0.439"; STRIP="rhoa=1.03 mmu=553 mlambda=0 len=0.384"; BAR="rho=1127 young=1850000 nu=0 len=0.344"
   CANT1="lin=0.125 ea=238 ei=3.1 len=0.473"; CANT2="lin=0.113 ea=199 ei=2.6 len=0.505"; CANT3="lin=0.135 ea=142 ei=4.3 len=0.648"
   FLOOR="mu=0.51"; FV0=0.82; FTILT=0.348; PATCH="size=0.213 rhoa=0.85"; SOFT="size=0.101 rho=1033"
   GRIP_CUBE="mass=0.137 half=0.0135 mu=0.49"; GSTRONG=7.5; GWEAK=0.99
   ```

   Meta's scenes on the commands of seeds 37101 to 37103 (`actions/37/`, with its SHA256SUMS). The right answers:
   `measure/runners/answers.sh` on play_37.sh's numbers, in `measure/runners/sx_study37_run.sh` (sx_study25_run.sh with
   that block; answers.sh reproduces Study 25's block value for value from play_25.sh's numbers).
2. **The B role** sets the twenty switches validated alone: SUPERDEX_FRICTION_STEP_NORMAL (C1), _DAMPING_UNILATERAL
   (C2), _INERTIA_TRANSPORT (J1), _LIMIT_UNILATERAL (J2), _ROD_STRONG_BC (D1), _DIVERGENCE_RESET (S1, S2),
   _DIVERGENCE_KEEP_ANCHORS (C12), _SPIN_REPORT_LOG (J8), _NE_MOMENTUM (J9), _OWN_SIDE_THICKNESS (D4),
   _ANCHORS_KINEMATIC (C8), _NE_TERMS_CORIOLIS (J4), _NE_TERMS_NO_LIMITS (J5), _JOINT_UNWRAP (J6), _JOINT_ANCHOR_LIMIT
   (J7), _ROTATION_RATE_RELATIVE (J10), _JOINT_WRAP (J11), _STOP_REASON (S3), _WAKE_ON_FORCE_CHANGE (S7),
   _RESTORE_VALIDATE (S8), with play_25.sh's recommended settings (Newton-Euler inertia: J3's setting). Not the first
   dive's C3 and C5 switches (not validated).
3. **The builds**: L, and P25 (`ports_v25.patch`, superdex-v110 35ade415: every patch written so far, each behind its
   switch; the unvalidated ones stay off). **L is played with every switch off** (SDX_SWITCHES=none), as A is: on L the
   rods' strong clamp (D1) would take a path v1.1.0 refuses. Run 102, every part, bench included.
