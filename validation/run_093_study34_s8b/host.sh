#!/usr/bin/env bash
# Run 093: Study 34 amendment 6, S8 on a restore that fails part way (the contact rig's s8=3: the saved bytes cut to
# half) and the matching restore (s8=2); the cube 2.237 kg, half-size 0.0469 m, from 0.35 m at 0.73 m/s; on L, A, B of
# build P19 (S8 = SUPERDEX_RESTORE_VALIDATE). Uses run 092's prep (P19 built and its rigs) with this run's record.
set -uo pipefail
P=~/work/run093; mkdir -p "$P"; LOG="$P/host.log"
cd ~/work || exit 2
note() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }
until [ -f b-P19.done ] && [ -f b-L.done ]; do sleep 10; done
sha256sum ~/work/record093.tgz | sed "s#$HOME/#~/#" > "$P/inputs.sha256"
CXXD="$(mktemp -d)"; ln -s "$(command -v clang++)" "$CXXD/c++"
for b in L:src-L P19:src-P19; do n=${b%%:*}; s=${b#*:}
  rm -rf "rec93-$n"; mkdir -p "rec93-$n"; tar -xzf ~/work/record093.tgz -C "rec93-$n"
  ( cd "rec93-$n" && PATH="$CXXD:$PATH" SUPERDEX_SRC=$HOME/work/$s SUPERDEX_BUILD=$HOME/work/b-$n SRC=sdx_contact.cpp OUT=sdx_contact64 \
      LIB=mochi_physics_double bash tools/build_player.sh > "$P/rig_$n.log" 2>&1 ) || { note "FAIL rig $n"; exit 4; }
done
rm -rf "$CXXD"; sha256sum rec93-*/tools/sdx_contact64 | sed "s#$HOME/#~/#g" > "$P/rigs.txt"
CUBE="mass=2.237 radius=0.0469 h0=0.35 vx0=0.73 dt=0.01 secs=1"
note "plays start"
for arm in L A B; do
  T=~/work/rec93-P19/tools; E=""; [ $arm = L ] && T=~/work/rec93-L/tools; [ $arm = B ] && E="SUPERDEX_RESTORE_VALIDATE=1"
  for m in 3 2; do
    # shellcheck disable=SC2086
    env $E $T/sdx_contact64 "$P/s8_${m}_$arm.txt" $CUBE s8=$m > "$P/s8_${m}_$arm.out" 2>&1
  done
done
note "plays done"; tar -C ~/work -czf ~/work/run093.tgz run093; note "RUN093 FINISHED"
