# Sixty-third pre-registration: holding still under the multistep integrators (C4)

Registered 6 December 2026 (UTC), before any play of this study. Under [`docs/registration-rules.md`](../docs/registration-rules.md).

## The item

**C4** (run 078): without contact damping, a held cube walks at 21 to 46 mm/s under BDF2, BDF3, DIRK22 and DIRK33 at
the shipped settings. With contact damping 5 (the setting C4 proposed) seven of the eight holds move at most 3 um/s,
but BDF2 at 1/16 of the step moves 21 um/s against the bound of 10.

**What is behind it.** Under these methods the lagged normal force follows the penalty's chatter and the friction
anchors drop at each dip; elasto-plastic friction is also an undamped spring (C3). So C4 is played again with C3's
bristle damping added to the setting, and then with C1 and C2 as well (the item's own proposal: "after C1 and C2").

## Builds, arms and plays

On run 143's clean host, with the rigs run 143 built (the patch as at 381160f, which carries every switch this study names; D6, added since, is a rod switch and off); every switch at `0` except those an arm
names. Run 078's hold (`mass=1.776 radius=0.0309 h0=0 secs=2 mu=0.436 push=4.40132582 pushat=0.5 maxiter=4`) under
`bdf2`, `bdf3`, `dirk22` and `dirk33`, at the shipped step and 1/16:
- **L0**: stock v1.1.0, no contact damping;
- **A**: P, `ndamp=5`;
- **B**: P, `ndamp=5`, C3 (`SUPERDEX_STICK_DAMPING=1`);
- **C**: P, `ndamp=5`, C1, C2 and C3 (`SUPERDEX_FRICTION_STEP_NORMAL=1 SUPERDEX_DAMPING_UNILATERAL=1
  SUPERDEX_STICK_DAMPING=1`).

The statistic is Study 28's: each hold's mean speed over 1 s to 2 s by `sx_contact creep` (`mean_speed_ums`).

## Lines

- **R63 (the walking):** on L0, at least one of the eight holds moves on average more than 1,000 um/s.
- **A63 (the setting alone, as run 078):** reported; BDF2 at 1/16 is expected near 21 um/s.
- **K63b:** on B, all eight holds move on average at most 10 um/s.
- **K63c:** on C, all eight holds move on average at most 10 um/s.

## Decision

- **C4 validated with C3** if R63 and K63b hold: contact damping 5 and C3 hold the cube still under every method.
- Otherwise **C4 validated with C1, C2 and C3** if R63 and K63c hold.
- Otherwise C4 stays open, with the holds that move named.
- What else C3 changes is Study 61's S61 (every rule of the thirty-seventh registration, with C3 on); C1 and C2 are
  validated (Study 25).
