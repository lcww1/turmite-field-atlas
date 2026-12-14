"""Close the first-stage tables and model code before running further clocks."""

from pathlib import Path
from run import hashed, now
from verify import stage_check, check_manifest, synthetic


def main():
    assert not Path("LANDMARK.sha256").exists() and not Path("follow.csv").exists()
    for name in ("PROTOCOL.sha256", "FROZEN.sha256", "ENGINE.sha256"):
        check_manifest(name)
    synthetic()
    table = stage_check("landmark")
    assert len(table) == 384
    print("Unexposed suffixes", [s["id"] for s in table if s["letter35"] == "0"])
    print("Unresolved guards", [s["id"] for s in table if s["stop"] == "resource"])
    Path("scores-frozen.utc").write_text(now() + "\n")
    names = [
        "FROZEN.sha256",
        "ENGINE.sha256",
        "scores-frozen.utc",
        "src/score.py",
        "src/collect.py",
        "src/compare.py",
        "src/check_events.hpp",
        "src/audit.cpp",
        "src/recheck.py",
        "src/follow.py",
        "src/retry.py",
    ]
    files = [Path(name) for name in names] + sorted(Path(".").glob("landmark*"))
    Path("LANDMARK.sha256").write_text(
        "".join(hashed(p) + "  " + str(p) + "\n" for p in files)
    )
    print("Landmark SHA256", hashed(Path("LANDMARK.sha256")))


if __name__ == "__main__":
    main()
