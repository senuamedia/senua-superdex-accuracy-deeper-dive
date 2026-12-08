# Run 059: the twenty-fifth registration's plays (Study 25)

4 December 2026 UTC, under [`preregistrations/PREREGISTRATION_25.md`](../../preregistrations/PREREGISTRATION_25.md)
(registered at e217a7f, before any of these plays), on one AWS EC2 c7i.4xlarge (Ubuntu 24.04, Clang 18; `machine.txt`),
by `host.sh` (the registered script; the record sent as `git archive` of e217a7f, `record.sha256`).

## What was played

As registered: four builds of SuperDex v1.1.0, 64-bit, Release, HDF5 on, each one's flags checked before any play
(`builds.txt`): **L** as shipped, **N** at `-ffp-contract=off` (`src-N.diff.txt`, one line), **O** at `-O2`, **P** with
`validation/run_057_port_probe/ports_v2.patch` (`ports.sha256`, `src-P.diffstat.txt`); the rigs built against each
(`rigs.txt`); `tools/plays/play_25.sh` on L, N, O, P0, P_C1, P_C2, P_C5, P_J2, P_J1 and P_all, and the planted
changes on L (`ctl`, `mu025` to `mu2`, `pen025` to `pen2`, `ldctl`, `ld025` to `ld2`). Every play's log is beside its
folder.

## Two things that went wrong, and what was done

1. **The script was overwritten while it ran.** At 05:02 UTC, after build N, an upload of run 060's script to the same
   file name ended this run silently (bash reads its script as it goes). It was restarted at 05:10 with the registered
   script under another name (`host059.sh` on the host, byte-identical to `host.sh` here); builds L and N were kept by
   their markers. The host log carries the note.
2. **Two of the three scene command files were missing.** The registration names `actions/25/` with three files; its
   commit held only `cart_pole.txt`, because the generator exits 42 when it has written and that ended the shell chain
   after the first file. So the bench part of every play set played `cart_pole` alone (`sdx_player: cannot read ...
   half_cheetah.txt`, `ant.txt` in the `.out` files). The two files were then made from the registered seeds 25102 and
   25103 by the record's generator (commit 87717af; `cart_pole.txt` re-made byte for byte; none of the three is the same
   as any of the record's 31 earlier command files), and **only the missing scenes were played**, on the same host,
   builds, rigs and record copies, by `host_bench.sh` (play_25.sh's bench part plays only what is not yet in a folder's
   stats). Before they were played, only the bench part's stats files had been opened, to see which scenes had played
   (cart_pole's stop counts were seen there); no rule of this run had been read.

## Readings

### The gate (`reading_gate.txt`, read by the internal engine record's gate reader; `measure_gap/`)

C0, the planted path's controls: the five control sets byte for byte L's (HELD). Each falsifier of the gate's thesis
(the internal engine record), by held-out fold 0, 1 and 2:

| Line | contact | joint | deform | bench |
|---|---|---|---|---|
| G0 calibration (L against the regrouping floor) | held, held, held | held, held, held | **failed**, held, **failed** | held, held, held |
| F0 calibration (-O2 against the floor) | held, held, held | held, held, held | **failed**, held, **failed** | held, held, held |

| Line | folds 0, 1, 2 |
|---|---|
| F1 detection: friction, penalty, limit damping | held x3; held x3; held, unread, held |
| F2 place: friction | **failed**, held, **failed** |
| F3 size: friction, penalty, limit damping | **failed** x3; **failed**, **failed**, held; held, unread, **failed** |
| F4 silence: friction on free plays | **failed**, held, **failed** |

**Decision, by the thesis's rules written before the play:** not all of G0 and F0 to F4 hold, so the instrument,
declared on regrouping, is **not** the "nothing else changed" gate of the next registrations. G0 fails on the
deformable streams (the gate is not used there); F0 fails (the regrouping floor is too narrow for this library: declare
on the sensor model alone and register again, never widen a floor by hand); F3 and F4 fail for the contact family and
F3 for the limits (the gate is not used for those families). It held as calibrated on the joint and bench streams. The
G0 and F0 failures on the deformable pool and F2's in folds 0 and 2 were stated in the thesis before the play as already
seen on the probes. Under `docs/registration-rules.md` the G lines of Studies 26 on are read and reported, not ruled.
The ports' gate readings (`PORT` lines) are reported: each port flags the families it acts on, as a physics change must.

### The ports (`reading_ports.txt`, by `read.sh`; each folder's `reading.txt` by `measure/runners/sx_study25_run.sh`)

Read under the registration's amendments 1 and 2 (the twenty-third's answers derived for seed 25 by
`measure/runners/answers.sh`, which reproduces the twenty-third's 42 values from its numbers; K_J1's G2 lines at this
study's speeds). The output first made with the twenty-third's answers is kept unread under
`reading_ports_STUDY23_ANSWERS_not_read.txt`. Note: unlike the gate's reader, the seed-25 runner and the amendments were
not independently audited before this reading ran.

- **I:** 49 of 49 held: every play of P0 byte for byte L's, every part; every stock-role play of each port's folder and
  of P_all byte for byte L's, the bench included.
- **K:** C1 3 of 3 held (`F2_T05_within_1_in_100_of_the_law`, no suite step stops or diverges); C2 2 of 2 (the first
  suite's T09, `P2_lift_never_pulls`); J2 5 of 5 (the release speeds at both dampings, released at the coarser steps,
  lifted off the limit, no limit step stops or diverges); J1 26 of 26 (the free arm at 1.55, 3.75 and 4.75 rad/s,
  momentum and energy, the loss under gravity at every step, no stopped or diverged step, the sixth's tests, and Meta's
  three scenes' B1 and B2). C5 has no known-answer play (I only, as registered).

**Decision, by the registration ("a port is validated on v1.1.0 when I and its K lines hold"): C1, C2, J1 and J2 are
validated on v1.1.0.** C5 is held to identity only and is not validated (its known answer is Study 28's and the first
record's: friction during compression; still to play). The same lines read on P0, the defect without the port, are in
`reading_ports.txt` beside each.
