# One cell changes which passage wins

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

Run `python3 contrast.py` from this folder. Python 3.9+ suffices, with no packages or network access. The script steps from a genuine saved separation board through the first change. It compares the natural board with one deliberate alteration. All clock values count moves already made.

* At home after 27,542,000,683,472 moves the east-facing example has separate P and Q circuits. Q has just changed from four poses to eight. On that trip, (4,13) turned from right to left, briefly joining Q to home. Two moves later (3,12) read 4 and became 5, cutting the connection.
* Replace the 5 by 9 on a copy. Both are odd and turn right. Every frozen path is identical at this point. The first two subsequent visits read 5 versus 9 and 6 versus 0. The ant makes exactly 84,845 identical moves before the third visit. At clock 27,542,000,768,317 it arrives facing east, reads 7 versus 1 and turns south versus north. The next positions are (3,11) and (3,13).
* The natural board reaches P alone after 38,828 further home trips. The altered board reaches Q alone after 6,213. This shows sensitivity to the stored digit. Reachability of the edited state from a blank start is unknown. It is excluded from all natural counts.

## Replay the physical examples

Run `python3 check.py 177 31` for two short replays, or `python3 check.py` for all four, including about 230 million physical steps in total. Each example in `cases.json` starts at a home with two newly separated circuits. The earlier two are the forecast errors that motivated the study. The later two are a primary success and a supplementary case where the first side to change lost despite the correct winner forecast. Numbers are trial indices within each search.

On the supplied boards each digit is the departure count modulo ten. The first row is y = −76, the first column x = −55 and y increases northwards. N, E, S, W have headings 0, 1, 2, 3. Start at (0,0,N). At every move turn left for 1 through 4 and right otherwise, increment the departure digit modulo ten, then move one unit. A trip ends on the next return to (0,0,N). The padded border is a hard error.

Let e point in the given orientation at A. The second cell B is A−e. P is the pose at A+e facing e and Q is at B facing e. P alone is +1, Q alone is −1. A circuit is the ordered sequence from one such pose with writes suppressed. The physical walk always writes. A changed turn away from both current circuits cannot alter either sequence. The checker retraces both whenever a turn on either changes. It compares complete sequences at each home and checks the actual passages and digit equality.

Each cuts record gives the pre-read clock, x, y, heading, digit, home membership before and after the write (P bit 1, Q bit 2), old P and Q lengths, then new P and Q lengths. Those intermediate connections do not determine the winner until they survive a home boundary.

The rule comes from [Tim McNamara's census](https://github.com/timClicks/turmite-autoresearch). The [28 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/separation-28t/) records the two earlier misses. These small replays establish the stated continuations from the supplied boards.
