#!/usr/bin/env bash
set -euo pipefail

mode=${1:?use horizons TARGET START STOP STEP OUT or periodic SYSTEM FAMILY LIBR BRANCH MIN MAX OUT}
shift
case "$mode" in
  horizons)
    test "$#" -eq 5
    endpoint=https://ssd.jpl.nasa.gov/api/horizons.api
    output=$5
    args=(format=text "COMMAND='$1'" "CENTER='500@10'" "EPHEM_TYPE='VECTORS'"
          "START_TIME='$2'" "STOP_TIME='$3'" "STEP_SIZE='$4'" "OUT_UNITS='KM-S'"
          "REF_PLANE='ECLIPTIC'" "REF_SYSTEM='ICRF'" "TIME_TYPE='TDB'" "VEC_CORR='NONE'" "VEC_TABLE='2'" "CSV_FORMAT='YES'")
    ;;
  periodic)
    test "$#" -eq 7
    endpoint=https://ssd-api.jpl.nasa.gov/periodic_orbits.api
    output=$7
    args=("sys=$1" "family=$2" "libr=$3" "periodmin=$5" "periodmax=$6")
    if [[ $4 != - ]]; then args+=("branch=$4"); fi
    ;;
  *) printf 'Unknown JPL service %s\n' "$mode" >&2; exit 2 ;;
esac

query=()
for arg in "${args[@]}"; do query+=(--data-urlencode "$arg"); done
mkdir -p "$(dirname "$output")"
temp=$(mktemp "${output}.XXXXXX")
trap 'rm -f "$temp"' EXIT
curl -fsSG --retry 2 --max-time 40 "$endpoint" "${query[@]}" -o "$temp"
case "$mode" in
  horizons)
    if ! awk '/^\$\$SOE[[:space:]]*$/{ start=NR } /^\$\$EOE[[:space:]]*$/ && start && NR>start+1{ complete=1 } END{ exit !complete }' "$temp"; then
      printf 'Horizons response did not contain a complete vector table\n' >&2
      exit 1
    fi
    ;;
  periodic) jq -e '.data | length > 0' "$temp" >/dev/null ;;
esac
digest=$(sha256sum "$temp" | cut -d ' ' -f 1)
jq -n --arg source "$endpoint" --arg timestamp "$(date -u +%FT%TZ)" --arg sha256 "$digest" \
   '$ARGS.named + {parameters: $ARGS.positional}' --args "${args[@]}" > "${output}.metadata.json"
mv "$temp" "$output"
