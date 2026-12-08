# The release replay: every validated fix, three times

Registered 7 December 2026 (UTC), before any replay. The release requires every validated fix to have passed its
registered known-answer lines three times, each on a host built from nothing: its own study, then two replays of the
release patch on separate clean hosts. A replay (`host.sh <id>`) exports Meta's v1.1.0 twice from its repository, builds
stock (L) and the release patch (P), builds the rigs against each, and plays, under each study's own file names:

- Study 37's full set of plays on L, on P with every switch at 0 (A), and on P with the twenty fixes validated in
  Studies 25 to 36 (B): the twenty's rules;
- each later study's own plays: Study 61 (C3, N1), 62 (D6), 63 (C4), 65 (C7), 66b (C5's viscous part), 36 (J12) and
  30's amendment 5 (D5), with each study's S play (its fix added to the twenty);
- Meta's suites on L, on P with no switch set, with the uplift, and with the uplift and C1 and C2 off, and each study's
  suites.

`read.sh` reads each study with its own registered reader, unchanged, in a scratch copy of this record.

**Lines, for each replay:** Study 37's rules on B give run 142b's verdicts, rule for rule, and A gives L's; every line
of each later study gives the verdict its own study registered as validating; with no switch set every one of Meta's
tests gives L's verdict; the uplift gives run 149's verdicts. **A fix counts as validated three times** when its own
study and two replays on separate hosts all hold. Fixes validated after this registration join the replay with their
own study's plays and reader, registered with their study.

**Dry run 1** (`dry1/`, 7 December, on the patch before D2, S6 and C11; read by `read.sh`): every later study's lines
and the suites read as their studies did, except Study 37's contact-suite rules (F2, F3, F6) and the S lines that compare
against them: the replay ran its six long plays concurrently, five of them in one copy of the record, where the plays
write their working files, so the contact suites' files were mixed. Each long play now runs in a copy of its own
(`host.sh`, `longplay`), before any replay counted toward a validation.

**Dry run 2** (`dry2/`, 7 December, the patch with D2, S6, C11 and C7 completed; each long play in its own copy):
Study 37's B gave run 142b's verdict on every rule and A gave L's; every later study's validating lines held. The
lines that did not were the expected ones: K61c (D3's, decided by Study 69), C5's two (Study 66b), Study 65's R65 and
K65 read by run 147's reader (which counts one passed test where the filter now selects two; Study 65b's amended
reader is used from now), and the uplift's suites against run 149's (the patch's tests changed since; the uplift's
reference is set again when the release patch is frozen).

## Amendment 1 (7 December 2026, before any replay counted toward a validation)

1. **Meta's tests under the release configuration.** The uplift's line becomes the release's own requirement: with
   `SUPERDEX_UPLIFT=1`, which since the patch from SuperDex Evolved 020e7cc8 includes every fix validated on 7 December,
   every one of Meta's tests gives L's verdict, except tests whose check the patch itself updates (each listed in
   `docs/open-items.md` with its reason). Run 149's verdicts are no longer the reference.
2. **The studies validated after this registration** are replayed by their own `host.sh`, unchanged, on two clean
   hosts other than their own study's, with the record's archive at the release commit (and so the release patch), and
   read by their own `read.sh`: Study 65b (run 156, C7), 68 (run 152, D2), 70 (run 154, S6), 71 (run 155, C11), 72 (run
   157, C6), 74 (run 159, C1's gradients), and Studies 66c (C5) and 75 (S4) once they validate. Each replay's every
   ruled line must give the verdict its study registered as validating.
3. **Superseded lines.** Study 65's lines (read by run 147's reader) and Study 66b's are reported, not counted: Study 65b
   decides C7 and Study 66c decides C5.
4. **Speed.** The release also requires Study 76's deciding run, on the release patch, to show the patched SuperDex at
   least as fast as stock v1.1.0 with the patches on or off (`docs/performance.md`).
5. **Validated three times**, for the release: a fix's own study, and two replays (the replay here, or its study's
   `host.sh`) on two separate clean hosts, all holding.

## Amendment 2 (8 December 2026, before any replay counted toward a validation)

1. **The release patch is the universal patch** (`patches/v1.1.0/superdex_universal.patch`): the uplift with the
   performance patches. The uplift is no longer published on its own, so `host.sh` applies the universal patch. Each
   study's plays set their own switches, which are the same code in both, and give the same plays.
2. **Meta's tests with the uplift** (amendment 1, point 1) are read with `SUPERDEX_UPLIFT=1`, which now includes the
   performance patches; the line is the same: every test gives L's verdict except those listed with their reason in
   `docs/open-items.md`.

## Amendment 3 (8 December 2026, before any replay counted toward a validation)

1. **The later studies' archives.** Each later study's `host.sh` (amendment 1, point 2) unpacks its own archive
   (`~/work/ddNNN.tgz`) and applies `patches/v1.1.0/superdex_evolved.patch` from it. For its replay, that archive is
   the record at the release commit with the universal patch copied to that path, so each script runs unchanged on the
   release patch.
2. **Hosts.** Replays A and B run on two EC2 hosts kept for the replay, on which no study has run.
   Each starts from a work folder holding only Meta's repository and the archives, and runs one job at a time: this
   replay (`host.sh A` or `host.sh B`), then each later study's `host.sh` in turn: 65b (run 156), 68 (152), 70 (154),
   71 (155), 72 (157), 74 (159), 66c (160) and 75 (161).
