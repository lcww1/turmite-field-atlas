#!/usr/bin/env bash
# No private data or downloads required. Work in a new directory.
set -eu -o pipefail
root=$(cd "$(dirname "$0")" && pwd)
mkdir "$1"
cd "$1"
export PYTHONDONTWRITEBYTECODE=1
c++ -O3 -std=c++17 "$root/cert.cpp" -o cert
{
    echo "Case 44"
    ./cert 44
    echo "Case 84 2 1"
    ./cert 84 2 1
    for args in "39 2 -2" "40 2 -1" "44 1 -39" "44 2 0 central" "44 2 -39 visit"; do
        echo "Case $args"
        if ./cert $args; then echo "Unexpected control pass" >&2; exit 1; fi
    done
} >cert.log 2>&1
cmp cert.log "$root/cert.log"
echo "Native certificates and five challenge outcomes match"
python3 "$root/verify.py"
if [ "${2:-}" != "--main-only" ]; then
    c++ -O3 -std=c++17 "$root/controls/test.cpp" -o short
    while read -r args; do ./short $args; done <"$root/controls/cuts.txt" >checks.log
    cmp checks.log "$root/controls/checks.log"
    python3 "$root/controls/verify.py"
fi
if [ "${2:-}" = "--billion" ]; then
    c++ -O3 -std=c++17 "$root/profile.cpp" -o profile
    ./profile
    cmp samples.csv "$root/samples.csv"
    gzip -dc "$root/events.csv.gz" | cmp - events.csv
fi
