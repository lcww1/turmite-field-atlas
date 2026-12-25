# Does pruning improve the ranking?

This additional comparison is exploratory. Keep the original three cell forecasts as scored. Use the same relaxed graph as in the second test. Remove impossible first visits and first switches, then take the first surviving choice on each original list. Compare these choices with the corresponding chain-only calls. Also test a switch ranking based on mean prior traffic over the whole path divided by the required number of passes, with row-major ties. Each complete pass charges every path member equally. Historical traffic need not have this property because the circuit itself can change.

Keep placements starting from the 30.50 trillion checkpoint onwards separate from earlier cases. Count only observed outcomes, never impute a missing switch. These pooled counts include repeated boards and overlapping windows. A case is one eligible placement at one observation stage. Any effect needs confirmation on later physical data.
