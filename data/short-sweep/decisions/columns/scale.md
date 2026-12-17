# Predicting two possible clocks across the next 6,000 columns

Only x through 60,000 is known. A new literal blank extension will test fresh intervals from x = 60,000 through 67,999. The main scoring range is the first 6,000 intervals. The last 2,000 probe the predicted break.

After exploring the recorded durations and counts, set b(k) = 90 + 3·2^k. Compare positions x = b(k) + j against b(k−1) + j, starting at j = 1. Let D = b(k) − b(k−1). At k = 14, D is 24,576.

1. Duration at x will equal the duration at x−D plus either 16D or 20D throughout the main range.
2. Right turns will increase by exactly 6D. The westward reach, x minus the minimum abscissa of the interval, will not change.
3. Choose one of the two clocks from past records only. Compute W = 3 times duration minus 8 times rights. Predict the larger increment if W at the reference column exceeds the nine-point median centred there by more than 6D. Score exact hits, compare to always taking the smaller increment, and record the confusion matrix. This classifier is approximate and was chosen after examining earlier scales.
4. Predict that the first two-choice clock failure on scale 14 has j between 0.35·49,152 and 0.37·49,152 inclusive. The two checks on rights and reach may break at different columns. Keep the main score even if the break prediction fails.

Also recheck the primary gain, geometry and time envelope and the two gate poses and interior confinement on all new columns. The input forecast contains all 8,000 rows. Reports split these at x = 66,000. A 60 billion move cap, 5 billion site cap, or absolute coordinate above 70,000 censors remaining records. Local timestamps only.
