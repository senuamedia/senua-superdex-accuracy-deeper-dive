# Run 084: Study 34's S8 lines

4 December 2026 UTC, the joints EC2 host, build P12 (`ports_v12.patch`, which carries S8), by `host_s8.sh` (on the host
the script read its preparation as `prep_p12_084.sh` and its record as `record_p12_084.tgz`, so as not to overwrite run
083's files of the same names; the contents are this folder's `prep_p12.sh` and the archive of commit f648e37); read by
`read_s8.sh` (`reading_s8.txt`).

**S8 not read: R failed.** The registered play captures the state, plays 10 steps, adds a second cube and restores: v1.1.0
refuses that restore before it writes anything (its error names the mismatch), and the cube is exactly where it was.
So this play shows no half-overwritten scene; S8's claim (components written one type at a time) needs a mismatch found
part way through the write, such as the same actors with a component the saved state does not have. K held (the
transactional restore leaves the cube, and a matching restore puts it back at its start), but without R it is not
decided. The I line as the reader wrote it failed on the error message's text alone (it names the build's source
folder); every number on A equals L's, and P12's 17 parts (262 plays) held.
