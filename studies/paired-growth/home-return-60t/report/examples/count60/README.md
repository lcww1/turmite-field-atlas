# Counting repeat visits

Liam Welsh · RLLLLRRRRR · Follow-up to the four-move proof

Run `sh checkLean.sh` with Lean 4.34.1 and leanchecker on PATH. This archive includes Square60 and its dependencies.

In a longer trip a cell can occur in two different incoming directions. For the closing board take its digit at home, add the number of times that cell occurs on the original frozen trip, and reduce modulo ten. Count60.counted proves that identity by induction. Count60.nextMap turns the identity into the new exit map. Count60.consecutive proves that two nonempty simple frozen first-return certificates, first on the original field and then on the count-adjusted map, give the full ordered physical traces on a reachable initial home board. A pose on the second list is reached, and an absent pose is inaccessible on that frozen loop.

The theorem does not assume that the second route is longer or that it contains any particular marker. It does not predict changes during the first trip. The earlier Square60 specialization additionally explains which old segments survive and why the other segment fails. Repeated sites in the longer case need multiplicity. The count rule is ordinary modular bookkeeping. Its application to consecutive writing trips relies on the previously proved frozen-trip invariant.

This diagnostic was introduced after 55.78 trillion moves. Counts in the study are over selected saved home starts, not a census of all returns. Neither the simulation nor historical reachability of its individual boards is asserted as a Lean theorem.
