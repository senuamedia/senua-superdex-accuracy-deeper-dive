# Run 090: C8's second form (Study 31, amendment 2)

4 December 2026 UTC, the joints EC2 host, builds L and P17 (`ports_v17.patch`, the set through C8's second form), by
`host.sh`; read by `read.sh` (`reading.txt`). Fresh numbers (seed 3101): cube 1.472 kg, half-size 0.0486 m, friction
0.597, held with 5.59785408 N from 0.5 s on a floor moving at 0.92 m/s.

**C8 validated on its second attempt.** R: on v1.1.0 the held cube creeps relative to the moving floor, 4,084 um/s at
the shipped step and 65,349 um/s at 1/16 (its anchors are cleared every step). K: with the anchors kept and carried by
the floor surface's displacement each step, the cube moves with the floor to 0 um/s at both steps (the first form,
run 086, kept them without carrying them and held the cube still in the world). S: the floor at rest unchanged. I: the
plays on A byte for byte L's; P17's 17 parts (262 plays) byte for byte run 059's L.
