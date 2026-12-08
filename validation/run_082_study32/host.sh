#!/usr/bin/env bash
# Run 082: Study 32 (preregistrations/PREREGISTRATION_32.md, amendments 1 and 2): build P11 (ports_v11.patch, the set
# through J10); each fix's plays with the options amendment 1 lists, on L, A (P11, every switch off) and B (that fix's
# switch on); play_25.sh's parts on A (P11's I line) and on B with all five switches on (reported).
P=~/work/run082; . ~/work/prep_p11.sh
CH="mass1=1.225 mass2=0.850 radius=0.0450 arm1=0.322 len1=0.580 arm2=0.204 angle1=0 angle2=0.064 omega1=2.83 omega2=0.75 gravity=0"
ARM="mass=2.056 radius=0.0407 arm=0.371 gravity=0"
sw() { case $1 in j4) echo SUPERDEX_NE_TERMS_CORIOLIS=1;; j5) echo SUPERDEX_NE_TERMS_NO_LIMITS=1;; j6) echo SUPERDEX_JOINT_UNWRAP=1;; j7) echo SUPERDEX_JOINT_ANCHOR_LIMIT=1;; j10) echo SUPERDEX_ROTATION_RATE_RELATIVE=1;; esac; }
run() { # <fix> <arm L|A|B> <rig> <out> <options...>
  local fix="$1" arm="$2" rig="$3" out="$4"; shift 4
  local T=$TP E=""; [ $arm = L ] && T=$TL; [ $arm = B ] && E="$(sw $fix)"
  # shellcheck disable=SC2086
  env $E $T/sdx_${rig}64 "$P/${out}_$arm.txt" "$@" > "$P/${out}_$arm.out" 2>&1
}
note "plays start"
for arm in L A B; do
  for d in 0.01 0.001; do run j4 $arm chain j4_dt$d dt=$d $CH secs=$d neterms=1; done
  run j5 $arm joint j5_active dt=0.01 $ARM angle0=0.28 lo=0.29 hi=3 limitk=1868 secs=0.01 neterms=1
  run j5 $arm joint j5_nolimit dt=0.01 $ARM angle0=0.28 secs=0.01 neterms=1
  for a in 3.95 -3.95 10.233185; do run j6 $arm joint j6_a$a dt=0.01 $ARM secs=0.01 j6trip=1 angle0=$a; done
  run j7 $arm joint j7_limit dt=0.01 $ARM angle0=0.05 lo=0 hi=3 limitk=1868 coulomb=2.44 torque=-5.91 torqueoff=0.5 secs=1.5
  run j7 $arm joint j7_nolimit dt=0.01 $ARM angle0=0.05 coulomb=2.44 torque=-5.91 torqueoff=0.5 secs=1.5
  run j10 $arm contact j10_damped dt=0.01 mass=1.225 radius=0.0450 h0=50 lock=1 rotk=1e-6 rotd=0.0006 wz0=2.38 secs=3
  run j10 $arm contact j10_undamped dt=0.01 mass=1.225 radius=0.0450 h0=50 lock=1 rotk=1e-6 rotd=0 wz0=2.38 secs=3
done
play25 A P11 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
play25 Ball P11 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none $(sw j4) $(sw j5) $(sw j6) $(sw j7) $(sw j10) || exit 5
finish run082
