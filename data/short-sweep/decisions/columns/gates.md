# Six-phase gate prediction

The first two replays are still running. The 512-column traces and the first 2,999 intervals of projected counts have been inspected. Using only these for structure, extend the top piece to absorb the three virgin departures and move the lower join to 181 steps before each new record. In a third physical replay test every interval starting at x = 3,000,…,59,999 separately from the earlier 140,…,2,999. Use the exact columns and durations from the previous two walkers.

The predicted departure labels including virgin flags are those in output/gates.json. Select the row by (x−140) mod 6. Concatenate begin, floor((x−140)/2) copies of climb and top. End with bottom. The interior gap is the rest. The first departure of the interior should be (x−6, x−92) south. The first departure of bottom should be (x−10, 16−x) south. Every departure in the interior should lie in u ≤ x−4, 17−x ≤ v ≤ x−92 and revisit an old site. Score positions, confinement, fresh count and both fixed sequences separately.

This refinement is a local lock before the full monitor run. The observed controls on the pilot are exploratory. No assertion of independent holdout applies to the short interval.
