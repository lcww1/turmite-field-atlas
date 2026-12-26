# One column further west

The earlier [two visits](../examples/strip40.py) say what happens **if** the ant enters (46,11) heading east twice with the specified colours available. The first passage turns south and returns west. The next one reaches (48,13) heading east four moves later. The statement alone supplies neither entry.

At 40 trillion the proposed first pose belongs to a four-pose circuit on the frozen board. Its poses (46,11,E), (46,10,S), (45,10,W) and (45,11,N) read 0, 9, 8 and 7. Each turns right. Home is outside this circuit. A route in from home requires a turn change on the circuit.

## Supply from column 45

In [approach41.py](../examples/approach41.py) each imposed arrival starts at column 45 heading east. Steps inside columns 45–47 read and update the actual colours. A passage ends on returning west to column 44 or reaching column 48 for the first time. The next arrival uses the resulting board. We assume the western excursion has no other effect on the strip.

The first test tried all sequences of up to six entries on even rows 8–18, stopping at the first success. Four arrivals at row 8 alone or row 10 alone reach (48,9,E). Repeating row 10 reaches column 48 by a different route after the first of the proposed row-11 entries.

Only six consecutive arrivals at row 12 supplied both row-11 entries and reached (48,13,E) first in this test. The first four passes read 57, 68, 79 and 80. That last 0 changes (45,11) from a right turn to a left turn. The fifth reads 910982 and the sixth 031610. At (45,11) the ant reads 1, then 2 on the way back, then 3.

## What the physical entries changed

Two arrivals at (45,6,E) at 40,199,405,701,741 and 40,199,779,393,157 read 6 and 7. Both left at (44,5,W) in two moves. A wider test over all even rows from 0 to 18 includes this approach. From the initial field, four arrivals at row 4, 8 or 10 alone are the shortest successes. After both measured visits, row 6 joins that list. The row-12 route remains the only way to use both row-11 entries for the first hit at (48,13,E) within six arrivals in the wider test.

The [row-6 prediction](../forecasts/row6.txt) was recorded after 40.24 trillion. With no interfering writes, three further arrivals at row 6 still exit west, reading 88, 99 and 00. The fourth reads 1830318902 and reaches (48,9,E) in ten moves. These conditional statements concern only the tested entry sets. They give no date for an arrival.
