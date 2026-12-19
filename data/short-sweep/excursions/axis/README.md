# A tail cannot stay in six consecutive rows

For each of the nine words in [strip.csv](strip.csv), and every literal power, any single ant on a finite seed has arbitrarily late pairs of positions separated by at least six units in y. The same holds in x. The two pairs can differ. This includes nonperiodic walks. It bounds transverse spread and does not imply unbounded spread.

Suppose the ant eventually stays in the rows 0 through 5 after a vertical shift. By [escape from finite sets](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/Memory/NoTrap.lean), it travels arbitrarily far in some horizontal direction. Rotate by 180° if necessary. Choose a vertical cut beyond all earlier visits and initial paint. At any site reached by a horizontal step the checkerboard parity is fixed, because both move axis and parity alternate. Choose the cut one column farther out if needed so every arriving east step lands on an odd row. Set its arrival column to x = 0.

Start with a zero board on x ≥ 0. Try every arrival height 1, 3 and 5 from the west. Follow the exact rule until it either leaves the strip, contradicting the hypothesis, or leaves to the west. In the latter case retain **all** colours on the far side and try every arrival again. Removing trailing zeroes is just a unique finite representation of an eventually zero tape. The neglected exterior places no extra constraint on the search. No excursion reached the space, time or memory guard. From every reachable board each choice returned or violated the strip. The maximum x attained is finite, contradicting the choice of direction.

The [C++17 checker](strip.cpp) stores complete keys. Each receipt row gives the word, distinct boards including blank, west exits, greatest depth and longest segment in moves through exit or violation. This is an external exhaustive computation. The same argument applies to columns by a quarter turn.

```sh
c++ -std=c++17 -O3 strip.cpp -o /tmp/turmite-strip
while IFS=, read -r word rest
do
  /tmp/turmite-strip "$word"
done < strip.csv | diff -u strip.csv -
```
