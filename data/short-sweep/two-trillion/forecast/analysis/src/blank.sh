#!/bin/bash
set -e -o pipefail
# Independently verify registered highway onsets from blank. May take hours.
for spec in analysis/late/*.row; do
    if test -f "$spec"; then
        IFS=, read -r w p x y path pose full witness < "$spec"
        build/second "$w" "$p" "$x" "$y" "$path" "$pose" "$full" < "analysis/late/$w.csv" | diff -u "analysis/late/$w.check" -
        echo "$w verified"
    fi
done
