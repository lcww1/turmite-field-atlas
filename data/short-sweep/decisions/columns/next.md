# Scale 15 advance test

All previous observations stop at column 68,000. Freeze all 17,710 single-clock predictions in output/next.csv.gz before extending. Score the complete held-out set at x = 98,395,…,116,104 whenever reachable. Set D = 49,152 and j = x − 98,394. Let d be duration to the next first arrival, R the number of rights, and reach the greatest lag in column number.

- Primary prediction for every individual duration is 3d(x−D) − 2d(x−D−D/2).
- Alternatives are the two-clock set d(x−D) + 16D and d(x−D) + 20D, and predicting only its smaller member.
- Predict R(x) = R(x−D) + 6D and unchanged reach. Predict the gain and entry coordinates in each row as specified there.
- Score the previously noted gate poses, geometry, gain and 8…14 inequalities on the intervening extension independently. In particular predict the extra delay beyond y = −4 at x = 98,394 to be 12·2^15 + 16·15 − 40 = 393,416. Predict 290 moves of excess above the lower bound at x = 98,396.
- If extended much farther in a later independent study, test for a first break of the two-clock set in 0.37…0.40 times 98,304 in j. The present 17,710 tests do not reach this interval.

Any guard failure censors the rest. A low-memory implementation may discard old regions only with a mandatory access guard before every read. Do not extrapolate hits beyond the last checked column. These predictions reuse earlier data and their lock is a local sequencing record.
