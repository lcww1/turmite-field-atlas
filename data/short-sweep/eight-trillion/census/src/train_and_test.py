"""Two-worker dispatch with a mandatory prediction freeze before late measurements."""

from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import csv, subprocess, sys, os, shutil, time, fcntl, datetime, hashlib
from crossing import DATA, ROOT, read, roster, FIT, END

build, work = map(lambda a: Path(a).resolve(), sys.argv[1:3])
work.mkdir(exist_ok=True, parents=True)
lockfile = (work / "cross.lock").open("a")
fcntl.flock(lockfile, fcntl.LOCK_EX | fcntl.LOCK_NB)
first = work / "training"
test = work / "testing"
first.mkdir(exist_ok=True)
test.mkdir(exist_ok=True)


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def room():
    while shutil.disk_usage(work).free < 220 * 2**30 or (
        sys.platform == "darwin"
        and subprocess.run(
            ["/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level"],
            capture_output=True,
            text=True,
        ).stdout.strip()
        in ("2", "4")
    ):
        time.sleep(20)


def prep(w):
    if (first / (w + ".done")).exists():
        return
    room()
    start = time.monotonic()
    print(now(), "training", w, flush=True)
    subprocess.run([build / "first", w, first], check=True)
    (first / (w + ".done")).write_text(now() + "\n")
    print(now(), "completed early", w, round(time.monotonic() - start, 2), flush=True)


def later(group):
    if all((test / (q["rule"] + ".done")).exists() for q in group):
        return
    args = [build / "cross", test, str(END)]
    for q in group:
        args += [q["rule"], str(q["inset"] or 0)]
    room()
    start = time.monotonic()
    print(now(), "late starts", *args[3:], flush=True)
    subprocess.run(args, check=True)
    for q in group:
        (test / (q["rule"] + ".done")).write_text(now() + "\n")
    print(
        now(),
        "completed late",
        *args[3:],
        round(time.monotonic() - start, 2),
        flush=True,
    )


with ThreadPoolExecutor(2) as threads:
    list(threads.map(prep, roster()))
    if not (DATA / "predictions.csv").exists():
        subprocess.run(
            [sys.executable, "-B", ROOT / "src/freeze.py", first], check=True
        )
    for line in (DATA / "prediction-inputs.sha256").read_text().splitlines():
        digest, name = line.split("  ", 1)
        path = DATA / name if name == "predictions.csv" else first / name
        assert hashlib.sha256(path.read_bytes()).hexdigest() == digest
    assert (DATA / "prediction.utc").exists()
    rows = read(DATA / "predictions.csv")
    assert set(roster()) == {q["rule"] for q in rows}
    groups = [rows[i : i + 3] for i in range(0, 15, 3)] + [rows[15:17], rows[17:19]]
    list(threads.map(later, groups))
print(now(), "complete", flush=True)
