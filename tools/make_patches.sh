#!/bin/bash
# The deeper dive's two patches against SuperDex v1.1.0, made again after any change to SuperDex Evolved's copy of
# Meta's files or to the performance patches.
#
# Usage: tools/make_patches.sh <superdex-evolved checkout> [commit, default HEAD]
#
#   patches/v1.1.0/superdex_universal.patch    the uplift (every change SuperDex Evolved makes to Meta's files in v1.1.0)
#                                              and the performance patches, as one patch; written here
#   patches/v1.1.0/superdex_performance.patch  the performance patches alone, for stock v1.1.0; kept by hand, checked
#                                              here to apply to a clean v1.1.0
#   patches/v1.1.0/switches.md                 every switch either patch reads; written here
#
# The universal patch is a clean v1.1.0 with the uplift applied and then tools/patch_sources/performance_on_uplift.patch,
# the same performance patches written against the uplifted files. Left out of the uplift, because Evolved adds them
# beside SuperDex rather than changing it: the Senua AI engine, its bridge, the two build lines that hook the bridge in,
# and Evolved's own records and documents. bash 3.2 safe.
set -euo pipefail

evolved="${1:?usage: tools/make_patches.sh <superdex-evolved checkout> [commit]}"
commit="${2:-HEAD}"
here="$(cd "$(dirname "$0")/.." && pwd)"
out="$here/patches/v1.1.0"
overlay="$here/tools/patch_sources/performance_on_uplift.patch"
perf="$out/superdex_performance.patch"
work="$(mktemp -d)"
trap 'rm -rf "${work:?}"' EXIT

exclude=(':!senua_engine' ':!superdex_senua' ':!evolved' ':!notes' ':!README.md' ':!README_SUPERDEX.md'
         ':!LICENSE-SUPERDEX-EVOLVED.md' ':!CMakeLists.txt' ':!cmake/settings.cmake')

cd "$evolved"
full="$(git rev-parse "$commit")"
base="$(git rev-parse v1.1.0^{commit})"
git diff --binary "$base" "$full" -- . "${exclude[@]}" > "$work/uplift.patch"

# The two build files must carry nothing but the bridge's hook; anything else in them belongs in the patch.
other="$(git diff "$base" "$full" -- CMakeLists.txt cmake/settings.cmake | grep '^[+-][^+-]' | grep -v -i 'senua' \
    | grep -v -x -F '+endif ()' || true)"
if [ -n "$other" ]; then
    echo "the build files change more than the bridge's hook; add those lines to the patch:" >&2
    echo "$other" >&2
    exit 1
fi

# A scratch repository holding v1.1.0's copy of every file the given patches touch (v1.1.0 is 1.4 GB; the patches
# touch about a hundred files), then the universal tree: the uplift, then the performance overlay.
fresh() {
    local dir="$1" f; shift
    mkdir -p "$dir"
    for f in $(cat "$@" | grep '^diff --git a/' | sed 's#^diff --git a/##; s# b/.*##' | sort -u); do
        if git cat-file -e "$base:$f" 2>/dev/null; then echo "$f"; fi
    done > "$dir.files"
    git archive "$base" $(cat "$dir.files") | tar -x -C "$dir"
    ( cd "$dir" && git init -q && git add -A &&
      git -c user.name=make_patches -c user.email=make_patches@localhost commit -q -m v1.1.0 )
}
fresh "$work/u" "$work/uplift.patch" "$overlay"
( cd "$work/u" && git apply "$work/uplift.patch" && git apply "$overlay" && git add -A && git diff --cached --binary ) \
    > "$out/superdex_universal.patch"
fresh "$work/p" "$perf"
( cd "$work/p" && git apply --check "$perf" ) || { echo "the performance patch does not apply to v1.1.0" >&2; exit 1; }
cd "$here"

