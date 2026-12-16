"""Supplementary guard replay, separate from the comparison protocol.

Build work/longer_certificate with build.sh before running. All records use
the exact initial phase and orientation. Each wider run stops explicitly
at the earlier guard clock for a join comparison.
"""

from pathlib import Path
import csv
import subprocess as sp

if not __debug__:
    raise RuntimeError("Enable assertions")

for p in Path("inputs").glob("*.proof"):
    restored = sp.check_output(
        ["work/longer_certificate", *p.read_text().splitlines()[0].split()[:5]]
    )
    assert restored == p.read_bytes()
    print("Earlier scalar proof byte-identical", p.stem)

for p in Path("source").glob("*"):
    txt = p.read_text().replace("using G=Grid<16>", "using G=Grid<17>")
    if p.name == "longer_trial.cpp":
        txt = txt.replace("argc==2", "argc==3").replace("31744", "64512")
        txt = txt.replace(
            "I q=t-g.t;",
            """I join=stoll(argv[2]);
        if(g.t<join&&t>join){
            I step=join-g.t;
            require(advance_group<1>(gs,step)==step,"join");
            cout<<"read ";g.print(cout);
        }
        I q=t-g.t;""",
        )
    (Path("work") / p.name).write_text(txt)

sp.run(
    "clang++ -std=c++17 -O3 -mcpu=native -I/opt/homebrew/include work/longer_trial.cpp -L/opt/homebrew/lib -lzstd -lz -o work/longer_wide".split(),
    check=True,
)
for r in csv.DictReader(Path("fresh.csv").open()):
    if r["status"] != "guard":
        continue
    w = r["rule"]
    earlier = Path("tests", w + ".log").read_text().splitlines()
    done = sp.check_output(["work/longer_wide", w, r["step"]], text=True).splitlines()
    assert done[0] == earlier[-2]
    raw = Path("work/longer", w + ".log").read_text().splitlines()
    assert raw[: len(earlier) - 2] == earlier[:-2]
    assert raw[-1].startswith("test 4000000000 ") and raw[-1].endswith("0 none")
    assert int(raw[-1].split()[2]) > 2097152
    raw.insert(len(earlier) - 2, done[0])
    Path("tests", w + ".wide").write_text("\n".join(raw) + "\n")
    print(w, "joined", r["step"], raw[-2], raw[-1])
