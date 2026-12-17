# Five low lengths in the single-right classification

For each n ≥ 7, take n − 2 left turns, then a right, then a left. Begin at the origin facing north on a blank grid. The ordinary least period is 56n − 52. We want to know whether 65 is the first exception. The [length-nine result](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/nine) reduced that question to 31 lengths, with 571 cases for the full classification.

**Five complete blank-start proofs** passed independent kernel replay at lengths 61, 38, 55, 48 and 42. The [combined reduction](lean/TurmiteLean/Highways/SingleRight/After61x38x55x48x42.lean) leaves **26 low lengths and 566 overall**. The universal first-exception question remains open. The [axiom report](evidence/AuditAfter61x38x55x48x42.log) lists only standard Lean axioms.

[Verified chain lengths and costs](evidence/checked.csv) · [Independent starts](evidence/literal.csv) · [Proof logs](evidence/modules.zip) · [Memory of each split](../support/README.md)

## Why two checks are useful

The [independent physical verifier](tools/literal.cpp) followed all 31 literal starts one move at a time. Their ledger entrances required 250,815,745,315 moves in total. From each proposed entrance, the program checks one period, equality of old colours and freshness on the forward rays, and primitive outgoing steps. The [witnesses](evidence/paths) include the ordered turns, old colours, arrival flags, and earliest clocks for translation of the position, pose, reads and flags in that replay. Each tape independently reproduces the split lookback [calculation](../support/ledger.py). This evidence covers all 31 lengths. It is separate from the kernel proofs.

In the formal route a native [proposer](tools/finite.cpp) computes boundary grids. Those grids are untrusted inputs. Each [Lean statement](lean/TurmiteLean/Highways/SingleRight) checks a segment of up to 983,040 completed rights in blocks of up to 8,192. A group composes up to eight segments. [Transparent grid definitions](lean/TurmiteLean/Highways/SingleRight/Grouping.lean) keep the statement sizes small, and adjacent endpoints must still match by conversion. The join starts from blank. A separate entrance lemma checks the final grid and protected strip. The template theorem then supplies the translating tail and least period. A successful last segment and entrance in isolation would leave the path from blank unproved.

| Length | Segments replayed | Entrance move | Least period | Drift | Complete proof |
|---:|---:|---:|---:|---|---|
| 61 | 92 / 92 | 5,529,747,998 | 3,364 | (-2, 2) | [Yes](lean/TurmiteLean/Highways/SingleRight/Checked61.lean) |
| 38 | 99 / 99 | 3,687,285,588 | 2,076 | (2, -2) | [Yes](lean/TurmiteLean/Highways/SingleRight/Checked38.lean) |
| 55 | 101 / 101 | 5,462,533,722 | 3,028 | (-2, 2) | [Yes](lean/TurmiteLean/Highways/SingleRight/Checked55.lean) |
| 48 | 104 / 104 | 4,904,601,013 | 2,636 | (2, 2) | [Yes](lean/TurmiteLean/Highways/SingleRight/Checked48.lean) |
| 42 | 112 / 112 | 4,651,970,941 | 2,300 | (2, 2) | [Yes](lean/TurmiteLean/Highways/SingleRight/Checked42.lean) |

The entrance move is the phase used in the theorem. For n = 61 the earliest positional translation in the physical record is 5,529,569,193, earlier than the proof entrance 5,529,747,998. No earliest-onset theorem is claimed here.

## Cost and storage

The length-61 proof used 12,338.62 build and 10,997.87 replay CPU seconds, 6.48 core-hours together. This is 259.26 CPU seconds per million completed rights, compared with 234.89 for length nine. Its 3,866,512,240 object bytes and largest process resident set of 1.40 GB compare with 3,534,742,640 bytes and 1.39 GB for length nine. Both counts include grouping and entrance through the final join. They exclude the later classification reductions, the separate onset work and the input generator. The machine was shared.

The [inherited object check](evidence/parents.csv) matched all 1,878 linked modules and the common grouping tool counted together, totalling 108,622,705,416 bytes, against the previous two manifests. The archive includes the new statements, source generator, hashes, build and kernel replay logs. Rebuild the large objects and proposed grids locally. The [portable checker](tools/status.py) verifies the shipped evidence. It cannot replace a kernel rebuild.

Across all five proofs, 508 segments covered 496,550,784 completed rights. The primary builds and replays used 33.35 core-hours and retained 23.02 GB of new proof objects. The remaining 26 low lengths account for 8,141,545,344 rights. A simple projection at the observed pooled rate would require about 547 additional core-hours and 377 GB of additional objects. This estimate assumes similar grids and proof costs, a weak assumption for the dense cases. It does not include the imported history, extra input states or the subsequent reductions. No further low cases were started.

### Dense length-23 check

Length 23 alone needs 942,338,304 completed rights. We sampled 983,040 rights starting after 940,769,280, using exactly the [same populated grid](evidence/dense.sha256) as the earlier [8,192-block measurement](evidence/Sample23x957.0.json). The input generator reproduced that hash in fresh scratch. The two new local theorems passed build and kernel replay in isolation. They concern a segment only.

| Inner block | Build CPU seconds | Replay CPU seconds | Largest process, MB | Object bytes |
|---|---:|---:|---:|---:|
| 8,192, prior | 247.95 | 186.56 | 1,609 | 114,334,216 |
| 16,384 | 206.53 | 270.10 | 1,635 | 84,256,632 |
| 32,768 | 172.50 | 142.55 | 2,380 | 60,667,624 |

The largest block saved about 47% of retained bytes in this segment and raised peak memory. The samples are single observations under varying contention. Test that trade-off on several early, middle and late segments before changing the full queue. Retain the 8,192 setting as a comparison. Reported CPU seconds sum user and system time from each child. MB are decimal and include mapped memory.

## Reproduce

Use Python 3.11 or later, Lean 4.34.1 with matching Lake and leanchecker, and a C++17 compiler. The build monitor reads the macOS memory pressure level and counts the Darwin peak resident set in bytes. To use it on a different system, adapt those two measurements. Use a fresh working directory and set SINGLE to this directory by absolute path.

~~~sh
python3 -B "$SINGLE/tools/status.py"
bash "$SINGLE/tools/reproduce.sh" literal
~~~

The literal command repeats the entire 31-case physical replay. For Lean start with a disposable [parent checkout](https://github.com/lcww1/turmite-lean/tree/56b2de7639d43bfc49d7fc929bc225a9afd0a76f) and set NINE to [the prior evidence](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/nine). Run the prior installer and rebuild following its README. Skip the heavy parent rebuild only with verified identical dependencies. Prepare a separate fresh copy of the resulting project for each command below. Both expect a clean work directory. The dense experiments use the same declaration names, so run them as isolated modules.

~~~sh
bash "$SINGLE/tools/reproduce.sh" dense
bash "$SINGLE/tools/reproduce.sh" chain 61 38 55 48 42
~~~

For the first full case only, use `chain 61`. The driver rebuilds the named grids from the supplied ledger. It checks each completed case as a separate theorem and combines the initial sequence in the reductions. Allow well over 100 GiB for the imported history alone, plus room for the campaign and proposed inputs. A full cold rebuild is a substantial computation. All physical and formal results use the literal words and stated phases. No jobs for the rest of the low proof queue are launched by these commands.