# Each switch with the files whose added lines name it, one "switch file" pair a line (bash 3.2 has no maps), over both
# patches. Only the names the code reads as switches count (a feature macro or a warning's tag is named, not read).
pairs="$work/pairs"
for p in "$out/superdex_universal.patch" "$perf"; do
    file=""
    while IFS= read -r line; do
        case "$line" in
            "diff --git a/"*) file="${line#diff --git a/}"; file="${file%% b/*}" ;;
            "+"*)
                rest="$line"
                while [[ "$rest" =~ (SUPERDEX_[A-Z0-9_]+) ]]; do
                    sw="${BASH_REMATCH[1]}"
                    echo "$sw $file" >> "$pairs"
                    rest="${rest#*"$sw"}"
                done ;;
        esac
    done < "$p"
done
sort -u -o "$pairs" "$pairs"
read_by_code="$(cat "$out/superdex_universal.patch" "$perf" | grep '^+' | grep -E 'Senua(Switch|Fix|Perf)On\(|getenv\(' \
    | grep -o '"SUPERDEX_[A-Z0-9_]*"' | tr -d '"' | sort -u)"
grep -E "^($(echo $read_by_code | tr ' ' '|')) " "$pairs" > "$pairs.read" || true
mv "$pairs.read" "$pairs"
files_of() { local list="" sw f; while read -r sw f; do list="${list}${list:+, }\`${f##*/}\`"; done < <(grep "^$1 " "$pairs" || true); echo "$list"; }
in_perf() { grep -q "\"$1\"" "$perf"; }

