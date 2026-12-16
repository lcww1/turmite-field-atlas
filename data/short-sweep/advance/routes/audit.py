"""Reproduce the frozen scores, proof inputs and optional C++ scalar replays.

Run in this directory with Python 3.11+ and assertions enabled. Pass a fresh
directory as --scalar to compile and run all positive certificates there.
"""

import argparse, contextlib, hashlib, os, shutil, subprocess, sys
from pathlib import Path

if not __debug__:
    raise RuntimeError("Use Python without -O")

ROOT = Path(__file__).resolve().parent


def hashes(name):
    for line in Path(name).read_text().splitlines():
        digest, target = line.split("  ", 1)
        assert hashlib.sha256(Path(target).read_bytes()).hexdigest() == digest, target
    print("Verified", name, flush=True)


def score():
    import survey, new20

    # Re-run the frozen ranking in situ, intercepting only the CSV writer.
    def compare(path, rows):
        import io, csv

        f = io.StringIO()
        w = csv.DictWriter(f, list(rows[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
        assert f.getvalue() == path.read_text(), path

    survey.write = new20.write = compare
    with open(os.devnull, "w") as dest, contextlib.redirect_stdout(dest):
        survey.evaluate(False)
        os.chdir(ROOT / "twenty")
        try:
            new20.main(False)
        finally:
            os.chdir(ROOT)
    print("Both frozen CSV scores match", flush=True)


def scalar(dst):
    dst = dst.resolve()
    dst.mkdir()
    text = Path("source/longer_certificate.cpp").read_text().replace("m<=19", "m<=20")
    cpp = dst / "replay.cpp"
    exe = dst / "replay"
    cpp.write_text(text)
    subprocess.run(
        [
            os.environ.get("CXX", "c++"),
            "-std=c++17",
            "-O2",
            "-pedantic-errors",
            cpp,
            "-o",
            exe,
        ],
        check=True,
    )
    files = sorted(
        p for d in ("inputs", "tests", "twenty/tests") for p in Path(d).glob("*.proof")
    )
    assert len(files) == 133
    total = 0
    for p in files:
        fields = p.read_text().splitlines()[0].split()[:5]
        assert subprocess.check_output([exe, *fields]) == p.read_bytes(), p
        total += int(fields[1])
    print(
        f"All {len(files)} scalar certificates are byte-identical after {total:,} steps to the screen clocks.",
        flush=True,
    )


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--scalar", type=Path)
    args = cli.parse_args()
    assert ROOT == Path.cwd()
    for h in ["protocol.sha256", "next.sha256"]:
        hashes(h)
    score()
    for m in [
        "generate",
        "link_generate",
        "layouts",
        "switch_generate",
        "four_generate",
        "stretch_generate",
        "bridge_generate",
        "earlier_generate",
    ]:
        subprocess.run([sys.executable, "-B", m + ".py", "--check"], check=True)
    subprocess.run([sys.executable, "-B", "verify.py"], check=True)
    if args.scalar:
        scalar(args.scalar)


if __name__ == "__main__":
    main()
