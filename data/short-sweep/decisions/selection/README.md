# Which highway will the blank grid select?

A rule can support many different repeating routes when the starting paint is chosen for the purpose. Two different questions follow. Can a construction reproduce the route once we observe it? Can we name the route before the walk settles? Here the construction did well and the early predictions did poorly.

[Explore the interventions](choice.html) · [Frozen protocol](plans/protocol.md) · [Every blank start](analysis/starts.csv) · [Every order](analysis/orders.csv) · [Forecast scores](analysis/scores.csv)

## The test

A 21-letter word lists the turn at each old colour, starting at zero. Every departure increments the colour modulo 21, turns the head and takes one step. Each unedited trial starts at the origin, facing north on an all-zero lattice. An order is the cyclic string of turns in a least period. We permit cyclic shifts of the order only. We keep handedness, forward time, the literal rule phase and the observed drift.

The [training sample](inputs/orders.csv) contained 44 different orders among 130 certified outcomes at lengths 19 and 20. We chose 304 primitive words starting with LLRLRRLLL. Of these, 64 shared the training prefix through letter 13. The other 15 prefix families contributed 16 each. We screened tracked names and selected text formats in three project repositories for earlier cycles and their mirrors. This [exclusion list](plans/exclude.csv) is limited by the files searched. The directed sample cannot estimate prevalence across all rules.

The [design](plans/initial.sha256) and [individual forecasts](plans/locked.sha256) were fixed locally before the long runs. Timestamps document sequence on this machine. They provide no external priority guarantee. The primary clock was 4,096 moves. For scoring, the first time from which the position translates forever had to be more than 1,024 moves later. Three highways had already begun. No case fell in the short lead interval.

| Eligible highways | Count | Frequency first | Local first | Frequency top three | Local top three |
|---|---:|---:|---:|---:|---:|
| Familiar, 4,096 | 56 | 19 | 19 | 30 | 30 |
| Transfer, 4,096 | 206 | 57 | 56 | 86 | 74 |
| Combined, 4,096 | 262 | 76 | 75 | 116 | 104 |
| Combined, 65,536 | 200 | 64 | 64 | 93 | 86 |

Frequency selects the most common eligible training order. The local model combines training frequency, the candidate's eventual lookback and paint requirement with up to 64 observed turns and up to 64 projected using only a 17 by 17 patch. The [paired comparison](analysis/paired.csv) finds no unique first-choice win and one loss for the local model at 4,096. At that clock 82 eligible walks had orders outside the inventory. Counting each distinct order equally gives only 1.14% first-choice accuracy for frequency and 1.12% for the local score. Even **given the actual period and K**, among 104 eligible comparisons with alternatives, ranking by shorter lag made 39 first-choice hits against 51 by frequency. [Conditional ranks](analysis/conditional.csv) use information unavailable at forecast time.

## What the construction actually explains

Divide the departures in one period into classes differing by an integer multiple of the full drift. Let K be the maximum number of departures in such a class. On a sufficiently remote copy each class begins at zero. Its ordered reads are successive colours. This gives both [the exact eventual lookback](../memory/README.md) and a way to check transfer to finite paint.

The scanner found **265 highways**. Each has an independent stepwise replay from blank through the witness clock. The verifier checks a whole period, the drift, the old colour and ever-departed flag on the relevant forward rays, then excludes proper divisor periods of the outgoing steps. A candidate based on local repeats alone gets no credit. A positive may be verified on the same clock that triggered a guard. The 39 other records include two guard stops and 37 stops at four billion moves. The [subsequent schedule checks](../guards/README.md) settle 37 of those 39, including both guards. [Further edge tests](../edges/README.md) address the two remaining cases.

The [unchanged construction](graph/routes.py) matches 259 of the 265 highways and 82 of 88 distinct orders. Among those matches, **77 starts give 63 distinct orders absent from the training inventory**. All 259 matches have K = 9. The six misses have K = 10, 13, 13, 14, 14 and 17. Each match uses the ordered turn and read tapes and checks a prepared realisation. These are recognition results and do not enter the forecast tally.

## The last effective suffix change

