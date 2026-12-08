#!/usr/bin/env bash
# measure/runners/answers.sh -- the right answers of a registration's measuring, derived from its play script's numbers
# (preregistrations/PREREGISTRATION_25.md, amendment 1). Prints the answer block of sx_study23_run.sh's form; every
# formula is the one the twenty-third registration states (its table "The registered numbers", PREREGISTRATION_23.md
# in the first record), named beside its line.
# Check before use: from play_23.sh's numbers it must give sx_study23_run.sh's block, value for value
# (bash measure/runners/answers.sh tools/plays/play_23.sh actions/23).
# usage: bash measure/runners/answers.sh <play script> <its command folder>
#        (the play script's block between "# ---- the registered numbers" and "# ---- end of the registered numbers"
#        is read; nothing is played)
set -u
S="${1:?play script}"; ACTD="${2:?command folder}"
NUMS="$(sed -n '/^# ---- the registered numbers/,/^# ---- end of the registered numbers/p' "$S" | grep -v '^#' | grep -v '^ACT=')"
eval "$NUMS"
kv() { echo "$1" | tr ' ' '\n' | sed -n "s/^$2=//p"; }   # a value from a "k=v k=v" string
a() { awk "BEGIN { $1 }"; }                              # awk arithmetic
r() { a "x = $1; printf \"%d\", (x < 0 ? -int(-x + 0.5) : int(x + 0.5))"; }   # rounded half away from zero
G=9.8; DT=0.01                                           # gravity; SuperDex's shipped step
echo "N_PARTS=11"
# the first suite: mu x 10,000; the slip push in mN; 8 tenths of the first
echo "MU1=$(r "$S1_MU * 10000"); SLIP1_MN=$(r "$S1_SLIP * 1000"); F1_BOUND=$(r "0.8 * $(r "$S1_MU * 10000")")"
# the second suite: the block's and the cube's weight (mN), 0 (the creep, not read), the slips (mm/s2): block
# (push - mu mb g) / ma, cube mu g
ma="$(kv "$S2_PAIR" massa)"; mb="$(kv "$S2_PAIR" massb)"
echo "S2_ANSWERS=\"$(r "$ma * $G * 1000") $(r "$mb * $G * 1000") 0 $(r "1000 * ($S2_SLIP - $S2_MUP * $mb * $G) / $ma") $(r "$S2_MUP * $G * 1000")\""
pa() { local s="$1" m_a m_b mu push; m_a="$(kv "$s" massa)"; m_b="$(kv "$s" massb)"; mu="$(kv "$s" mu)"; push="$(kv "$s" pusha)"
  echo "$(r "$mu * $G * 1000") $(r "1000 * ($push - $mu * $m_b * $G) / $m_a")"; }
set -- $(pa "$PAIR_A") $(pa "$PAIR_B")
echo "PA_CUBE=$1; PA_BLOCK=$2; PB_CUBE=$3; PB_BLOCK=$4"
# the arm: the law's prediction for stock at the shipped step, speed / sqrt(1 + 2 (speed x step)^2 x 100), um/s
law() { r "$1 / sqrt(1 + 2 * ($1 * $DT) * ($1 * $DT) * 100) * 1e6"; }
echo "W_LIST=\"$W1 $W2 $W3\"; LAW=\"$(law "$W1") $(law "$W2") $(law "$W3")\""
am="$(kv "$ARM" mass)"; ah="$(kv "$ARM" radius)"; ad="$(kv "$ARM" arm)"
I="$(a "printf \"%.15g\", $am * ($ad * $ad + (2 * $ah) * (2 * $ah) / 6)")"   # a cube of side 2 x half at distance arm
W="$(a "printf \"%.15g\", $am * $G * $ad")"                                   # gravity's torque level
# the sixth's tests: the spin, 99 and 999 in 1,000 of it; torque / I and (torque - friction) / I, x 1 s
echo "JT1=$(r "$JT1 * 1e6"); JT1_99=$(r "0.99 * $JT1 * 1e6"); JT1_999=$(r "0.999 * $JT1 * 1e6")"
echo "JT2_ANSWER=$(r "$JT2 / $I * 1e6"); JT5_ANSWER=$(r "($JT5T - $JT5C) / $I * 1e6")"
# the limit, computed as the eighth registration computed it
lo="$(kv "$LIM" lo)"; k="$(kv "$LIM" limitk)"
# at rest where the limit's spring balances gravity, k (lo - th) = W cos(th) (bisection); the band 1 in 100 of the
# depth, both rounded to the urad first
th="$(a "lo = $lo; a = lo - 1; b = lo; for (i = 0; i < 200; i++) { c = (a + b) / 2; f = $k * (lo - c) - $W * cos(c); if (f > 0) a = c; else b = c } printf \"%.15g\", (a + b) / 2")"
REST="$(r "$th * 1e6")"; LIMU="$(r "$lo * 1e6")"; HW="$(r "0.01 * ($LIMU - ($REST))")"
# leaving: released at rest at depth c = lo - angle0 with no gravity, I c'' = -(k c + d c') while that force pushes;
# its speed when the force reaches zero, the law integrated at a step of 0.1 microseconds (semi-implicit Euler), in
# whole um/s (the fraction dropped)
rel() { a "I = $I; k = $k; d = $1; c = $lo - ($LANGLE0); v = 0; h = 1e-7; t = 0;
  while (k * c + d * v > 0 && t < 10) { v += h * (-(k * c + d * v) / I); c += h * v; t += h }
  printf \"%d\", -v * 1e6"; }
