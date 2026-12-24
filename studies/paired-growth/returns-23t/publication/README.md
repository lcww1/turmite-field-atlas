# Twelve consecutive long returns in RLLLLRRRRR

**Liam Welsh (lcww1) · 24 December 2026 · review draft**

[Four-page paper](TwelveTrips.pdf) · [Editable text](TwelveTrips.md) · [Main Lean result](lean/TwoCells.lean) · [Sharpness](lean/Sharp.lean) · [Direct reproduction](first.cpp)

From any home reachable from the blank board, at most twelve consecutive first returns take more than four moves each. After twelve, at least two clockwise four-move trips follow. Twelve is attained. The first such run starts at **388,970,720** completed moves and ends at **388,971,120**. It is followed by six clockwise squares. The minimum of two in the universal statement is a lower bound. Its own sharpness remains open here.

## Reproduce the result

Work from the directory containing this file. All checks are offline given the named tools. They require no research checkout, remote machine or simulation database. The archive includes no executables.

| Check | Command | Evidence |
|---|---|---|
| Fast replay, Python 3.10+ | `python3 -B verify.py` | Rebuild all 100 pairs and potentials, check all allowed inequalities, replay four boards |
| Independent search from blank, C++17 | `c++ -O3 -std=c++17 first.cpp -o first && ./first` | Read all physical moves up to the first success, compare with [first.txt](first.txt) |
| Universal proof, Lean 4.35.0 | `sh check.sh` | Includes the two squares and the frequency bound. See [proof.log](proof.log) |
| Also prove attainment | `sh check.sh --witness` | Recompute the blank prefix in Lean. This takes several minutes. See [witness.log](witness.log) |

For a byte comparison, give `./first` a new output file and compare it with the included snapshot. The snapshot time is used only for the optional write.

```sh
./first snapshot.bin > found.txt
cmp first.txt found.txt
cmp examples/388970720.bin snapshot.bin
```

The Lean scripts use the standard toolchain with `lean` and `leanchecker` on PATH. Build products default to `build/`. Set BUILD_DIR to an absolute scratch directory to keep the sources unchanged.

## Proof boundaries

- [West](lean/West.lean) fixes a physical move on an unbounded board. [Paint](lean/Paint.lean) defines `Reach` from the blank board. [Excursion](lean/Excursion.lean) defines a first-return prefix with the most recent departure first. [Axis](lean/Axis.lean) proves reflection at home. [PairMoves](lean/PairMoves.lean) bounds visits at the two cells.
- [PairBounds](lean/PairBounds.lean) checks a finite certificate with the kernel. [TwoCells](lean/TwoCells.lean) proves `limit` and `afterTwelve`. [PairRate](lean/PairRate.lean) proves the bound on the number of long trips among any completed trips. These results use no external solver, native evaluation axiom, timing hypothesis, finite grid assumption or supplied board.
- [ReplayLogic](lean/ReplayLogic.lean) proves that acceptance of the separate array calculation gives twelve long physical trips ending at the specified time. The array is checked at every departure. [Attain](lean/Attain.lean) uses `native_decide` for the one finite computation. That extra trust in Lean’s evaluator applies only to attainment. [Sharp](lean/Sharp.lean) combines both statements. The direct scan supplies the first start time. The existential Lean theorem states the end time and attainment.
- The Python script obtains age by longest incoming active path, budget by longest outgoing active path and credit by iteration from zero until the local inequalities hold. A 24-edge cycle in the enlarged graph shows that the coefficient 5/6 cannot be improved using these transition restrictions alone. Realisability of this cycle has not been established.

## Snapshot format

Each file under [examples](examples/) has one byte per digit, x increasing from −55 to 76 and y increasing from −76 to 75, one row at a time. Each starts at (0,0,N) after the number of physical moves in its filename. Outside this rectangle the replay rejects any read. [Three later examples](examples/later.csv) are measured starts from the 21–22 trillion interval. Their rank counts trips from the reference home at 20,999,999,999,996. Only the first example requires a blank-prefix replay for this paper. All four short replays preserve writes between trips.

## Credits

The contour and symmetry method is due to David Gale, James Propp, Scott Sutherland and Serge Troubetzkoy, [Further travels with my ant](https://arxiv.org/abs/math/9501233). Tim McNamara’s [turmite research and census](https://github.com/timClicks/turmite-autoresearch) prompted this investigation. This note makes no claim of priority over all prior literature.

The editable text and PDF can be regenerated with `python3 typeset.py` using ReportLab and Georgia, Arial and Courier New installed locally. The script accepts a FONTS directory. Font files are not distributed separately.
