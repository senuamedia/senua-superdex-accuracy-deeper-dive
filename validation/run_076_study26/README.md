# Run 076: Study 26's D1 lines and D2's R line

4 December 2026 UTC, the first EC2 host, builds L and P8 (registration rules, amendment 1; `../run_080_p8_identity/
ports_v8.patch`), by `host.sh`; read by `read.sh` (`reading.txt`) after the registration's amendment 1, on the
registration's numbers (seed 26).

**D1 validated.** R: v1.1.0 (L), clamped across the wall, sags 1.27 to 1.39 times the textbook at 32 elements, 2.04 to
2.71 at 64 and 5.17 to 7.89 at 128. K: with D1 (B1), every cantilever within 1 in 1,000 of the textbook at 64 and 128
elements (largest departure 0.56 in 1,000, cantilever 1 at 64) and within 1 in 200 at 32 (largest 0.53 in 1,000). I:
the 18 cantilevers on A byte for byte L's, and run 080's 17 parts (262 plays) on A byte for byte run 059's L. S: with D1
on, every shell, soft-body and falling-rod play of the deform part byte for byte A's (34 plays).

**D2's R held:** with D1's exact clamp at node 0 every cantilever at 64 elements sags 0.9687 to 0.9690 of the
textbook, (1 - 1/64)^2 = 0.9690. D2's K and S wait for a node-0-only clamp option (amendment 1).

Reported: the rod's hang with D1 on is 572,126 and 572,372 nm against the St Venant-Kirchhoff answer 572,751 nm (1.1 and
0.7 in 1,000 short); 17 of the 27 B1 cantilever plays had no stopped step, the others 1 to 4 of 400.
