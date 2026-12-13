#!/bin/bash
set -eu
old=$1
word=$2
read -r full stop < <(awk -F, '{print $7,$8}' "analysis/late/$word.row")
build/prefix "$word" "$old/$word.zstblocks" "work/live/$word.samples" "$full" "$stop" "work/live/$word.zstblocks" > "analysis/late/$word.prefix.tmp"
mv "analysis/late/$word.prefix.tmp" "analysis/late/$word.prefix"