R1="$(rel "$LD1")"; R2="$(rel "$LD2")"
echo "L_REST_LO=$((REST - HW)); L_REST_HI=$((REST + HW)); L_LIMIT=$LIMU; L_REL1=$R1; L_REL2=$R2"
# 1 mrad past the limit; a tenth of each release speed, up; the lift: with no limit it would turn
# (lift - W cos(rest)) / I x 0.1^2 / 2 in the first 0.1 s, and the bound is the rest plus nine tenths of that turn
up() { a "x = $1; printf \"%d\", (x == int(x) ? x : int(x) + 1)"; }
TURN="$(a "printf \"%.15g\", ($LLIFT - $W * cos($th)) / $I * 0.01 / 2 * 1e6")"
echo "L_PAST=$((LIMU + 1000)); L_MOVING1=$(up "0.1 * $R1"); L_MOVING2=$(up "0.1 * $R2"); L_LIFTED=$(r "$REST + 0.9 * $TURN")"
# the point-cloud floor's cube: the law x 10,000, 1.2 x it, the weight in mN, the slip push in mN
cm="$(kv "$CL_CUBE" mass)"
echo "CL_LAW=$(r "$CL_MU * 10000"); CL_OVER=$(r "1.2 * $(r "$CL_MU * 10000")"); CL_WEIGHT=$(r "$cm * $G * 1000"); CL_SLIP_MN=$(r "$CL_SLIP * 1000")"
# the cantilevers' textbook sag, lin g len^4 / (8 EI), nm
cant() { local s="$1"; r "$(kv "$s" lin) * $G * $(kv "$s" len)^4 / (8 * $(kv "$s" ei)) * 1e9"; }
echo "CANT=\"$(cant "$CANT1") $(cant "$CANT2") $(cant "$CANT3")\""
# hanging, nm: the rod and the strip to St Venant-Kirchhoff's finite-strain tension (at material distance s from the
# free end the nominal force Y lam (lam^2 - 1) / 2 carries the weight below it; Y = EA for the rod and, the strip's
# Lame constant lambda being 0, 2 mu per width for the strip; the stretch the integral of lam - 1, Simpson over 20,000
# panels); the bar to the uniaxial textbook value rho g len^2 / (2 E)
svk() { a "Y = $1; w = $2; L = $3; n = 20000; hs = L / n; s = 0;
  for (i = 0; i <= n; i++) { F = w * i * hs; l = 1; for (j = 0; j < 60; j++) l -= (Y * l * (l * l - 1) / 2 - F) / (Y * (3 * l * l - 1) / 2);
    s += ((i == 0 || i == n) ? 1 : (i % 2 ? 4 : 2)) * (l - 1) }
  x = s * hs / 3 * 1e9; printf \"%d\", int(x + 0.5)"; }
[ "$(kv "$STRIP" mlambda)" = "0" ] || { echo "answers.sh: the strip's lambda is not 0; its tension is not the one derived here" >&2; exit 2; }
echo "HANG_ROD=$(svk "$(kv "$ROD" ea)" "$(a "print $(kv "$ROD" lin) * $G")" "$(kv "$ROD" len)"); HANG_STRIP=$(svk "$(a "print 2 * $(kv "$STRIP" mmu)")" "$(a "print $(kv "$STRIP" rhoa) * $G")" "$(kv "$STRIP" len)"); HANG_BAR=$(r "$(kv "$BAR" rho) * $G * $(kv "$BAR" len)^2 / (2 * $(kv "$BAR" young)) * 1e9")"
# the floor: backward Euler's slide distance v0^2 / (2 mu g) - v0 dt / 2 at 0.01 s and 0.001 s, nm; stock's
# regularised creep on the tilt, falloff x (1 - sqrt(1 - tan(tilt) / mu)) with the shipped falloff 0.01 m/s, um/s
fmu="$(kv "$FLOOR" mu)"
echo "BE_01=$(r "($FV0 * $FV0 / (2 * $fmu * $G) - $FV0 * 0.01 / 2) * 1e9"); BE_001=$(r "($FV0 * $FV0 / (2 * $fmu * $G) - $FV0 * 0.001 / 2) * 1e9"); CREEP=$(r "0.01 * (1 - sqrt(1 - (sin($FTILT) / cos($FTILT)) / $fmu)) * 1e6")"
# the gripper: the grip on each finger and half the cube's weight, uN
gm="$(kv "$GRIP_CUBE" mass)"
echo "GRIP_UN=$(r "$GSTRONG * 1e6"); HALF_UN=$(r "$gm * $G / 2 * 1e6"); G_STRONG=$GSTRONG; G_WEAK=$GWEAK"
# the order test: half_cheetah's and ant's command files' episodes (their header's first field, the same in both),
# and the scenes' readings an episode, 200, which holds while the files keep the shape of 40 commands an episode
read -r e1 c1 _ < "$ACTD/half_cheetah.txt"; read -r e2 c2 _ < "$ACTD/ant.txt"
[ "$e1" = "$e2" ] && [ "$c1" = 40 ] && [ "$c2" = 40 ] || { echo "answers.sh: the command files do not have 40 commands an episode in both scenes" >&2; exit 2; }
echo "ORDER_EP=$e1; ORDER_RD=200"
