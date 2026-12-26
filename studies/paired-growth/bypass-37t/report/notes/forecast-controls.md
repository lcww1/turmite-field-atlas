# Four cases to test on the western trip

25 December, after 36.45 trillion moves on the Ryzen. The model had already predicted the western trip and the two reads. This supplementary comparison is based on their prediction and the observed 36.45 trillion checkpoint. No four-arm result on the actual trip was available yet.

At 36 trillion consider independently changing both (45,2) and (45,−3) from 0 to 9, and both (46,2) and (46,−3) from 0 to 9. Both 9 and 0 turn right. Once read they leave 0 or 1 respectively. Check that each is read just once before the predicted western trip, that each path still agrees to the first visit to a changed turn, and that the 420-step prefix of the observed route is the same as at 36.45 trillion.

Relative to (43,1,S), trace the frozen circuit in each case. W denotes (−45,46,W).

| Suppressed switches | Upper gate | W | Lower gate | Second timing site |
|---|---:|---:|---:|---:|
| None | absent | 319 | absent | 839 |
| Column 45 | 4 | 323 | 843 | 847 |
| Column 46 | 12 | 323 | 835 | 847 |
| Both | 4 | 315 | 827 | 831 |

Run literal controls with writes as well. The edited fields are not known to be reachable. Record the first discrepancy if a literal control does not follow its own frozen prediction. The spatial comparison makes no independent claim for the clock at which the walker arrives.
