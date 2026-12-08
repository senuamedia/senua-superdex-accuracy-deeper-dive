#!/bin/bash
# arms.sh <out dir> <arms file> <work root> <reference dir> <actions dir>: Study 76's accuracy plays, one at a time.
# The arms file has one arm a line, "<tag>|<build>|<player settings>|<environment>". Each arm plays half_cheetah and
# ant through Meta's loop on Study 38's commands with <work root>/rec-<build>/tools/sdx_player64 and is compared with
# the real motion of its own physics (the 16-substep reference: S16 for a tag starting with S or F, stock's physics;
# U16 otherwise): the RMS distance over each episode's first 20 steps and over the whole play. Writes <out dir>.txt.
set -u
O=${1:?out dir}; A=${2:?arms}; W=${3:?work root}; REF=${4:?reference dir}; ACT=${5:?actions dir}
mkdir -p "$O"; OUT=$O.txt; : > "$OUT"
say() { echo "$*" | tee -a "$OUT"; }
gap() { local nd=$3
  paste <(od -An -v -f "$1" | tr -s " " "\n" | grep -v "^$") <(od -An -v -f "$2" | tr -s " " "\n" | grep -v "^$") | \
    awk -v nd="$nd" '{d=$1-$2; if (d<0) d=-d; if (d!=d) d=1e30; s+=d*d; if (d>m) m=d; n++; st=int((NR-1)/nd)%200;
      if (st<20) {s20+=d*d; n20++; if (d>m20) m20=d}}
      END {printf "first20 %.4g (max %.3g) whole %.4g (max %.3g)", sqrt(s20/n20), m20, sqrt(s/n), m}'; }
for sc in half_cheetah ant; do
  nd=9; [ "$sc" = ant ] && nd=14
  grep -v '^#' "$A" | grep -v '^$' | while IFS='|' read -r tag build extra envs; do
    # shellcheck disable=SC2086
    env $envs "$W/rec-$build/tools/sdx_player64" "$sc" "$W/src-S/assets" "$ACT/$sc.txt" "$O/${sc}_$tag" timing=1 $extra \
      < /dev/null > "$O/${sc}_$tag.log" 2>&1
    t=$(grep "STATS timing" "$O/${sc}_$tag.log" | awk '{printf "step %.2f s, passes %d, trials %d", $6, $10, $12}')
    st=$(grep -o "converged [0-9]* stopped [0-9]* diverged [0-9]*" "$O/${sc}_$tag.log")
    rs=$(grep "STATS stop_reasons" "$O/${sc}_$tag.log" | cut -d' ' -f3-)
    ref=$REF/${sc}_U16_state.f32
    case "$tag" in S*|F*) ref=$REF/${sc}_S16_state.f32 ;; esac
    say "$sc $tag: $t | $st${rs:+ | $rs} | $(gap "$O/${sc}_${tag}_state.f32" "$ref" $nd) | state $(sha256sum < "$O/${sc}_${tag}_state.f32" | cut -c1-16)"
    rm -f "$O/${sc}_${tag}_enc.pcm"
  done
done
say "DONE"
