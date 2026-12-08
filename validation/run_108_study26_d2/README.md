# Run 108: D2 (Study 26, amendment 2)

4 December 2026 UTC, the delta EC2 host, builds L and P27 (superdex-v110 b37e5d0e: D2's patch with its compile fix,
also carrying D5's behind its switch), three cantilevers on fresh numbers (seed 2602) at 32, 64 and 128 elements, by
`host.sh`; read by `read.sh` (`reading.txt`); a consistency trace on a trace-only build (`trace_consistency.diff`).

**D2 not validated.** R held again: clamped at node 0 the registered way (nodes 0 and 1 held), each cantilever at 64
elements sags at least 1 in 100 less than the textbook ((1 - 1/N)^2). K failed: with only node 0 held and D2's end term
(a bend-twist stencil at node 0 against a fixed ghost edge, at the half-element Voronoi length), the sags are 0.68 to
0.70 of the textbook where the solve converges, it needs up to 200 iterations at 64 elements, and it diverges on 392 of
400 steps at 128. SuperDex's own consistency check finds the term's Hessian consistent with its residual at rest, so the
code is right and the model is wrong: the ghost-edge, half-Voronoi end term over-stiffens the clamp. S held (across the
wall, where the term acts only on held nodes, every cantilever is unchanged, as are the deform part's shell and soft
plays and P27's 17 parts). The clamp across the wall (`clampmid=1`) is already exact; a correct node-0 end term needs
the clamped-edge derivation of discrete elastic rods, not this one.
