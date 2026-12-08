# Thirty-fourth pre-registration: the solver's stops, failures, sleep and restore (S3, S6, S7, S8)

Registered 4 December 2026, before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md)
as committed with this registration. Evidence on other numbers: Study 24 (S3), run 075 (S7 not shown by a cube). The
rig options this study uses (`sleep=1`, `s8=1|2`) are in the record; one it needs for S6 (a body whose Newton system is
singular) is committed before the run.

## The items and their fixes

| Item | Defect | Fix | Switch or setting |
|---|---|---|---|
| S3 | At the shipped 4 iterations most steps stop short (ant 73.7%, half_cheetah 86.6%), and why cannot be seen (`Stopped` merges the iteration limit, the precision floor and a failed factorisation) | A setting: the iteration limit 16 (the first record validated 200 in its Study 14); and a stop reason exported in the solver statistics, written after this registration | rig `maxiter=16`; `SUPERDEX_STOP_REASON` |
| S6 | A failed linear solve is applied, or reported as `Stopped` (PCG through non-positive curvature, a failed LDLT leaving dx = 0, LU with no singularity check) | Breakdown handling, a descent fallback, and a non-finite state marked diverged; written after this registration | `SUPERDEX_LINEAR_FAILURE` |
| S7 | Rest requires `Converged`, so an island at rest whose steps end `Stopped` never sleeps | Rest judged on each actor's motion; written after this registration | `SUPERDEX_SLEEP_ON_MOTION` |
| S8 | A failed restore leaves the scene half overwritten (components written one type at a time) | Validate everything before writing; written after this registration | `SUPERDEX_RESTORE_VALIDATE` |

## Numbers

Seed 34: `tools/draw.sh 34 CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 H0S8:0.1:1:0.01 VX0S8:0.5:2:0.01`: cube 1.253
kg, half-size 0.0305 m; for S8 released from 0.80 m at 1.05 m/s. Meta's scenes' commands drawn by the record's
generator (`measure/instrument/sx_actions.sx`) on seeds 34101 (`cart_pole`), 34102 (`half_cheetah`) and 34103
(`ant`), committed to `actions/34/` before the run.

## What is played (run 084)

Builds L and P (L with the S3, S6, S7 and S8 patches). The player (`tools/sdx_player.cpp`) on the three scenes with the
new commands at the shipped step: at 4 iterations (L) and 16 (L, the setting); with the stop reason on (B). The ant at
rest (no commands) for 4 s with island sleeping on, at 4 iterations, on L, A, B (S7). The S6 body (L, A, B). The contact
rig's `s8=1` (a mismatched restore) and `s8=2` (a matching one) with the S8 numbers, on L, A, B. play_25.sh parts on A
and on B with each patch on.

## The lines

**S3** (the setting: no I) - R: on L at 4 iterations, more than 1 in 10 of the ant's and half_cheetah's steps end
Stopped. K: at 16 iterations, no more than 1 in 1,000 of each scene's steps Stopped and none diverged (the twenty-third
registration's B1 and B2). The stop reason (B): every Stopped step carries one reason, and the reasons' counts add up to
the Stopped count; S: on B the scenes' motion byte for byte A's (the reason is only reported).

**S6** - R: on L the S6 body's step is applied with a non-finite state, or reported `Stopped` with a non-finite state.
K: on B the step is reported `Diverged` or its state is finite, never a non-finite state reported as anything else.
S: on B, the cube's plays byte for byte A's.

**S7** - R: on L the ant at rest is never asleep in 4 s at 4 iterations. K: on B it is asleep within 2 s and stays
asleep. S: on B with sleeping off, byte for byte A's.

**S8** - R: on L, after the mismatched restore fails, the cube's position or velocity differs from its value before
the restore. K: on B the restore fails with its error and the cube's position and velocity are exactly those before it;
and the matching restore puts the cube back at its start exactly. S: on B, `s8=2` byte for byte A's.

**I** for each patch, and **G** on play_25.sh's parts, as the rules say.

## Amendment 1 (4 December 2026, before any play of this study; from the independent audit)

1. **The rig options S3 and S7 need are written before the run**: the player (`tools/sdx_player.cpp`) gains island
   sleeping, a mode with no commands (the robot at rest), a count of asleep steps, and, on B, the stop reason per stopped
   step. S3's K adds: no stop reason is a catch-all (each reason names one of: iteration limit, precision floor, failed
   factorisation, line search).
2. **S6's body** is a rigid cube whose inertia is set to zero (`SetInertiaProperties` with mass 1.253 kg and zero
   moments), pushed with a torque of 1 N m about x, backward Euler, the shipped linear solver (LDLT) and PCG; written as a
   rig option before the run.

## Amendment 2 (4 December 2026, before any play of this study)

**S8's fix, as written:** a restore takes a copy of the scene's state first and, if the restore fails, puts the copy
back (a transaction), rather than validating every component before writing. Both leave the scene as it was after a
failed restore, which is what K reads; K, R and S are unchanged.