3. **Reading.** Each later study's replay is read by its own `read.sh`, unchanged, and must give the verdict its study
   registered as validating.

## Amendment 4 (8 December 2026, before any replay counted toward a validation)

To finish within the release window, the later studies' replays move off the two replay hosts, which run only this
replay (`host.sh A` and `host.sh B`). Eight EC2 hosts launched for this (numbered 1 to 8), on which no study has run,
each start from a work folder holding only Meta's repository and the archives (amendment 3, point 1) and run two later
studies, one at a time: host *i* runs the *i*-th and the next of 65b (run 156), 68 (152), 70 (154), 71 (155), 72 (157),
74 (159), 66c (160) and 75 (161), the last wrapping to the first. Each later study is so replayed on two separate hosts
other than its own study's. Reading is unchanged (amendment 3, point 3).

## Amendment 5 (8 December 2026, before any replay of Study 74 or 75 counted)

Two later studies' scripts check the patch as it stood when they registered, and on the release patch they stop before
any play (on two hosts each; their logs are kept):

1. **Study 74 (run 159)** checks that `contact_utils.h` reads `SUPERDEX_C1_GRADIENTS` through `SenuaSwitchOn`. The
   release reads it through `SenuaFixOn`, which also turns it on with the uplift; with the uplift unset, as in every arm
   of the study, both read the variable alike. For its replay the check also accepts `SenuaFixOn`. Nothing else in the
   script changes.
2. **Study 75 (run 161)** builds its arm without S4 by reversing its `s4.diff` on the patched sources. On the universal
   patch the reverse does not apply: the performance code changes the same lines of `mochi_solve.cpp` and
   `mochi_common_components.cpp`. For its replay, the patch is the release's fixes alone (the universal patch with
   `tools/patch_sources/performance_on_uplift.patch` reversed), on which `s4.diff` reverses as registered. Nothing else
   in the script changes. S4 together with the performance code is therefore not replayed by this study; with S4 off,
   as it is unless set, the universal patch is covered by Meta's suites (Study 76).

Each is replayed on two separate hosts other than its own study's, and read by its own `read.sh`, unchanged.

## Amendment 6 (8 December 2026, before any replay of the final release commit)

The release patch changed after the replays above: the faster step's stop rule now also requires each degree of
freedom's force balance to be within the inertial force of its own error (`docs/performance-explainer.md`, piece 4).
Every replay runs again on the final release commit, as registered: this replay (`host.sh A` and `host.sh B`), and each
later study's `host.sh` under amendments 3 to 5, two studies to a host. All run on fresh EC2 hosts on which no study
has run. The replays of the earlier commit are kept as its record (`earlier/`: replays A and B, read as registered);
none of them counts toward a validation of the release.

## Amendment 7 (8 December 2026, before any replay of the final release commit counted)

The stop rule changed once more after amendment 6: the own error is trusted only where the motion is resolved, and
is zero at events, where the step is then solved in full (`docs/performance-explainer.md`, piece 2). It acts only
where the faster step acts: with `SUPERDEX_UPLIFT=1` and the converged configuration's defaults. Every arm of the later
studies' replays sets `SUPERDEX_UPLIFT=0` or runs the fixes alone, where the faster step does not act, so their replays
of amendment 6's commit (each later study on two fresh hosts) stand for the final commit. This replay (`host.sh A` and
`host.sh B`), which plays the uplift, runs again on the final commit on two fresh hosts.

## Results on the final release commit (8 December 2026)

Final commit `1630413`, archive sha256 `23b1fea7...`, each host built from nothing. Read by `read.sh` (`A/`, `B/`).

**This replay, A and B on two hosts**, identical in every line:
- Study 37's twenty fixes: B gives run 142b's verdict on every rule and A gives L's.
- Every later study read here holds every line it registered as validating, except the lines registered as expected
  (K61c, D3's, decided by Study 69) or superseded (Study 66b's two, decided by Study 66c; the two lines against run 149,
  replaced by amendment 1).
- Meta's suites: with no switch set, every test gives L's verdict. With the uplift, the release configuration, every
  test gives L's verdict except the 15 listed in `docs/open-items.md` with their reason (C2's twelve, N1's two, S6's
  nondeterministic one). With the uplift and C1 and C2 off, only N1's two and S6's one.

**The later studies**, each on two separate hosts by its own `host.sh` (amendments 3 to 7):

| Study (run) | Fix | Both hosts |
|---|---|---|
| 65b (156) | C7 | every line holds |
| 68 (152) | D2 | every line holds |
| 70 (154) | S6 | every line holds (rerun with the switch list restored) |
| 71 (155) | C11 | every line holds |
| 72 (157) | C6 | every line holds |
| 66c (160) | C5 | every line holds |
| 75 (161) | S4 | every line holds (rerun; amendment 5, point 2) |
| 74 (159) | C1's gradients | R74a holds; **S74b fails as registered**: the switch gains 19 of Meta's verdicts, not the registered 18, and loses none. The 19th (`ArticulatedJointWrenchMatrixTest.FiniteDifferences/LinkSelfContact`) is fixed by a later change in the release. |

So every validated fix has now passed its known-answer lines three times, on its own study's host and two replays,
except C1's gradients, whose replays gain one test more than Study 74 registered.
