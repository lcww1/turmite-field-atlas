import csv, hashlib, subprocess, concurrent.futures
from pathlib import Path

folder = Path("highways")
rows = list(csv.DictReader((folder / "verified.csv").open()))
assert len(rows) == 24


def check(r):
    trace = (folder / "traces" / (r["word"] + ".csv")).read_bytes()
    assert hashlib.sha256(trace).hexdigest() == r["trace_sha256"]
    cmd = ["build/second"] + [
        r[k] for k in "word period east north path pose full".split()
    ]
    result = subprocess.run(cmd, input=trace, stdout=subprocess.PIPE, check=True)
    print(result.stdout.decode().strip(), flush=True)
    return result.stdout


with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    checks = list(pool.map(check, rows))
Path("second/independent.csv").write_bytes(
    b"word,period,symbol_checks,max_copy,verdict\n" + b"".join(checks)
)