The [separate protocol](plans/edits.md) was set after the rankings had been frozen and some results were known. For each of the 265 highways, find the first clock t after which every departure, starting at t, has old colour below K. The finite prelude and infinite certificate determine t exactly. From t onward, changing any subset of letters at indices K or higher cannot affect any future step. The original and changed walks keep meeting the same colour on identical boards, so the assertion follows by induction.

One move earlier, at t − 1, permanently reverse the single letter read there. Preserve the actual board and the incoming head. This forces an immediate difference in direction. It need not change which highway is selected. The lock clock t precedes the first positional translation in 255 cases, equals it in three and follows it in seven. The median lead is 442 moves. A positional onset can precede stabilisation of old colours.

| Follow-up | Different order | Same order | Expanding | Open at this stage |
|---|---:|---:|---:|---:|
| Prespecified through 1,048,576 additional moves | 60 | 161 | 0 | 44 |
| Extended search including boundary checks through 67,108,864 moves | 95 | 164 | 0 | 6 |
| With [independent schedule evidence](../forks/README.md) | 95 | 164 | 5 | 1 |

Seven of the 164 retained orders have a different displacement. Three of the 95 changed orders kept the same least period. The cyclic comparison deliberately ignores absolute orientation. [All edited outcomes](analysis/edited-outcomes.csv) are interventions on existing boards, separate from the blank-start panel. We used the original outcome to locate the intervention. It cannot serve as an advance predictor.

For the last six, [the late scan](code/late.cpp) probes every 16,777,216 moves beyond the earlier boundary to the last multiple below four billion additional moves, subject to the coordinate guard. During this exploratory scan we introduced two negative filters for common false alarms. [The first enumeration](code/axial.cpp) excludes periods 4 and 20 with axial drift of length two for any turn word. [The second](code/tiny.cpp) excludes every even period through 20 for the unchanged nine-turn prefix and 21 colours. Odd periods cannot restore the heading. We exhaust primitive headings and reject inconsistent class histories. [First](analysis/axial-adoption.utc) and [second](analysis/tiny-adoption.utc) adoption records document when the shortcuts began. Code 43 there means a failed necessary test. A separate [batch replay](../forks/source/batch.cpp) checks the physical reason for every rejection without either shortcut. All highway claims require the full scalar verifier.

## Reproduction

Use Python 3.11 or later, NumPy, assertions enabled, shasum, C++17, zlib and zstd. Work in a fresh copy of this directory with the neighbouring folders in place. The first group uses the shipped logs. Repeating the final line also builds the standalone viewer.

~~~sh
for key in initial locked edits
do
  shasum -a 256 -c plans/$key.sha256
done
for tool in score intervention extend boundary late view compare
do
  python3 -B code/$tool.py
done
~~~

To reconstruct the panel and score tables from the supplied exclusions and inventory, rerun the following in a disposable copy before rescoring.

~~~sh
python3 -B code/choose.py
python3 -B code/forecast.py
shasum -a 256 -c plans/initial.sha256
shasum -a 256 -c plans/locked.sha256
~~~

Full physical reruns require considerably more time and memory. In a fresh copy move the supplied records aside, since the driver resumes completed records. Adjust the zstd include and library paths for the local compiler. The edit drivers with `--run` replay the proposal and check existing witnesses for agreement. The optional late filter never accepts a positive.

~~~sh
mv records reference
mkdir -p records work/longer
c++ -O3 -std=c++17 -I/opt/homebrew/include code/longer_trial.cpp -L/opt/homebrew/lib -lzstd -lz -o work/trial
c++ -O3 -std=c++17 code/longer_certificate.cpp -o work/cert
python3 -B code/run.py 2
diff -r reference records
python3 -B code/score.py
for unit in fork fork_verify continue boundary late
do
  c++ -O3 -std=c++17 code/$unit.cpp -o work/$unit
done
for tool in intervention extend boundary
do
  python3 -B code/$tool.py --run
done
python3 -B code/compile_tiny.py
mv work/screen work/fork_verify
python3 -B code/late.py --run
~~~

A `.proof` has five lines. The header records the word, witness clock, period, drift, area, head and bounding box. Line two records onset clocks for position, pose, reads and freshness, followed by the number of ray comparisons. The remaining lines are turns, old colours and discovery flags. Each discovery flag refers to the arrival after its corresponding turn. See the [verifier](code/longer_certificate.cpp) for the exact checks.