## Amendment 3 (4 December 2026, before any S7 play)

1. **S7's fix, as written:** a Stopped stage is judged for rest as a Converged one is, by how far the solve moved its
   residual (resNorm / resNorm0, SuperDex's own rest value), rather than by a new measure of each actor's motion.
2. **The ant at rest** is one episode of 80 control steps with every command zero (`actions/34/ant_rest.txt`), 400
   solver steps at the scene's 10 ms (5 solver steps a control step): 4 s. "Asleep within 2 s" is the first asleep step
   at or before step 200; "stays asleep", no awake step after it. The player's new `sleep=1` (committed before the run)
   reports both.

## Amendment 4 (4 December 2026, before any play of the stop reason)

1. **The stop reason as written** (`superdex-v110` commit 03d394e3, `SUPERDEX_STOP_REASON`, on build P18, the set through
   that commit): `SolverStats::senuaStopReason` names one reason per Stopped step: 1 the iteration limit, 2 the
   relative step floor (the "precision floor": |dx| <= solRelTol |x| with every linear solve usable), 3 a failed linear
   solve (the "failed factorisation", or a Krylov breakdown: the linear solver reported Diverged), 4 no improvement (the
   "line search"), 5 the elapsed-time limit. 0 on a Stopped step is the unnamed catch-all. With several stopped stages
   or islands the step takes the first of 3, 4, 2, 5, 1 among them. The player prints the counts (`STATS
   stop_reasons`).
2. **Plays:** Meta's three scenes with `actions/34/`'s commands, backward Euler, the shipped 4 iterations, on L, A and
   B. **K:** on B, for each scene, the unnamed count is 0 and the five counts add up to the Stopped count. **S:** B's
   encoder readings byte for byte A's. **I:** A's byte for byte L's, and P18's parts byte for byte run 059's L. R is run
   088's (more than 1 in 10 of the ant's and half_cheetah's steps Stopped on L at 4 iterations: held, 74.1% and 86.1%),
   with v1.1.0 offering no reason beyond the status.

## Amendment 5 (4 December 2026, before any play of S7's second form)

Run 089 did not isolate S7: the resting ant converges with no iterations on 379 of 400 steps (trace,
`validation/trace_s7/`), yet never sleeps, because `SetExternalForcesOnDofs` wakes the actor on every call and the
player, like SuperDex Lab's environments, applies the command before every step. **S7's second form**
(`superdex-v110` commit 1594c0d9, `SUPERDEX_WAKE_ON_FORCE_CHANGE`, on build P19, the set through that commit): forces
equal to those already applied, on the same dofs, change nothing and wake nothing. The first form's switch
(`SUPERDEX_SLEEP_ON_MOTION`) is off in both arms.

- **Plays:** (1) the ant at rest (`actions/34/ant_rest.txt`, sleeping on, the shipped 4 iterations) on L, A and B;
  (2) the same with sleeping off on A and B; (3) the ant on `actions/34/ant.txt` (a new command every control step),
  sleeping on, on A and B.
- **R:** on L the ant at rest is never asleep. **K:** on B it is asleep at or before step 200 and no step after its
  first asleep step is awake. **S:** (2) and (3) on B byte for byte A's (a command that changes every 5 steps wakes the
  ant, and a wake restarts the count of rest steps, so it never sleeps there). **I:** A's plays byte for byte L's, and
  P19's parts byte for byte run 059's L.

## Amendment 6 (4 December 2026, before any play of S8's second registration)

Run 084 did not read S8: v1.1.0 refuses the registered mismatch (a second cube) before it writes anything. **S8 is
registered again on a restore that fails part way through its writes:** the rig's new `s8=3` restores from the saved
bytes cut to half their length (the header, the context components and the first entity component types are readable;
the read fails later). Every mode now prints `S8STATE`: the whole scene's state captured just before and just after the
restore, and how many of its bytes changed. **Fresh numbers**, seed 3401 on the registered ranges (`tools/draw.sh 3401
CUBE_MASS:1:2.5:0.001 CUBE_R:0.03:0.05:0.0001 H0S8:0.1:1:0.01 VX0S8:0.5:2:0.01`): cube 2.237 kg, half-size 0.0469 m,
released from 0.35 m at 0.73 m/s, dt 0.01, 1 s. The fix and its switch are unchanged (build P12 carries it; played on
P19, the newest set, whose A must still match L).

- **Plays:** `s8=3` and `s8=2` on L, A and B.
- **R:** on L, `s8=3`'s restore fails and the scene's state changed (bytes_changed above 0). **K:** on B, `s8=3`'s
  restore fails and bytes_changed is 0 (the scene exactly as before), and `s8=2` succeeds with the cube back at its
  start height exactly. **S:** on B, `s8=2`'s S8 and S8STATE lines equal A's. **I:** on A, both modes' numbers equal
  L's (the error message, which names the build's source folder, is left out of the comparison).
