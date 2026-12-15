"""Fit the historical insets without opening any later crossing logs."""

from crossing import DATA, training, save
from pathlib import Path
import sys, hashlib, datetime

inputs = Path(sys.argv[1])
pred = DATA / "predictions.csv"
assert not pred.exists(), "use fresh output directory"
rows, pairs = training(inputs)
save(pred, rows)
files = (
    [pred]
    + sorted(inputs.glob("*.events"))
    + sorted(inputs.glob("*.checks"))
    + sorted(inputs.glob("*.ledger"))
)
files += sorted(inputs.glob("*.sides"))+sorted(inputs.glob("*.samples"))
assert len(files) == 15
manifest = DATA / "prediction-inputs.sha256"
manifest.write_text(
    "".join(
        hashlib.sha256(f.read_bytes()).hexdigest() + "  " + f.name + "\n" for f in files
    )
)
stamped = DATA / "prediction.utc"
stamped.write_text(datetime.datetime.now(datetime.timezone.utc).isoformat() + "\n")
for q in rows:
    print(q["rule"], q["matches"], q["longest"], q["inset"])
print(
    stamped.read_text().strip(),
    "frozen",
    hashlib.sha256(pred.read_bytes()).hexdigest(),
    flush=True,
)
