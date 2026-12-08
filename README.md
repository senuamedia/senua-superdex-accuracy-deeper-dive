# SuperDex Deeper Dive

An independent audit of the physics in Meta's [SuperDex](https://github.com/facebookresearch/project_superdex), release
v1.1.0. We found 34 defects in its physics, traced each one to its cause in the source, fixed it, and validated each
fix against a known right answer in a study whose rules were written down before its first run. Two patches carry
the work: one with every fix, and one that makes stock SuperDex faster without changing its results.

It follows our [first audit](https://github.com/senuamedia/senua-superdex-accuracy), of v1.0.0, which v1.1.0's README
credits for its elasto-plastic friction model.

## A note on speed

I really hate inefficient code. To make the corrected physics run faster than stock, I went back to research I did a
few years ago for Senua AI. I am using it to re-architect the slow, painful way SuperDex converges each step.

Each step now works from the change between moments. It stops once any further work would be smaller than the error
the step already carries, rather than grinding every step from scratch to a fixed tolerance.

The peer-reviewed mathematics I applied is cited in [docs/cite.md](docs/cite.md), and the measurements are in
[docs/performance.md](docs/performance.md) as they come in.

**How it works:** [docs/performance-explainer.md](docs/performance-explainer.md) describes how stock SuperDex solves a
step and why the corrected physics must solve it fully, then each part of the new step: its code and the mathematics
behind it.

## What we found

Our review of the source raised 38 suspects. Measured one by one, **34 are defects**, and each is fixed:

| Area | Defects | For example |
|---|---|---|
| Contact and friction | C1 to C8, C11, C12 | Friction at an impact fell 13% to 66% short of Coulomb's law (C1) |
| Joints and rigid bodies | J1 to J12 | Free motion lost 20% of its speed every second (J1); a differentiable transmission's gradient was 83% off (J12) |
| The solver | S1 to S4, S6, S7, S8 | A failed linear solve could be taken as a step (S6); 32-bit precision far from the origin (S4) |
| Deformable bodies | D1, D2, D4, D5, D6 | A clamped rod sagged up to 6.5 times the textbook value (D1) |

The other four suspects (S5, C9, C10, D3) were cleared by their studies: v1.1.0 does not do what was suspected. Every
item, with its cause, file and line: [docs/items.md](docs/items.md).

**Each fix is validated on its own** against v1.1.0, on a scene built to expose its defect, against a known answer: a
textbook value, a conservation law or one of Meta's tests. With the fixes of Studies 25 to 36 on together, 109 of the
118 rules of their combined study hold, against 74 for v1.1.0. Every study and its decision:
[docs/studies.md](docs/studies.md).

## Use the patches

Each patch applies on its own to a clean v1.1.0 ([patches/v1.1.0](patches/v1.1.0/README.md)):

| Patch | What it is |
|---|---|
| [`superdex_universal.patch`](patches/v1.1.0/superdex_universal.patch) | **The corrected physics:** every fix and every performance patch |
| [`superdex_performance.patch`](patches/v1.1.0/superdex_performance.patch) | **Stock physics, faster:** the exact speed-ups alone, every output v1.1.0's |

```
git clone https://github.com/facebookresearch/project_superdex.git
cd project_superdex
git checkout v1.1.0
git apply /path/to/patches/v1.1.0/superdex_universal.patch      # or superdex_performance.patch
```

Build as stock SuperDex, then choose with environment variables:

- **`SUPERDEX_UPLIFT=1`**: the corrected physics (universal patch).
- **`SUPERDEX_PERFORMANCE=1`**: the performance patches alone (either patch).
- **Nothing set**: SuperDex v1.1.0.

The uplift includes exact gradients through contact for differentiable simulation (`SUPERDEX_C1_GRADIENTS`). Two
validated fixes are left for you to turn on, as they change results in ways a user should choose: C5, viscous friction
on the whole contact force (`SUPERDEX_FRICTION_FULL_NORMAL=1`), and S4, 32-bit precision far from the origin
(`SUPERDEX_FLOATING_ORIGIN=1`). Every switch: [switches.md](patches/v1.1.0/switches.md).

## Performance

Meta's three training-loop scenes, played through the loop as Meta runs it (the scene reloaded every episode). Times
in seconds, median of five rounds on a clean host (Study 76, 8 December).

**The performance patch alone: stock physics, faster.** Results identical to stock, byte for byte.

<table>
<thead>
<tr><th rowspan="2">Scene</th><th rowspan="2">Faster</th><th colspan="3">Stock v1.1.0</th><th colspan="3">Performance patch</th></tr>
<tr><th>Reload</th><th>Step</th><th>Total</th><th>Reload</th><th>Step</th><th>Total</th></tr>
</thead>
<tbody>
<tr><td>cart_pole</td><td align="center"><b>1.15x</b></td><td align="right">0.22</td><td align="right">0.33</td><td align="right">0.55</td><td align="right">0.15</td><td align="right">0.33</td><td align="right">0.48</td></tr>
<tr><td>half_cheetah</td><td align="center"><b>3.1x</b></td><td align="right">19.0</td><td align="right">4.06</td><td align="right">23.1</td><td align="right">3.28</td><td align="right">4.01</td><td align="right">7.37</td></tr>
<tr><td>ant</td><td align="center"><b>2.5x</b></td><td align="right">5.36</td><td align="right">2.08</td><td align="right">7.48</td><td align="right">0.97</td><td align="right">2.05</td><td align="right">3.05</td></tr>
</tbody>
</table>

**The universal patch: the corrected physics, faster.** More accurate than stock, and as accurate as solving every
step to 1e-4.

<table>
<thead>
<tr><th rowspan="2">Scene</th><th rowspan="2">Faster</th><th colspan="3">Stock v1.1.0</th><th colspan="3">Universal patch</th></tr>
<tr><th>Reload</th><th>Step</th><th>Total</th><th>Reload</th><th>Step</th><th>Total</th></tr>
</thead>
<tbody>
<tr><td>cart_pole</td><td align="center"><b>1.1x</b></td><td align="right">0.22</td><td align="right">0.33</td><td align="right">0.55</td><td align="right">0.10</td><td align="right">0.38</td><td align="right">0.49</td></tr>
<tr><td>half_cheetah</td><td align="center"><b>2.6x</b></td><td align="right">19.0</td><td align="right">4.06</td><td align="right">23.1</td><td align="right">0.57</td><td align="right">8.39</td><td align="right">8.99</td></tr>
<tr><td>ant</td><td align="center"><b>2.3x</b></td><td align="right">5.36</td><td align="right">2.08</td><td align="right">7.48</td><td align="right">0.25</td><td align="right">2.92</td><td align="right">3.19</td></tr>
</tbody>
</table>

The gain is in reloading a scene, in a fraction of stock's time. The corrected physics step alone is slower than
stock's, and on some workloads outside the training loop (deformable, differentiable and plane-contact plays) the
universal patch is slower overall. Every workload, accuracy and the method: [docs/performance.md](docs/performance.md)
and [docs/performance-explainer.md](docs/performance-explainer.md).

## How the work was checked

- **Rules first.** Each study's rules were committed before its first run ([`preregistrations/`](preregistrations/)).
  A rule that failed is recorded as failed.
- **Every run kept.** Each run's commands, raw output and reading are in [`validation/`](validation/). The rigs that
  play SuperDex are in [`tools/`](tools/); the programs that read the runs are in [`measure/`](measure/).
- **Clean hosts.** Each study ran on a host built from nothing against stock v1.1.0. With nothing set, each patch
  reproduces v1.1.0's results and Meta's test verdicts, with two open exceptions for the universal patch (below).
- **Provenance.** How the record was published, and what was edited for publication: [docs/provenance.md](docs/provenance.md).
- **Reviewed.** Every change was read line by line by its author; an independent review is to come.

## Validation and what remains

Done on clean hosts, 8 December, from the final commit:
- **[Study 76](validation/study76/README.md):** accuracy holds (closer to the reference than stock, as close as solving
  every step to 1e-4); with nothing set, both patches reproduce v1.1.0's plays byte for byte and Meta's test verdicts;
  with the uplift, every test gives the fixes' own verdict. Speed: the performance patch is never slower than stock;
  the universal patch is faster on Meta's training loop, the point-cloud and gripper plays, and slower on six
  deformable, differentiable and plane-contact plays.
- **[Release replay](validation/release_replay/README.md):** every validated fix's known-answer lines held again on two
  more clean hosts, except that the replays of Study 74 gain one more of Meta's tests than registered (none lost).

What remains, each in [docs/open-items.md](docs/open-items.md):
- **Speed on six workloads** with the universal patch, above.
- **An independent review** of the 8 December code.
- **Two open exceptions with nothing set:** the backward gradient of Meta's differentiable scenes differs from the
  eighth digit, and four grip plays differ at 32 bits.

## SuperDex Evolved

This deeper dive is the physics half of a larger project, SuperDex Evolved, which merges the Senua AI Engine with the
uplifted SuperDex v1.1.0. It will be released soon.

## Security

Security defects found along the way were reported to Meta privately, through its bug bounty program as SuperDex's
CONTRIBUTING.md asks. They are not described here.

## Licence

SuperDex is Apache-2.0 (code) and CC-BY-4.0 (assets and documentation), by Meta Platforms, Inc. and affiliates. The
patches, the rigs in `tools/`, the programs in `measure/` and the scripts under `validation/` are Apache-2.0
([`LICENSE`](LICENSE)). The documentation, registrations and recorded runs are CC-BY-4.0
(<https://creativecommons.org/licenses/by/4.0/>). The Senua AI engine is not included.
