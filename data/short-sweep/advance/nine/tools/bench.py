"""Compare regular dense segments at fixed states. Supply a fresh working directory.

Set LEAN_PATH to a built length-9 project, or use lake env. Invoke from a folder
where Lean 4.34.1 is selected. The output contains raw measurements and extracts.
"""

import csv
import hashlib
import os
import subprocess as sp
import sys
import time
from pathlib import Path

if not __debug__:
    raise SystemExit("Enable Python assertions")
directory = Path(sys.argv[1]).resolve()
directory.mkdir(parents=True)
os.environ["LEAN_NUM_THREADS"] = "1"
assert "4.34.1" in sp.check_output(["lean", "--version"], text=True)
assert "LEAN_PATH" in os.environ
os.environ["LEAN_PATH"] = str(directory) + os.pathsep + os.environ["LEAN_PATH"]
os.chdir(directory)
prefix = "TurmiteLean.Highways.SingleRight.Finite9.Part"


def imports(indices):
    return "".join(f"import {prefix}{i:03}\n" for i in indices)


options = "set_option maxRecDepth 200000\nset_option maxHeartbeats 0\n"


def pressure():
    if sys.platform == "darwin":
        return int(
            sp.check_output(
                ["sysctl", "-n", "kern.memorystatus_vm_pressure_level"], text=True
            )
        )
    return 1


def timed(command, name):
    while pressure() >= 2:
        time.sleep(5)
    with open(name, "w") as output:
        start = time.monotonic()
        proc = sp.Popen(command, stdout=output, stderr=output)
        _, status, r = os.wait4(proc.pid, 0)
        wall = time.monotonic() - start
        proc.returncode = os.waitstatus_to_exitcode(status)
    if proc.returncode:
        raise ValueError(name, proc.returncode)
    return [
        round(wall, 4),
        round(r.ru_utime + r.ru_stime, 4),
        r.ru_maxrss * (1 if sys.platform == "darwin" else 1024),
    ]


def trial(name, tag, key, src):
    path = Path(name + ".lean")
    obj = path.with_suffix(".olean")
    path.write_text(src)
    a = timed(["lean", "-j1", "-o", obj, path], name + ".build.log")
    b = timed(["leanchecker", "--verbose", name], name + ".replay.log")
    assert "replaying " + name in Path(name + ".replay.log").read_text().splitlines()
    record = [
        name,
        tag,
        key,
        obj.stat().st_size,
        hashlib.sha256(path.read_bytes()).hexdigest(),
        *a,
        *b,
    ]
    print(*record, flush=True)
    with open("trials.csv", "a") as out:
        csv.writer(out, lineterminator="\n").writerow(record)


def reject(name, code, at):
    path = Path(name + ".lean")
    path.write_text(code)
    result = sp.run(["lean", "-j1", path], check=False, capture_output=True, text=True)
    output = result.stdout + result.stderr
    assert (
        result.returncode != 0
        and "kernel" in output.lower()
        and (name + ".lean:" + str(at) + ":") in output
    ), output[:500]
    Path(name + ".log").write_text(output[:650] + "\n")
    print("Expected rejection", name, flush=True)
    path.unlink()


def controls():
    reject(
        "MissingPart",
        imports([82, 84])
        + """set_option pp.maxSteps 30
#quick_name localPiece0 srRaw9p82
#quick_name localPiece1 srRaw9p84
#quick_group badJoin localPiece 0 2
""",
        6,
    )
    reject(
        "WrongOffset",
        imports([0])
        + """set_option pp.maxSteps 30
#join_quick badStart srNamed9p 1 663
""",
        3,
    )


def compare():
    with open("trials.csv", "w") as out:
        csv.writer(out, lineterminator="\n").writerow(
            [
                "module",
                "trial",
                "mode",
                "bytes",
                "source_sha256",
                "build_wall",
                "build_cpu",
                "build_peak_bytes",
                "replay_wall",
                "replay_cpu",
                "replay_peak_bytes",
            ]
        )
    header = imports(range(53, 85)) + options
    for tag in [1, 2, 3]:
        modes = (
            ["load", "flat", "named", "two"]
            if tag != 2
            else ["two", "named", "flat", "load"]
        )
        for mode in modes:
            if mode == "load":
                trial("ImportOnly", tag, mode, header)
            elif mode in ("flat", "named"):
                title, stem = (
                    ("Direct32", "srRaw9p")
                    if mode == "flat"
                    else ("Named32", "srNamed9p")
                )
                trial(
                    title,
                    tag,
                    mode,
                    header + f"#quick_group proof{title} {stem} 53 32\n",
                )
            else:
                for k in range(4):
                    i = 53 + 8 * k
                    trial(
                        "Branch" + str(k),
                        tag,
                        mode,
                        imports(range(i, i + 8))
                        + options
                        + f"#quick_group via9x{k} srNamed9p {i} 8\n",
                    )
                trial(
                    "Tree32",
                    tag,
                    mode,
                    "".join(f"import Branch{k}\n" for k in range(4))
                    + options
                    + "#quick_group proofTree32 via9x 0 4\n",
                )
    trial(
        "Agree",
        0,
        "check",
        """import Direct32
import Named32
import Tree32
open Lean Elab Command
run_cmd do
  liftCoreM do
    let eq := (← getConstInfo (Name.mkSimple "proofDirect32")).type
    unless eq.getAppArgs[1]!.rawNatLit? == some 31457280 do throwError "wrong length"
    for mode in ["Named32","Tree32"] do
      let th := mkConst (Name.mkSimple ("proof" ++ mode))
      addDecl (.thmDecl { name := Name.mkSimple ("agree" ++ mode), levelParams := [], type := eq, value := th })
#print axioms agreeNamed32
#print axioms agreeTree32
""",
    )


controls()
if "--controls" not in sys.argv:
    compare()
