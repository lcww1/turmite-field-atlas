import Edges2

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem mark9 : Marker wall9 seam3 .low b9822 9822 248 1504 36 := (next8.change seamCheck3)
theorem crossing9822 : Crossing wall9 seam3 .low b9822 b10422 600 154 :=
  Crossing.check wall9 seam3 .low b9822 b10422 600 154
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter9822 : Station seam3 Part.low.fromCorner b9822 9822 248 1504 36 := mark9.sight
theorem crossing10422 : Crossing wall9 seam3 .low b10422 b10495 73 17 :=
  Crossing.check wall9 seam3 .low b10422 b10495 73 17
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter10422 : Station seam3 Part.low.fromCorner b10422 10422 248 1658 36 := (mark9.sight.next crossing9822.sweep)
theorem crossing10495 : Crossing wall9 seam3 .vert b10495 b10543 48 12 :=
  Crossing.check wall9 seam3 .vert b10495 b10543 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter10495 : Station seam3 Part.vert.fromCorner b10495 10495 248 1675 36 := (mark9.sight.next (Sweep.join crossing9822.sweep crossing10422.sweep))
theorem crossing10543 : Crossing wall9 seam3 .high b10543 b11143 600 151 :=
  Crossing.check wall9 seam3 .high b10543 b11143 600 151
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter10543 : Station seam3 Part.high.fromCorner b10543 10543 296 1687 48 := (mark9.sight.next (Sweep.join crossing9822.sweep (Sweep.join crossing10422.sweep crossing10495.sweep)))
theorem crossing11143 : Crossing wall9 seam3 .high b11143 b11635 492 123 :=
  Crossing.check wall9 seam3 .high b11143 b11635 492 123
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter11143 : Station seam3 Part.high.fromCorner b11143 11143 296 1838 48 := (mark9.sight.next (Sweep.join (Sweep.join crossing9822.sweep crossing10422.sweep) (Sweep.join crossing10495.sweep crossing10543.sweep)))
theorem sweep9 : Sweep wall9 seam3 .low b9822 b11635
    1813 48 457 12 .high := (Sweep.join (Sweep.join crossing9822.sweep crossing10422.sweep) (Sweep.join crossing10495.sweep (Sweep.join crossing10543.sweep crossing11143.sweep)))
theorem next9 : Marker wall10 seam3 .high b11635 11635 296 1961 48 :=
  mark9.after sweep9 (by decide) (241) (215) (by decide +kernel) (by
    intro n
    simp only [wall9,wall10,add,Part.delta]
    omega)
theorem range9 (n i : Nat) (big : 4≤n)
    (lo : tick n 9822 248≤i) (hi : i<tick n 11635 296) :
    wall9.exactAt n i := mark9.boxInterval sweep9 big lo hi
theorem mark10 : Marker wall10 seam3 .high b11635 11635 296 1961 48 := next9
theorem crossing11635 : Crossing wall10 seam3 .high b11635 b12119 484 10 :=
  Crossing.check wall10 seam3 .high b11635 b12119 484 10
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter11635 : Station seam3 Part.high.fromCorner b11635 11635 296 1961 48 := mark10.sight
theorem crossing12119 : Crossing wall10 seam3 .down b12119 b12131 12 0 :=
  Crossing.check wall10 seam3 .down b12119 b12131 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter12119 : Station seam3 Part.down.fromCorner b12119 12119 296 1971 48 := (mark10.sight.next crossing11635.sweep)
theorem crossing12131 : Crossing wall10 seam3 .inner b12131 b12367 236 0 :=
  Crossing.check wall10 seam3 .inner b12131 b12367 236 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter12131 : Station seam3 Part.inner.fromCorner b12131 12131 308 1971 48 := (mark10.sight.next (Sweep.join crossing11635.sweep crossing12119.sweep))
theorem crossing12367 : Crossing wall10 seam3 .back b12367 b12379 12 0 :=
  Crossing.check wall10 seam3 .back b12367 b12379 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter12367 : Station seam3 Part.back.fromCorner b12367 12367 308 1971 48 := (mark10.sight.next (Sweep.join crossing11635.sweep (Sweep.join crossing12119.sweep crossing12131.sweep)))
theorem crossing12379 : Crossing wall10 seam3 .low b12379 b12683 304 0 :=
  Crossing.check wall10 seam3 .low b12379 b12683 304 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter12379 : Station seam3 Part.low.fromCorner b12379 12379 320 1971 48 := (mark10.sight.next (Sweep.join (Sweep.join crossing11635.sweep crossing12119.sweep) (Sweep.join crossing12131.sweep crossing12367.sweep)))
theorem sweep10 : Sweep wall10 seam3 .high b11635 b12683
    1048 24 10 0 .low := (Sweep.join (Sweep.join crossing11635.sweep crossing12119.sweep) (Sweep.join crossing12131.sweep (Sweep.join crossing12367.sweep crossing12379.sweep)))
theorem next10 : Marker wall11 seam3 .low b12683 12683 320 1971 48 :=
  mark10.after sweep10 (by decide) (203) (-243) (by decide +kernel) (by
    intro n
    simp only [wall10,wall11,add,Part.delta]
    omega)
theorem range10 (n i : Nat) (big : 4≤n)
    (lo : tick n 11635 296≤i) (hi : i<tick n 12683 320) :
    wall10.exactAt n i := mark10.boxInterval sweep10 big lo hi
theorem mark11 : Marker wall11 seam3 .low b12683 12683 320 1971 48 := next10
theorem crossing12683 : Crossing wall11 seam3 .low b12683 b12840 157 39 :=
  Crossing.check wall11 seam3 .low b12683 b12840 157 39
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter12683 : Station seam3 Part.low.fromCorner b12683 12683 320 1971 48 := mark11.sight
theorem sweep11 : Sweep wall11 seam3 .low b12683 b12840
    157 0 39 0 .low := crossing12683.sweep
theorem next11 : Marker wall12 seam3 .low b12840 12840 320 2010 48 :=
  mark11.after sweep11 (by decide) (242) (-243) (by decide +kernel) (by
    intro n
    simp only [wall11,wall12,add,Part.delta]
    omega)
theorem range11 (n i : Nat) (big : 4≤n)
    (lo : tick n 12683 320≤i) (hi : i<tick n 12840 320) :
    wall11.exactAt n i := mark11.boxInterval sweep11 big lo hi
end StripMotion.Triangle
