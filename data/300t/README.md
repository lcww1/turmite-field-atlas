# The 300-trillion-move run

The observed rule is `LRLLRRLLLLLLRL`. [Read the illustrated field study](https://lcww1.github.io/turmite-field-atlas/studies/300t/).

The [full lattice image](field.png) is a lossless indexed PNG of the 300T field. Each pixel is one physical cell. Column zero is x = −533 and the first row is y = 527. Moving down one row reduces y by one. Palette index 0 marks an unvisited cell. Indices 1 through 14 represent visited cells holding symbols 0 through 13. This encoding keeps a visited cell that currently holds 0 distinguishable from a cell the ant has never reached. The [map record](field.json) gives bounds, palette, counts and SHA-256 digests for the original 300T map and summary.

The [eight discovery groups](discovery-groups.csv) are transcribed from the retained group records at 200T–300T. The columns named `first` and `last` give the clocks on arrival at the first and last new cells in each burst. A group starts after a gap of more than 1,000,000 moves since the previous new arrival. A winding of +1 denotes one net clockwise turn about (½, ½) for the path closed by its end-to-start chord. The eight group sizes sum to 30,228 new cells. Adding the 1,066,312 sites already visited at 200T gives the 1,096,540 visited pixels in the image.

The [paired coordinates](../westward-weave/shared-cells.csv) locate the two rows on the map. The [write ledger](../writing-the-weave/writes.csv) records each change between their discovery and the westward return.
