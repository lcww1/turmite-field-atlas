"""Extract individual home boards with the validated historical replay helper."""

from pathlib import Path
from hashlib import sha256
import subprocess
import translated
from observe import need


def fetch(job):
    (t, d, times) = job
    arg = f"{t}\n".encode() + d + "".join(f"{u}\n" for u in times).encode()
    cache = translated.FOLDER / (
        "pre-" + sha256(Path("report/code/before.cpp").read_bytes() + arg).hexdigest()
    )
    if not cache.exists():
        cache.write_bytes(
            subprocess.check_output(["nice", "-n", "18", "work/before"], input=arg)
        )
    res = cache.read_bytes()
    need(len(res) == 20072 * len(times))
    return {u: res[i * 20072 : (i + 1) * 20072] for i, u in enumerate(times)}
