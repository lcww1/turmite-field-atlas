#!/bin/sh
# Run in the parent of report. Python 3.10+, standard library.
set -eu
export PYTHONPATH="$PWD/report/code:$PWD/report/witness:$PWD/report/examples" PYTHONDONTWRITEBYTECODE=1
py=${PYTHON:-python3}
verify() {
  if command -v sha256sum >/dev/null; then sha256sum --quiet -c "$1"
  else shasum -a 256 -c "$1" >/dev/null; fi
}
(cd report
 verify SHA256SUMS
 verify reference/frozen60.sha256
 (cd raw; verify complete.sha256)
 (cd input; verify SHA256SUMS)
 (cd resume; verify state.sha256))
for doc in arc14 count; do
 grep -E '^[0-9a-f]{64}  report/' report/notes/$doc.txt | while read -r sum path;do
   if command -v sha256sum >/dev/null;then actual=$(sha256sum "$path");else actual=$(shasum -a 256 "$path");fi
   test "$sum  $path" = "$actual"
 done
done
for d in square60 count60 west60 three60 link60 burst60 westReturn60;do (cd report/examples/$d; verify SHA256SUMS);done
echo 'Digests checked'
for short in three60 link60 west60 burst60 westReturn60; do
 "$py" -I report/examples/$short/replay.py
done
for code in checkpoint47 audit60 score60 static60 restore60 west60 panelCheck60 squareAudit60 connection60 count60 pair60 burst60 westMatch60;do
 "$py" -u report/code/$code.py
done
echo 'Compact replay checks passed'
