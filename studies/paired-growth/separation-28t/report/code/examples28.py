from local4 import *
import csv


def examples(folder):
    out = Path("report/examples")

    def store(name, d):
        (out / name).write_text(
            "".join(
                "".join(map(str, d[i : i + 132])) + "\n" for i in range(0, len(d), 132)
            )
        )

    coords = set()
    with (folder / "frozen.bin").open("rb") as f:
        while line := f.readline():
            r = json.loads(line)
            d = f.read(20064)
            if r["group"] == "main" and r["trial"] == 9:
                if r["stage"] == "O":
                    store("opening.txt", d)
                for p in poses(r):
                    coords.update(ix(*v[:2]) for v in chain.ring(d, p))
    with (out / "traffic.csv").open("w") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["index", "earlier_departures"])
        w.writerows((i, traffic[i]) for i in sorted(coords))
    j = next(
        n
        for n, r in enumerate(read(LOCK / "arc-history.csv"))
        if int(r["home"]) == 24580160526556
    )
    store(
        "silent.txt",
        (LOCK / "arc-history.bin").read_bytes()[j * 20064 : (j + 1) * 20064],
    )


if __name__ == "__main__":
    examples(Path("work/preview") if "--live" in sys.argv else P)
