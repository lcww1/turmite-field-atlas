"""Assemble the offline report from the sibling study folders."""

from make import here, book, inline, rows, get, render
from square import pictures
from depth import make
from pathlib import Path


def figure(file, alt, caption):
    return f'<figure><div class="scroll" tabindex="0" role="group" aria-label="{alt}"><img src="{inline(book / file)}" alt="{alt}"></div><figcaption>{caption}</figcaption></figure>'


def report():
    parts = [
        get(s + ".md")
        for s in [
            "intro",
            "squares",
            "entry",
            "highway",
            "census",
            "forecasts",
            "closing",
        ]
    ]
    text = (
        "\n\n".join(parts)
        .replace("SQUAREFIG", pictures())
        .replace("DEPTHLAB", get("depth.html"))
    )
    text = text.replace(
        "DRAWINGFIG",
        figure(
            "entry/examples/two-drawings.png",
            "The two period-272 drawings and the final 22 turns of a close competitor",
            "Across both windows, the 39 exits with period 272 give 15 turn orders on two drawings. Each drawing has 81 edges per diagonal repeat. They share 78 at the best alignment.",
        ),
    )
    text = text.replace(
        "LONGFIG",
        figure(
            "entry/long-period/route-197076.png",
            "Path, drift and visits on the 197,076-turn highway",
            "Each period advances 192 diagonal units despite a much larger excursion. It adds 25,632 distinct sites. The full ordered route and the repeated edge drawing have different periods.",
        ),
    )
    text = text.replace(
        "CENSUSFIG",
        figure(
            "census/derived/phase-map.svg",
            "Slow, growing and highway phases of ten primitive words",
            "Each column changes the uniform starting colour. Read across a row to compare phases of the same cyclic rule.",
        ),
    )
    text = text.replace(
        "CROSSINGFIG",
        figure(
            "census/derived/persistence.svg",
            "Completed crossings by walk, before and after the forecast cutoff",
            "Marks represent successive eligible sides, so spacing counts arrivals and hides the intervening waits. A missing later arrival supplies no forecast comparison.",
        ),
    )
    text = text.replace(
        "BURSTFIG",
        figure(
            "census/followup/burst.svg",
            "The gap-three burst and the break in its regular timing",
            "The burst covers most of the measured expansion in the 10 to 100 billion window. Adjacent comparisons overlap.",
        ),
    )
    text = text.replace(
        "DETOURFIG",
        figure(
            "census/followup/detour.svg",
            "The extra eight moves around one cell",
            "A change at one site can explain a local departure from a pattern. Its repair on a copy of the board does not imply a permanent square.",
        ),
    )
    items = [
        ("squares", "Squares"),
        ("entry", "Entry test"),
        ("family", "Highway proof"),
        ("census", "Slow growth"),
        ("forecast", "Eight trillion"),
        ("limits", "Next tests"),
    ]
    nav = "".join(f'<a href="#{k}">{s}</a>' for k, s in items)
    render(
        text,
        nav,
        "When a turmite settles into a pattern",
        "Four studies of the short-rule sweep, from exact blank-start proofs to forecasts checked over eight trillion moves.",
        here / "Turmite-sweep-findings.html",
    )


if __name__ == "__main__":
    make(book / "depth/analysis/tables/endpoint.csv")
    report()
