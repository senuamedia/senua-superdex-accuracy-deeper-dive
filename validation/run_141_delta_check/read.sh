#!/bin/bash
# Run 141's reader: <run folder with v_defaults.txt and v_alloff.txt> <Evolved's runs/all_off_suite folder>
set -u
r="${1:?run folder}"; ref="${2:?the all_off_suite folder of Evolved}"
for f in v_defaults.txt v_alloff.txt; do [ -s "$r/$f" ] || { echo "missing or empty: $r/$f"; exit 1; }; done
count() { grep -v '^LISTED' "$1" | rev | cut -d' ' -f1 | rev | sort | uniq -c | tr -s ' ' | tr '\n' ';'; }
line() {
    local name="$1" got="$2" want="$3"
    if cmp -s "$got" <(gzip -dc "$want"); then echo "$name HOLDS ($(count "$got"))"; return 0; fi
    echo "$name FAILS ($(count "$got")); tests whose verdict differs:"
    diff <(gzip -dc "$want") "$got" | grep '^[<>]' | head -40
    return 1
}
ok=0
line D "$r/v_defaults.txt" "$ref/v_defaults.txt.gz" || ok=1
line O "$r/v_alloff.txt" "$ref/v_alloff.txt.gz" || ok=1
if [ $ok -eq 0 ]; then echo "DECISION: the delta is checked (B held: both suites ran on the patched build)"; else echo "DECISION: trace the differences"; fi
exit $ok
