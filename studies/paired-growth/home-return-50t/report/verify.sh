#!/bin/sh
# From the directory containing report. Python 3.10+.
set -eu
export PYTHONPATH="$PWD/report/code:$PWD/report/witness:$PWD/report/examples" PYTHONDONTWRITEBYTECODE=1
py=${PYTHON:-python3}
verify(){
    if command -v sha256sum >/dev/null; then sha256sum --quiet -c "$1"
    else shasum -a 256 -c "$1" >/dev/null;fi
}
(cd report
 verify SHA256SUMS
 verify reference/frozen.sha256
 (cd raw;verify complete.sha256)
 (cd input;verify SHA256SUMS)
 (cd resume;verify state.sha256))
for doc in screen-time odd-stamp;do
   grep -E '^[0-9a-f]{64}  report/' report/notes/$doc.txt | while read -r sum path;do
     if command -v sha256sum >/dev/null;then actual=$(sha256sum "$path");else actual=$(shasum -a 256 "$path");fi
     test "$sum  $path" = "$actual"
   done
done
echo "Digests checked"
"$py" -I report/examples/natural50.py
"$py" -I report/examples/east50/east50.py
"$py" -I report/examples/return50/return50.py
for name in checkpoint47 results47 landmark50 literal50 scoreScreen50 odd50 eastReview50 dynamic47;do
    "$py" -u report/code/$name.py --check
done
echo 'Replay checks passed'