# Status and description: Evolved's settings page (its section headings give the status, a table row naming the
# switch the description), except for the switches the performance overlay adds or makes performance patches, which
# Evolved's page does not describe: those are described here.
settings="$work/settings.md"
git -C "$evolved" show "$full:evolved/docs/settings.md" > "$settings"
overlay_status() {
    case "$1" in
        SUPERDEX_STEP_SETTLE|SUPERDEX_C1_FORWARD_K) echo "Performance" ;;
        *) echo "" ;;
    esac
}
overlay_what() {
    case "$1" in
        SUPERDEX_STEP_SETTLE) echo "Each time step solved only as far as its own error (each degree of freedom against the change of its last two steps, Milne's device), in place of the uplift's fixed tolerance of 1e-4: a step ends, its last correction taken, when that correction is within every degree of freedom's own error and at most half the increment before it (Newton's contraction), and the force left in each degree of freedom is within the inertial force of its own error; acts with the uplift's converged configuration at its defaults and an integrator of order one or two, not in differentiable or IK scenes; see docs/performance-explainer.md" ;;
        SUPERDEX_C1_FORWARD_K) echo "C1's friction derivative made exact (K1) in the Newton matrix of a settling time step, on contacts without normal damping; derivative checks and back-propagation keep C1's documented derivative; acts only with C1 on" ;;
    esac
}
status_of() {
    local s; s="$(overlay_status "$1")"
    [ -z "$s" ] || { echo "$s"; return; }
    local section="" line
    while IFS= read -r line; do
        case "$line" in "## "*) section="${line#\#\# }" ;; *"$1"[!A-Z0-9_]*|*"$1") echo "$section"; return ;; esac
    done < "$settings"
    echo "not on the settings page"
}
what_of() {
    local w; w="$(overlay_what "$1")"
    [ -z "$w" ] || { echo "$w"; return; }
    local line rest m0 m1
    line="$(grep -F "\`$1" "$settings" | grep "^| " | head -1 || true)"
    [ -n "$line" ] || { echo ""; return; }
    rest="${line#| }"; rest="${rest#*| }"; rest="${rest%% |*}"
    while [[ "$rest" =~ \[([^]]*)\]\([^\)]*\) ]]; do m0="${BASH_REMATCH[0]}"; m1="${BASH_REMATCH[1]}"; rest="${rest/"$m0"/$m1}"; done
    echo "$rest"
}

# SUPERDEX_UPLIFT=1 turns on every correction read by SenuaFixOn: the page's "On by default" must be exactly that set.
fixon="$(git -C "$work/u" grep -h -o 'SenuaFixOn("SUPERDEX_[A-Z0-9_]*")' -- superdex_physics | sed 's/SenuaFixOn("//; s/")//' | sort -u)"
ondefault="$(for sw in $(cut -d" " -f1 "$pairs" | sort -u); do [ "$(status_of "$sw")" = "On by default" ] && echo "$sw"; done | sort -u)"
if [ "$fixon" != "$ondefault" ]; then
    echo "the settings page's 'On by default' differs from the switches read by SenuaFixOn:" >&2
    diff <(echo "$fixon") <(echo "$ondefault") >&2 || true
    exit 1
fi
# The performance patches, each read by SenuaPerfOn: the statuses above must mark exactly those, and the master switch.
perfon="$( (echo SUPERDEX_PERFORMANCE; git -C "$work/u" grep -h -o 'SenuaPerfOn("SUPERDEX_[A-Z0-9_]*")' -- superdex_physics | sed 's/SenuaPerfOn("//; s/")//') | sort -u)"
perfpage="$(for sw in $(cut -d" " -f1 "$pairs" | sort -u); do [ "$(status_of "$sw")" != "Performance" ] || echo "$sw"; done | sort -u)"
if [ "$perfon" != "$perfpage" ]; then
    echo "the statuses' 'Performance' differs from the switches read by SenuaPerfOn:" >&2
    diff <(echo "$perfon") <(echo "$perfpage") >&2 || true
    exit 1
fi
status_shown() {
    case "$1" in
        SUPERDEX_UPLIFT) echo "The uplift: 1 turns on every switch marked \"With the uplift\" and every performance patch (universal patch only)" ;;
        SUPERDEX_UPLIFT_DEFAULT) echo "Build setting: the uplift's default when \`SUPERDEX_UPLIFT\` is unset (0)" ;;
        SUPERDEX_PERFORMANCE) echo "Performance: 1 turns on every performance patch, 0 turns every one off; unset, they follow the uplift" ;;
        *) local s; s="$(status_of "$1")"
           case "$s" in
               "On by default") echo "With the uplift" ;;
               Performance) if in_perf "$1"; then echo "Performance (both patches)"; else echo "Performance (universal patch)"; fi ;;
               *) echo "$s" ;;
           esac ;;
    esac
}
{
    echo "# Switches"
    echo
    echo "Generated by \`tools/make_patches.sh\` from SuperDex Evolved at \`${full:0:12}\` and the performance patches,"
    echo "against v1.1.0 (\`${base:0:12}\`): every switch either patch reads, its status, what it does and the files"
    echo "that read it. Each is an environment variable, read once."
    echo
    echo "- **Nothing set: SuperDex v1.1.0** (byte for byte with the performance patch; with the universal patch, every"
    echo "  play at 64 bits, two exceptions open: docs/open-items.md)."
    echo "- **\`SUPERDEX_UPLIFT=1\`** (universal patch): every switch marked \"With the uplift\" and every performance patch."
    echo "- **\`SUPERDEX_PERFORMANCE=1\`** (either patch): every performance patch; \`0\` turns them all off, even with the"
    echo "  uplift."
    echo "- **A single switch at \`1\` or \`0\`** decides that change alone: for an A/B check against v1.1.0, not for use."
    echo
    echo "| Switch | Status | What it does | Files |"
    echo "|---|---|---|---|"
    for sw in $(cut -d" " -f1 "$pairs" | sort -u); do
        echo "| \`$sw\` | $(status_shown "$sw") | $(what_of "$sw") | $(files_of "$sw") |"
    done
} > "$out/switches.md"

sha() { shasum -a 256 "$1" | cut -c1-16; }
echo "universal:   $(grep -c '^diff --git' "$out/superdex_universal.patch") files, sha256 $(sha "$out/superdex_universal.patch")"
echo "performance: $(grep -c '^diff --git' "$perf") files, sha256 $(sha "$perf")"
echo "from SuperDex Evolved ${full:0:12} against v1.1.0 ${base:0:12}"
