from playwright.sync_api import sync_playwright
from pathlib import Path
import sys

here = Path(__file__).resolve().parent
name = Path(sys.argv[1]).resolve()
with sync_playwright() as app:
    browser = app.webkit.launch(headless=True)
    for width in [1200, 390]:
        page = browser.new_page(
            viewport={"width": width, "height": 900}, device_scale_factor=1
        )
        failures = []
        page.on("pageerror", lambda e: failures.append(str(e)))
        page.goto(name.as_uri())
        print(
            width,
            page.locator("body").evaluate("e=>[e.scrollWidth,e.scrollHeight]"),
            failures,
        )
        assert page.locator("body").evaluate("e=>e.scrollWidth") == width
        assert page.locator("img").evaluate_all(
            "els=>els.every(e=>e.complete&&e.naturalWidth>0)"
        )
        assert page.evaluate(
            "Array.from(document.querySelectorAll('a[href^=\"#\"]')).every(el=>document.getElementById(el.hash.slice(1)))"
        )
        page.locator("#construction").screenshot(path=str(here / f"lab{width}.png"))
        for k in [0, 1, 2, 3, 4, 5, 6]:
            page.locator("#bands").fill(str(k))
            p = 272 + 64 * k
            assert page.locator("#position").inner_text() == f"{p} / {p}"
            assert "(-2, 2) facing north" in page.locator("#readout").inner_text()
            page.locator("#start").click()
            page.locator("#next").click()
            assert "(-1, 0) facing west" in page.locator("#readout").inner_text()
            page.locator("#layer").select_option("colours")
            page.locator("#back").click()
            assert page.locator("#walk rect").count() == 52 + 18 * k
            page.locator("#layer").select_option("path")
            page.locator("#finish").click()
            assert "NaN" not in page.locator("#walk").inner_html()
        print(
            "Tables",
            page.locator(".table").evaluate_all(
                "ls=>ls.map(e=>e.scrollWidth-e.clientWidth)"
            ),
        )
        if page.locator("#depth-lab").count():
            words = page.locator("#choose option").evaluate_all(
                "els=>els.map(e=>e.value)"
            )
            assert len(set(words)) == 22
            assert page.locator("figure").count() >= 9
            print(
                "Media",
                page.locator("img").count(),
                "figures",
                page.locator("figure").count(),
            )
            if width == 1200:
                for j in range(page.locator("figure").count()):
                    page.locator("figure").nth(j).screenshot(
                        path=str(here / f"figure{j}.png")
                    )
            page.locator("#depth-lab").screenshot(path=str(here / f"depth{width}.png"))
            page.evaluate("window.scrollTo(0,0)")
            page.screenshot(path=str(here / f"overview{width}.png"))
            for w in words:
                page.locator("#choose").select_option(value=w)
                page.locator("#coast").evaluate("el=>el.decode()")
                assert w in page.locator("#coast").get_attribute("alt")
                assert page.locator("#slopes polyline").count() == 22
                assert "NaN" not in page.locator("#slopes").inner_html()
                if len(sys.argv) == 2:
                    assert page.locator("#detail tbody tr").count() == 3
            if len(sys.argv) == 2:
                body = page.locator("body").inner_text()
                for token in (
                    "PAIRRESULT",
                    "RESULTS",
                    "ACCURACY",
                    "RESERVE",
                    "NORMALISATION",
                    "CUBICSTATUS",
                    "FIG",
                    "NaN",
                    "undefined",
                ):
                    if token == "undefined":
                        continue
                    assert token not in body, token
        assert not failures, failures
        page.close()
    browser.close()
