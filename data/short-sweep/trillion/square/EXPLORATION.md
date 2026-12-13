# Audit trail

The two proof inputs are the literal word LRRRRLLR and a blank start. The numerical discovery path is documented here for context. The main proof and exact clock query do not require the exploratory data.

The first runner stored each visited cell's colour independently of the Swift engine. It checked every SHELL or scheduled record and the final stop, using positions where recorded. Equality at the 139,044 distinct clocks covered area and dimensions. The 20,000-circuit probe started at 14,087,182,578, a reproducible checkpoint inside the expanding pattern. This time is neither an inferred onset nor the proof entrance. The first subsequent north extension was at 14,087,255,692.

We logged each extension of the bounding box, the head at crossings of x = 0 or y = 0 and the deepest penetration from the perimeter between extensions. The extra time per circuit was irregular at first. Numbering north extensions from one, the difference between consecutive north times, less 16 times the extension index, repeated after 19 circuits from index 2,149 through the rest of the trace. Choosing index 3,000 gives room after this transient. Repeating numbers suggested a test, and the proof requires the complete set of future read dependencies.

A trial with both insertion strips starting at zero failed. In one comparison the east-side cell (20,434, −1,361) initially had colour 1. Its image (20,453, −1,380) ended with colour 2. For each side we compared both tangential shifts, ±19, coupled to the outward normal shift. That exposed intervals where both directions were possible. The common x cut starting at 4,000 and y cut starting at −8,000 keep the displaced patterns with their own corners. No transformation of the ant's trajectory or rule phase is involved.

For the optional audit, run the following from a fresh workspace containing square/. The bundled compressed anchors replace the original log. To re-extract them with audit/anchors.py, put the historical log at inputs/LRRRRLLR.log. The raw log is omitted from this package. Its SHA-256 is 27420f947d1d10cb52a99029e440b4acaf8f55548e485277ae6d78f7d89937d0. The two diagnostics use a large demand-paged plane. They are unnecessary for checking the theorem.

~~~sh
mkdir -p work build
gzip -dc square/audit/anchors.txt.gz > work/anchors
c++ -O3 -std=c++17 square/audit/square.cpp -o build/square
./build/square < work/anchors
c++ -O3 -std=c++17 square/audit/circuits.cpp -o build/circuits
./build/circuits
python3 square/challenge.py
~~~

The checker for the written proof is self-contained. The supplied 64 KiB compressed rim is sufficient for a quick check. Regenerate it with entrance.cpp to verify the blank-start connection.
