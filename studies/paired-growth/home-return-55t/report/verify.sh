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
 verify reference/frozen55.sha256
 (cd raw; verify complete.sha256)
 (cd input; verify SHA256SUMS)
 (cd resume; verify state.sha256))
for doc in secondary panel-time; do
 grep -E '^[0-9a-f]{64}  report/' report/notes/$doc.txt | while read -r sum path;do
   if command -v sha256sum >/dev/null;then actual=$(sha256sum "$path");else actual=$(shasum -a 256 "$path");fi
   test "$sum  $path" = "$actual"
 done
done
echo 'Digests checked'
for short in repair55 paired55 four55 hidden55 link55 miss55; do
 "$py" -I report/examples/$short/replay.py
done
for code in checkpoint47 audit55 score55 static55 panelCheck55 connection55 restore55 paired55 westEdge55;do
 "$py" -u report/code/$code.py
done
echo 'Compact replay checks passed'
