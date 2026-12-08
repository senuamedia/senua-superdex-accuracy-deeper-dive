# Rules shared by the registrations of phase 1 (Studies 26 on)

Each registration from the twenty-sixth names this file at the commit it was registered with. What is written here is
part of every one of them; a registration states only what is its own (items, plays, numbers, known answers,
thresholds). The arc they belong to: [`phase1-arc.md`](phase1-arc.md).

## Builds

- **L**: SuperDex v1.1.0 (785aa3205b7934f4bf8093fb5928f909453fb330), 64-bit, Release, HDF5 on, configured as
  `docs/reproduce.md` configures it. **L32**: the same at SuperDex's 32-bit default (`MOCHI_USE_DOUBLE_PRECISION=OFF`),
  for the studies that name it.
- **P**: L with the study's patch file applied, each fix behind its own environment switch, off unless set. Its compiler
  flags must be L's. When a registration is made before its patch exists, the patch is committed to the run's folder,
  with its sha256 written into the run's README, before any play of the study; nothing in the registration changes when
  it is written. A fix that is a setting (an existing SuperDex option) needs no P: it is played on L through the rig's
  option.
- The rigs (`tools/sdx_*.cpp`) are built against each build from the record as committed with the registration (or
  with the patch, for a rig option the patch needs), by `tools/build_player.sh`.

## The arms and the lines read for each fix

- **A** is P with the switch off (or L without the setting); **B** is P with the switch on (or L with the setting).
- **I, identity.** Every play of the study played on A is byte for byte L's play of it. For a patch, the record's
  standing parts (`tools/plays/play_25.sh` suites, items, arm, chain, joints, limits, cloud, deform, grip, on the
  twenty-fifth's numbers) are also played on A and must be byte for byte run 059's L. A setting has no I.
- **R, required.** The defect is there to fix: on L, with this study's numbers, the registered defect line holds (the
  registration states its threshold). If R fails the fix is not read (there is nothing to fix on these numbers).
- **K, known answer.** On B, the registered right answer within the registered bound, at every step and number named.
- **S, scope.** Where the registration says a fix cannot act (a body it does not touch, a play with no event it reacts
  to), B's plays must be byte for byte A's.
- **G, gate.** If the twenty-fifth registration's gate lines held (G0, F0 to F4, read on run 059), every play of the
  study outside the fix's own plays is read by the gate on B against A, with the gate's registered bound (at most 2 in 100 per
  column and fold) as the rule. If they did not hold, the gate lines are read and reported, not ruled.
- **Decision for each fix:** validated when I, R, K, S (and G where it is ruled) hold; refuted when K fails while I
  and R hold; incomplete otherwise (a missing or unreadable line, a failed build or play). Each fix is decided alone;
  a registration's other fixes do not change it.

## Numbers

Fresh for every registration: drawn by `tools/draw.sh <seed> NAME:LO:HI:STEP ...` with the registration's seed and
specs (each value uniform on its grid, in the order given, awk's `srand(seed)`), and the values written into the
registration. No value is chosen by hand; a value derived from drawn ones (a push from a friction coefficient, a right
answer from a formula) is derived by the formula the registration states.

## Plays, hosts and the record

- Played on AWS EC2 (c7i.4xlarge, Ubuntu 24.04, Clang 18, us-east-1), each study's runs on its own host where they can
  run at once; the record sent as `git archive` of the registration's commit, its checksum written by the run's script.
- Every run's script, logs, play files, stats and readings are committed to `validation/run_NNN_*` as soon as they are
  pulled, with the home folder masked (`~/`) in every committed line.

## Reading

- Every line is read by a script committed before the reading (in the run's folder), from the play files, with the
  record's measures (`measure/`, `sx_contact` and its measures) or the arithmetic the registration states. A reading
  writes `HELD` or `FAILED` for each line, and the decision for each fix.
- An independent read-only audit of each registration and its reading script is made before the reading; what it finds
  is fixed by an amendment committed before any line is read, or the reading waits.

## Amendment 1 (4 December 2026, before any play on a patched build of Studies 26 to 38; corrected before any such play)

**One switch per fix, no fix waits for another's patch.** A fix's lines are read on a build of L with the deeper dive's
patch set as it stands when that fix's patch is committed (every fix behind its own switch), with every switch off in A
and only that fix's switch (and the switches the registration says it needs, for example S1/S2 for C12) on in B. The I
line shows that build with every switch off is v1.1.0, play for play. So each A/B isolates its fix, as the twenty-fifth
registration's ports were isolated (one build, one switch on), and a fix whose patch is ready plays without waiting for
the others in its registration. The patch set file for each build is committed to the run's folder with its sha256
before any play on it. Nothing else changes. (Study 28's C4 lines and Study 29's J3 lines, settings played on L, are not
affected; they were played on L before this amendment and have not been read.)

The first form of this amendment (committed minutes earlier, before any play) said "L with that fix's patch and no
other"; the ports share one helper (`mochi::SenuaSwitchOn`, added with the contact ports), so a single fix cannot be cut
out of the set without changing its code. The isolation is by switch instead, as above.

## Amendment 2 (4 December 2026; from the independent audit of Studies 26 to 38)

**The awk that draws.** `tools/draw.sh` reproduces its values with macOS awk (version 20200816, "one true awk"), with
which every registration's numbers were drawn on the record's Mac. Other awks (mawk, gawk) draw other numbers from the
same seed. Draws are made and checked with that awk.
