#!/bin/bash
set -eu
end=$1
start=$2
file=predictions/$end.json
if ! test -e predictions/late;then
  for i in {1..110};do
    test -s "$file" && break
    sleep 1
  done
fi
if test -s "$file";then
  digest=$(sha256sum "$file" | cut -d' ' -f1)
else
  digest=missing
  touch predictions/late
fi
printf '%s,%s,%s,%s\n' "$start" "$end" "$digest" "$(date --utc --iso-8601=ns)" >>block-receipts.csv
