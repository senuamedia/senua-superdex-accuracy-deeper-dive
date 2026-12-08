# measure/runners/p1_lib.sh -- shared by phase 1's reading scripts (Studies 26 on). Sourced; needs K (the folder with
# sx_contact) and OUT (the reading file) set.
#   same <a tree> <b tree> <label> [name regex]: every play file of a (names matching the regex, if given) byte for byte
#        in b: writes "I|S <label> plays n differ d : HELD|FAILED"; a tree with no play file fails
#   tip <file>: sx_contact deform's tip_drop_nm
#   creep <file>: sx_contact creep's mean_speed_ums (mean over the play's second half)
#   meanabs <file> <column> <from step>: the mean of |column| over the rows from that step on (contact rig files:
#        column 3 vx um/s, 4 vy um/s; joint rig files: column 3 speed urad/s)
#   rule <name> <HELD|FAILED condition 0|1>: writes "RULE name : HELD|FAILED"
same() {
  local a="$1" b="$2" label="$3" rx="${4:-.}" n=0 d=0 f rel
  while IFS= read -r f; do rel="${f#$a/}"; n=$((n + 1)); cmp -s "$f" "$b/$rel" || { d=$((d + 1)); echo "  differs: $rel" >> "$OUT"; }; done \
    < <(find "$a" -type f \( -name '*_[0-9]*.txt' -o -name '*_enc.pcm' -o -name '*_[0-9]*_[ab].txt' \) | grep -E "$rx" | sort)
  echo "$label plays $n differ $d : $([ "$d" = 0 ] && [ "$n" -gt 0 ] && echo HELD || echo FAILED)" >> "$OUT"
}
tip() { "$K/sx_contact" deform "$1" | tr ' ' '\n' | grep -A1 '^tip_drop_nm$' | tail -1; }
creep() { "$K/sx_contact" creep "$1" | tail -1 | awk '{ for (i = 1; i <= NF; i++) if ($i == "mean_speed_ums") print $(i + 1) }'; }
meanabs() { awk -v c="$2" -v s="$3" 'NR > 1 && $1 >= s { x = $c; if (x < 0) x = -x; t += x; n++ } END { if (n) printf "%d", t / n + 0.5 }' "$1"; }
rule() { echo "RULE $1 : $([ "$2" = 1 ] && echo HELD || echo FAILED)" >> "$OUT"; }
