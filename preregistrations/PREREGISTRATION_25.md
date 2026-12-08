# Twenty-fifth pre-registration: the A/B gate calibrated on SuperDex v1.1.0, and the first dive's ports each held to their rules alone

Registered 4 December 2026 (Sydney), before any registered play of this study existed. Its probes (runs 057 and 058,
and probe 2 on run 058's plays) were made on throwaway numbers, never on the numbers this study plays.

## The questions

1. **The gate.** Is Senua AI Measure (the paired-residual gap instrument, unchanged), declared on arithmetic
   regrouping (SuperDex v1.1.0 against the same source built with `-ffp-contract=off`), a calibrated "nothing else
   changed" gate for a code change to SuperDex? The thesis is in Senua AI's internal engine record (not published): G0
   and F0 to F4 below are its falsifiers, unchanged.
2. **The ports.** Run 057 ported five of the first deep dive's patches to v1.1.0 (`validation/run_057_port_probe/
   ports_v2.patch`), each behind its switch. Played one at a time, does each change nothing when off and meet its known
   answer when on?

   | Port | Defect | First-dive patch | Switch |
   |---|---|---|---|
   | C1 | Friction at an impact arrives a step late | F | `SUPERDEX_FRICTION_STEP_NORMAL` |
   | C2 | The ground pulls a lifting body with contact damping on | B | `SUPERDEX_DAMPING_UNILATERAL` |
   | C5 | Friction ignores the damping part of the normal force | A | `SUPERDEX_FRICTION_FULL_NORMAL` |
   | J2 | A damped joint limit holds a leaving joint back | D | `SUPERDEX_LIMIT_UNILATERAL` |
   | J1 | Free motion loses speed | G | `SUPERDEX_INERTIA_TRANSPORT` |

## What is played

Run 059, `validation/run_059_study25/host.sh`, on one AWS EC2 host (Ubuntu 24.04, Clang 18), the record copied to it
as `git archive` of this registration's commit (its checksum written by the script):

- **Builds**, each 64-bit, Release, HDF5 on, as `docs/reproduce.md` configures, each one's compiler flags checked
  before any play: **L** v1.1.0 as shipped; **N** with `settings.cmake`'s non-Debug `-ffp-contract=fast` set to off
  (one line); **O** at `-O2`; **P** v1.1.0 with `ports_v2.patch` (sha256 77a61adad1b7dcd8e73816cc527f145ac50c18c56cfc07d2f0de362a6833ea38),
  whose flags must be L's.
- **Plays**: `tools/plays/play_25.sh`, parts suites, items, arm, chain, joints, limits, cloud, deform, grip, bench, on
  L, N and O; on P with no switch (**P0**, `SDX_SWITCHES=none`); on P with each port alone (**P_C1**, **P_C2**,
  **P_C5**, **P_J2**, **P_J1**: `SDX_SWITCHES` naming that switch); on P with every switch (**P_all**).
  `play_25.sh` is `play_23.sh` with the numbers below and two additions: the switch list and the planted changes.
- **Planted on L** (the gate's calibration): the suites with every friction coefficient x 1 (**ctl**, a control),
  x 1.0025 (**mu025**), x 1.005 (**mu05**), x 1.01 (**mu1**), x 1.02 (**mu2**); the contact penalty at 1.0025e9, 1.005e9,
  1.01e9 and 1.02e9 (**pen025**, **pen05**, **pen1**, **pen2**); the limits with both dampings x 1 (**ldctl**), x 1.0025,
  x 1.005, x 1.01, x 1.02 (**ld025**, **ld05**, **ld1**, **ld2**). v1.1.0's default penalty is 1e9 (`contact_params.h`
  line 107).

## The numbers

Drawn from seed 25 by the procedure of `play_21.sh` and `play_23.sh` (`play_25.sh draw`), on the twenty-third's
ranges, with every value the twenty-third drew excluded (its draw is made first, silently) as well as the record's
earlier values. `play_25.sh block` forms the registered lines from the draw with the twenty-third's derivations (pushes
0.6 and 1.2 of mu m g; a lift 3 m g; a pair's push half and one and a half times mu (ma + mb) g; the hold ratio times m
g arm, rounded to four places as the twenty-third's; a lift twice m g arm); on seed 23 it gives the twenty-third's
numbers value for value. Meta's three scenes are played on new seeds of the record's generator
(`measure/instrument/sx_actions.sx`, which re-makes the twenty-third's commands byte for byte): 25101 (`cart_pole`, 108
episodes of 100 control steps), 25102 (`half_cheetah`) and 25103 (`ant`, 108 of 40), in `actions/25/`; none is the
same as any of the record's 31 earlier command files.

## How each line is read

### The gate (G): the gate program of Senua AI's internal engine record at commit 362ac5ad0fa0bb6e5575ffdd0eed87b66ac8e71c

The thesis's falsifiers (the internal record, the same commit), read as follows.
Seed 25. Pools: **contact** (`s1/final,s2/final,items,cloud_final,cloud_stock`), **joint**
(`arm_stock,arm_final,joints_final,joints_stock,limits_final`), **deform** (`deform_stock,deform_final`), **bench**;
the planted sources on the folders they were planted in (`s1/final,s2/final`; `limits_final`). Folds 0, 1 and 2 (held
out). **The bound is 2 in 100 of the windows read, applied to each column (each channel, read by its own declared
normal) of each pool in each fold**, never to a sum over columns. A column or fold with no usable normal is not read
and is reported.

- **G0 calibration:** L against the floor declared on N: at most 2 in 100, every column, pool and fold.
- **F0 calibration:** O against the same floor: at most 2 in 100, every column, pool and fold.
- **F1 detection:** each 1% plant flags every play where it acts, a play being flagged when in at least one column
  more than 2 in 100 of its windows read are flagged: mu1 on the suites' slide, hold and slip plays; pen1 on the
  suites' rest plays; ld1 on the limits' release plays (rel1, rel2). Every such play read in a fold.
- **F2 place:** mu1 on the suites' hold and slip plays read in a fold (pushed a quarter of the way through): in every
  column, the flagged windows ending in the first quarter at most 2 in 100 of that quarter's windows, summed over those
  plays.
- **F3 size:** across 0.25%, 0.5%, 1% and 2% of each plant, the gated magnitude strictly increasing, on every play and
  column that F1 found flagged at 1%.
- **F4 silence:** mu1 on the first suite's free plays (a cube in flight): at most 2 in 100, every column and fold read.
  (Joint damping on a free-falling cube is true by construction: the contact rig has no joint; reported.)
- **C0 controls:** ctl's suites and ldctl's limits byte-identical to L's. If not, F1 to F4 are not read.

**Decision (v2's):** all of G0 and F0 to F4 hold: the gate is the "nothing else changed" gate of the next
registrations. G0 fails: the instrument is not calibrated on these streams; the gate is not used. F0 fails: the
regrouping floor is too narrow; declare on the sensor model alone and register again. F1, F3 or F4 fails: the gate is
not used for the play family where it failed. **Known before this play** (v2, from the probes on throwaway numbers):
G0 in single columns of the deformable pool and the chain, F0 on the deformable pool and F2 in fold 0 all exceeded the
bound there.

### The ports

- **I identity:** every play of P0 byte-identical to L's, every part; and every stock-role play of P_C1, P_C2, P_C5,
  P_J2, P_J1 and P_all byte-identical to L's.
- **K known answers**, each port's folder read by `measure/runners/sx_study23_run.sh` (with `measure/sx_contact.sx` as
  `measure/README.md` cites), each line HELD:
  - **K_C1** (P_C1): `F2_T05_within_1_in_100_of_the_law`, `F4_K3_no_suite_step_stops`, `F4_K3_no_suite_step_diverges`.
  - **K_C2** (P_C2): the first suite's T09 (the ninth digit of `F3_K1_first_suite_all_ten`'s code is 1),
    `P2_lift_never_pulls`.
  - **K_J2** (P_J2): `L2_release_speed_damping_1`, `L2_release_speed_damping_2`, `L2_released_at_the_coarser_steps`,
    `L3_lifted_off_the_limit`, `L4_no_limit_step_stops_or_diverges`.
  - **K_J1** (P_J1): `G2_one_arm_keeps_its_speed_1.93`, `_3.37`, `_5.38`; `G4_momentum_kept_solver_converged`,
    `G4_energy_drift_shipped_step`, `_quarter_step`, `_sixteenth_step`; `G5_energy`, `G5_momentum`; the four `G6_`
    lines; `G7_no_step_stops`, `G7_no_step_diverges`; `G8_JT1_a_free_arm_keeps_its_speed`, `G8_J2_a_driven_arm`,
    `G8_J4_slip_at_its_right_answer`; `J1_a_free_arm_keeps_999_in_1000`; `J5_no_arm_step_stops_or_diverges`; and on
    Meta's scenes `B1_` and `B2_` for each of the three.
  - **C5** has no known-answer play yet; it is held to I alone here.
- **The defect without the port (reported):** the same lines read on P0.
- A port is validated on v1.1.0 when I and its K lines hold.

### Reported, not ruled

- Each port's gate reading: P_X read as the test source against L, every pool and fold, by kind of play.
- P_all read by `sx_study23_run.sh` (the recommended configuration on v1.1.0; run 057 found its arm overshoot at the
  shipped step, V2).
- The chain and the gripper read in sample (they have no held-out normal at these play lengths).

## What makes the study incomplete

A build or play missing, a flag check failing, a control that differs (F1 to F4 then unread), or a reading that does
not run. Each is recorded as measured; nothing is played again with other numbers.

## Amendment 1 (4 December 2026, after the plays and before any known-answer line was read)

**The defect.** "K known answers" above names `measure/runners/sx_study23_run.sh`. That runner carries the twenty-third
registration's right answers written into it (its block "the registered right answers and bounds, from the fresh
numbers of play_23.sh": the friction 3,880 per 10,000, the arm's spin and torque answers, the damped limit's rest band,
release speeds and lift, the cantilevers' sags and others). Read on this study's seed-25 plays it judges them against
seed-23 answers (found on run 061's design probe: T02 and T05 read 4,209 against "3,880", where seed 25's coefficient
0.421 gives 4,210). Its output on run 059 was written by `read.sh` and set aside unread
(`validation/run_059_study25/reading_ports_STUDY23_ANSWERS_not_read.txt` and each folder's
`reading_STUDY23_ANSWERS_not_read.txt`).

**What replaces it.** The K lines are read by `measure/runners/sx_study25_run.sh`: `sx_study23_run.sh` with its answer
block derived from this study's numbers (`play_25.sh block`) by `measure/runners/answers.sh`, which states each
answer's formula and must reproduce the twenty-third's block value for value from the twenty-third's numbers before
it is used. An answer it cannot reproduce from the twenty-third's numbers is not derived, and every K line that needs
it is not read in this study (named in the run's README before the reading). Nothing else of the registration changes.

## Amendment 2 (4 December 2026, before any known-answer line was read)

The same defect in this registration's own text: K_J1 names `G2_one_arm_keeps_its_speed_1.93`, `_3.37` and `_5.38`, the
twenty-third's release speeds. The runner names each of those lines by the release speed it plays (`W_LIST`), and this
study plays 1.55, 3.75 and 4.75 rad/s (`play_25.sh`). K_J1 reads `G2_one_arm_keeps_its_speed_1.55`, `_3.75` and
`_4.75`: the same rule on this study's three speeds. `measure/runners/answers.sh` derives every answer of the
twenty-third's block (42 values, each reproduced from the twenty-third's numbers), so no K line goes unread for want of
an answer. Nothing else changes.
