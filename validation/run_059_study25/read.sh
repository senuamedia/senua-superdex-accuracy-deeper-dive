#!/usr/bin/env bash
# Run 059's port lines (preregistrations/PREREGISTRATION_25.md, "The ports"): I by byte comparison of the play files, K
# by measure/runners/sx_study25_run.sh (amendments 1 and 2) on each port's folder (its rule lines picked by name; nothing re-measured here).
# usage: bash validation/run_059_study25/read.sh <measure kit folder: sx_study25_run.sh, sx_contact, sx_contact_suite.sh,
#        sx_settings3>        (from the repository root; run 059's play folders under validation/run_059_study25/)
set -u
K="${1:?measure kit folder}"; D=validation/run_059_study25; OUT="$D/reading_ports.txt"; : > "$OUT"
# I: P0 against L, every play file; each port's stock-role plays against L's
same_tree() { # <a folder> <b folder> <label>: every play file of a also in b, byte for byte
  local n=0 d=0 f rel
  while IFS= read -r f; do rel="${f#$1/}"; n=$((n + 1)); cmp -s "$f" "$2/$rel" || { d=$((d + 1)); echo "  differs: $rel" >> "$OUT"; }; done \
    < <(find "$1" -type f \( -name '*_[0-9]*.txt' -o -name '*_enc.pcm' -o -name '*_[0-9]*_[ab].txt' \) | sort)
  echo "I $3 plays $n differ $d : $([ "$d" = 0 ] && [ "$n" -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
}
same_tree "$D/L/runs" "$D/P0/runs" "P0_every_play_as_L"
for p in P_C1 P_C2 P_C5 P_J2 P_J1 P_all; do
  for part in arm_stock joints_stock cloud_stock deform_stock grip_stock; do same_tree "$D/L/runs/$part" "$D/$p/runs/$part" "${p}_${part}_as_L"; done
  for sc in cart_pole half_cheetah ant; do
    if cmp -s "$D/L/runs/bench/${sc}_stock_enc.pcm" "$D/$p/runs/bench/${sc}_stock_enc.pcm"; then echo "I ${p}_bench_${sc}_stock_as_L : HELD" >> "$OUT"; else echo "I ${p}_bench_${sc}_stock_as_L : FAILED" >> "$OUT"; fi
  done
done
# every folder read by the seed-25 runner (amendment 1) (its out file masked of the home folder)
for p in L P0 P_C1 P_C2 P_C5 P_J2 P_J1 P_all; do
  bash "$K/sx_study25_run.sh" "$D/$p" "$D/$p/reading.txt" > /dev/null 2>&1
  sed -i '' "s#$HOME/#~/#g" "$D/$p/reading.txt" 2>/dev/null || sed -i "s#$HOME/#~/#g" "$D/$p/reading.txt"
done
# K: each port's registered lines, as the runner wrote them, and the same lines on P0 (the defect without the port)
kline() { # <port folder> <line name>
  local l; l="$(grep "^RULE $2 " "$D/$1/reading.txt" | head -1)"; [ -n "$l" ] || l="RULE $2 missing : FAILED"
  echo "K $1 $l" >> "$OUT"; echo "  P0 $(grep "^RULE $2 " "$D/P0/reading.txt" | head -1)" >> "$OUT"
}
for n in F2_T05_within_1_in_100_of_the_law F4_K3_no_suite_step_stops F4_K3_no_suite_step_diverges; do kline P_C1 $n; done
t09() { # the ninth digit of the first suite's code, as the runner wrote F3_K1
  grep "^RULE F3_K1_first_suite_all_ten " "$D/$1/reading.txt" | awk '{ print substr($4, 9, 1) }'; }
d="$(t09 P_C2)"; echo "K P_C2 T09_ninth_digit_of_F3_K1 $d : $([ "$d" = 1 ] && echo HELD || echo FAILED)" >> "$OUT"; echo "  P0 T09 $(t09 P0)" >> "$OUT"
kline P_C2 P2_lift_never_pulls
for n in L2_release_speed_damping_1 L2_release_speed_damping_2 L2_released_at_the_coarser_steps L3_lifted_off_the_limit L4_no_limit_step_stops_or_diverges; do kline P_J2 $n; done
for n in G2_one_arm_keeps_its_speed_1.55 G2_one_arm_keeps_its_speed_3.75 G2_one_arm_keeps_its_speed_4.75 G4_momentum_kept_solver_converged \
         G4_energy_drift_shipped_step G4_energy_drift_quarter_step G4_energy_drift_sixteenth_step G5_energy G5_momentum \
         G6_loss_under_gravity_1/1 G6_loss_under_gravity_1/4 G6_loss_under_gravity_1/16 G6_loss_falls_with_the_step G7_no_step_stops \
         G7_no_step_diverges G8_JT1_a_free_arm_keeps_its_speed G8_J2_a_driven_arm G8_J4_slip_at_its_right_answer J1_a_free_arm_keeps_999_in_1000 \
         J5_no_arm_step_stops_or_diverges B1_half_cheetah_final_no_step_diverges B2_half_cheetah_final_stops_no_more_than_1_in_1000 \
         B1_ant_final_no_step_diverges B2_ant_final_stops_no_more_than_1_in_1000 B1_cart_pole_final_no_step_diverges \
         B2_cart_pole_final_stops_no_more_than_1_in_1000; do kline P_J1 $n; done
{ echo "SUMMARY I held $(grep -c '^I .* : HELD' "$OUT") failed $(grep -c '^I .* : FAILED' "$OUT")"
  for p in P_C1 P_C2 P_J2 P_J1; do echo "SUMMARY K $p held $(grep -c "^K $p .* : HELD" "$OUT") failed $(grep -c "^K $p .* : FAILED" "$OUT")"; done; } >> "$OUT"
