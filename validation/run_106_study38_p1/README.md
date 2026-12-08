# Run 106: P1 (Study 38, amendment 1): SuperDex's own shape file cache

4 December 2026 UTC, the beta EC2 host with nothing else running, SuperDex v1.1.0, the scene player on Meta's three
scenes with Study 38's commands, the prefab loaded every episode (as Meta's training loop does), shipped settings, 5
plays as shipped (A) and 5 with the context's file cache on (B, `Context::EnableFileCache`, off by default), alternating,
by `host.sh`; read by `read.sh` (`reading.txt`).

**P1 validated, as a setting.** The same physics (every B play's encoder readings byte for byte A's), much less time:

| Scene | A median wall (s) | B median wall (s) | B faster by | B slowest / A fastest (s) |
|---|---|---|---|---|
| half_cheetah | 25.69 | 8.97 | 65% | 9.03 / 25.67 |
| ant | 8.19 | 3.83 | 53% | 3.85 / 8.16 |
| cart_pole | 0.59 | 0.50 | 15% | 0.50 / 0.59 |

No patch is needed: SuperDex already caches loaded shape files and its prefab loader goes through that cache, but the
cache is off by default. A training loop that reloads its scene each episode should turn it on.
