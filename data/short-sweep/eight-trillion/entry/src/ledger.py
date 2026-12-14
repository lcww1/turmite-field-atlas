"""Decode a full worker log. Streams one row for each completed forced failure."""

import gzip
import csv
import sys
from pathlib import Path


def integers(handle):
    carry = shift = 0
    while chunk := handle.read(1 << 20):
        for symbol in chunk:
            carry |= (symbol & 127) << shift
            if symbol < 128:
                yield carry
                carry = shift = 0
            else:
                shift += 7
                if shift >= 70:
                    raise ValueError("invalid integer in failure ledger")
    if shift:
        raise ValueError("unfinished integer in failure ledger")


def signed(v):
    return -(v // 2) - 1 if v & 1 else v // 2


def ledger(path):
    move = x = y = 0
    with gzip.open(path, "rb") as f:
        events = integers(f)
        for k, dt in enumerate(events, 1):
            assert dt > 0
            move += dt
            length = next(events)
            x += signed(next(events))
            y += signed(next(events))
            code = next(events)
            edits = next(events)
            h = (code >> 6) & 3
            c = code & 63
            phase = code >> 9
            mirror = (code >> 8) & 1
            assert (
                29 <= length < move
                and phase < 272
                and c < 35
                and bool(mirror) == (edits == 0)
            )
            yield dict(
                index=k,
                move=move,
                matched=length,
                east=x,
                north=y,
                heading=h,
                read=c,
                phase=phase,
                mirror=mirror,
                edits=-1 if mirror else edits,
            )


def main():
    output = csv.writer(sys.stdout, lineterminator="\n")
    for e in ledger(Path(sys.argv[1])):
        if e["index"] == 1:
            output.writerow(e.keys())
        output.writerow(e.values())


if __name__ == "__main__":
    main()
