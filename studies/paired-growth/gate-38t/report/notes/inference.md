# What the observations can identify

Liam Welsh (lcww1) · 26 December 2026 · RLLLLRRRRR

## The question

At time t the ant is poised to read after t completed moves. It turns according to the current digit, increments that digit modulo ten, and moves. The headings 0,1,2,3 are north, east, south, west. A frozen circuit repeatedly follows the turn map without updating the board. At a reachable home (0,0,N) the next physical trip follows that circuit until the next return. A frozen circuit computed partway through the trip may change several times before the next departure.

The [earlier finite calculation](../examples/windows.md) started at a home at 34 trillion moves. For that calculation, sites read in the interval are editable, and the other digits stay fixed. The evidence concerns the itinerary. Read colours are withheld. The question is which targets were in the frozen home circuit on the 348-move trip starting at 35,581,028,190,820. By 37 trillion only six states were disputed, with offsets 169, 172, 173, 177, 180 and 181. The two timing sites at (43,1) and (43,−2) had already fixed the presence of a connection at all six.

The remaining upper and lower gates are (45,1) and (45,−2). Both left gives W = (−45,46,W). Both right gives C = (44,0,S). Opposite turns give both. Each gate had two right departures between the 34 and 37 trillion checkpoints. Thus each site's possible 34-trillion digits are 5 through 9. After two writes they become 7, 8, 9, 0 and 1. Only the last turns left. The 25 ordered pairs give three distinct histories. Reflection of a reachable home requires equal digits at these two sites. This leaves five pairs and two histories. Necessary conditions do not give evidence for a second trajectory from a fixed blank start and clock.

## A one-turn certificate

Number the pre-cut visits at one gate backwards, starting with 1 for its last departure before 34 trillion. Let d be its digit at the cut. Its turn at depth k uses (d−k) mod 10. The four right-turn observations below are scored individually. They imply nested sets.

| Depth | Upper read clock | Lower read clock | Possible d after this one right turn |
|---|---:|---:|---|
| 1 | 32,738,252,715,066 | 32,738,252,715,865 | 6, 7, 8, 9 |
| 2 | 32,738,252,713,914 | 32,738,252,714,705 | 7, 8, 9 |
| 3 | 31,797,232,741,026 | 31,797,232,741,033 | 8, 9 |
| 4 | 31,797,232,740,538 | 31,797,232,740,545 | 9 |

The four pre-departure counts are 35, 36, 37 and 38 in chronological order. The 34-trillion count is 39. This checks that the turn at depth four has the claimed index. Giving a clock alone without its index would not justify this test. With reflection, either depth-four observation fixes both gates. Without reflection the two gates are tested separately. The depth-four right test and the later left test select exactly the same subset of the five digits. See [Back38](../lean/Back38.lean), [recorded visits](../data/prior38.csv) and [the replay](../examples/resolve38.py).

The three nearer right turns together leave 8 and 9. For a control with 8, the fourth prior digit is 4 in place of 5. In reverse the outgoing pose specifies the previous cell. An opposite incoming heading compensates the wrong turn at that cell. The preceding position differs at 31,797,232,740,537 for the upper gate, (45,2) versus (45,0), and 31,797,232,740,544 for the lower, (44,−2) versus (46,−2). This is sharp for these local turn comparisons. It is not a lower bound for every possible observation elsewhere.

## The prospective test

The extension to 38 trillion tested the gates without using the older turns. Starting from the earlier three histories, the first **position** to exclude both-right was (46,1) at 37,036,964,576,711. Mixed turns still fit. At 37,036,964,576,718 the measured (45,−3) excluded the remaining mixed case. With symmetry the first position suffices. Neither test needs the 38-trillion endpoint or read colours to determine the turn.

[Read forecasts](../forecasts/reads38.jsonl) include the gate trip as a 388-move excursion at rank 2,707,734,539 after the 37-trillion home, with ranks starting at one. Each forecast is recorded before requesting a physical log sample. [Timing records](../data/readtiming38.csv) compare its clock to the latest checkpoint and latest logged departure in the sample. A log can trail the processor. Timing evidence and agreement of the recorded values are separate checks.

## Further checks using exact visit totals

The [traffic test](traffic.md) withholds those prior turns. It asks whether proposed count ledgers of a particular size pass necessary conditions for a real earlier walk. Exclusions apply to those edited ledgers. They cannot eliminate every possible C assignment in the unrestricted model. The one-turn argument applies to the whole five-digit domain once the extra observation is supplied.
