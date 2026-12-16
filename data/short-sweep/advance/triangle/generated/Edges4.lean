import Edges3

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem mark12 : Marker wall12 seam4 .low b12840 12840 320 2010 48 := (next11.change seamCheck4)
theorem crossing12840 : Crossing wall12 seam4 .low b12840 b13440 600 148 :=
  Crossing.check wall12 seam4 .low b12840 b13440 600 148
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter12840 : Station seam4 Part.low.fromCorner b12840 12840 320 2010 48 := mark12.sight
theorem crossing13440 : Crossing wall12 seam4 .low b13440 b13541 101 25 :=
  Crossing.check wall12 seam4 .low b13440 b13541 101 25
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter13440 : Station seam4 Part.low.fromCorner b13440 13440 320 2158 48 := (mark12.sight.next crossing12840.sweep)
theorem crossing13541 : Crossing wall12 seam4 .vert b13541 b13589 48 12 :=
  Crossing.check wall12 seam4 .vert b13541 b13589 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter13541 : Station seam4 Part.vert.fromCorner b13541 13541 320 2183 48 := (mark12.sight.next (Sweep.join crossing12840.sweep crossing13440.sweep))
theorem crossing13589 : Crossing wall12 seam4 .high b13589 b14189 600 151 :=
  Crossing.check wall12 seam4 .high b13589 b14189 600 151
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter13589 : Station seam4 Part.high.fromCorner b13589 13589 368 2195 60 := (mark12.sight.next (Sweep.join crossing12840.sweep (Sweep.join crossing13440.sweep crossing13541.sweep)))
theorem crossing14189 : Crossing wall12 seam4 .high b14189 b14681 492 123 :=
  Crossing.check wall12 seam4 .high b14189 b14681 492 123
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter14189 : Station seam4 Part.high.fromCorner b14189 14189 368 2346 60 := (mark12.sight.next (Sweep.join (Sweep.join crossing12840.sweep crossing13440.sweep) (Sweep.join crossing13541.sweep crossing13589.sweep)))
theorem sweep12 : Sweep wall12 seam4 .low b12840 b14681
    1841 48 459 12 .high := (Sweep.join (Sweep.join crossing12840.sweep crossing13440.sweep) (Sweep.join crossing13541.sweep (Sweep.join crossing13589.sweep crossing14189.sweep)))
theorem next12 : Marker wall13 seam4 .high b14681 14681 368 2469 60 :=
  mark12.after sweep12 (by decide) (242) (216) (by decide +kernel) (by
    intro n
    simp only [wall12,wall13,add,Part.delta]
    omega)
theorem range12 (n i : Nat) (big : 4≤n)
    (lo : tick n 12840 320≤i) (hi : i<tick n 14681 368) :
    wall12.exactAt n i := mark12.boxInterval sweep12 big lo hi
theorem mark13 : Marker wall13 seam4 .high b14681 14681 368 2469 60 := next12
theorem crossing14681 : Crossing wall13 seam4 .high b14681 b15281 600 6 :=
  Crossing.check wall13 seam4 .high b14681 b15281 600 6
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter14681 : Station seam4 Part.high.fromCorner b14681 14681 368 2469 60 := mark13.sight
theorem crossing15281 : Crossing wall13 seam4 .high b15281 b15395 114 0 :=
  Crossing.check wall13 seam4 .high b15281 b15395 114 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter15281 : Station seam4 Part.high.fromCorner b15281 15281 368 2475 60 := (mark13.sight.next crossing14681.sweep)
theorem crossing15395 : Crossing wall13 seam4 .down b15395 b15415 20 0 :=
  Crossing.check wall13 seam4 .down b15395 b15415 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter15395 : Station seam4 Part.down.fromCorner b15395 15395 368 2475 60 := (mark13.sight.next (Sweep.join crossing14681.sweep crossing15281.sweep))
theorem crossing15415 : Crossing wall13 seam4 .inner b15415 b15805 390 0 :=
  Crossing.check wall13 seam4 .inner b15415 b15805 390 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter15415 : Station seam4 Part.inner.fromCorner b15415 15415 388 2475 60 := (mark13.sight.next (Sweep.join crossing14681.sweep (Sweep.join crossing15281.sweep crossing15395.sweep)))
theorem crossing15805 : Crossing wall13 seam4 .back b15805 b15825 20 0 :=
  Crossing.check wall13 seam4 .back b15805 b15825 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter15805 : Station seam4 Part.back.fromCorner b15805 15805 388 2475 60 := (mark13.sight.next (Sweep.join (Sweep.join crossing14681.sweep crossing15281.sweep) (Sweep.join crossing15395.sweep crossing15415.sweep)))
theorem crossing15825 : Crossing wall13 seam4 .low b15825 b16145 320 1 :=
  Crossing.check wall13 seam4 .low b15825 b16145 320 1
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter15825 : Station seam4 Part.low.fromCorner b15825 15825 408 2475 60 := (mark13.sight.next (Sweep.join (Sweep.join crossing14681.sweep crossing15281.sweep) (Sweep.join crossing15395.sweep (Sweep.join crossing15415.sweep crossing15805.sweep))))
theorem sweep13 : Sweep wall13 seam4 .high b14681 b16145
    1464 40 7 0 .low := (Sweep.join (Sweep.join crossing14681.sweep (Sweep.join crossing15281.sweep crossing15395.sweep)) (Sweep.join crossing15415.sweep (Sweep.join crossing15805.sweep crossing15825.sweep)))
theorem next13 : Marker wall14 seam4 .low b16145 16145 408 2476 60 :=
  mark13.after sweep13 (by decide) (202) (-244) (by decide +kernel) (by
    intro n
    simp only [wall13,wall14,add,Part.delta]
    omega)
theorem range13 (n i : Nat) (big : 4≤n)
    (lo : tick n 14681 368≤i) (hi : i<tick n 16145 408) :
    wall13.exactAt n i := mark13.boxInterval sweep13 big lo hi
theorem mark14 : Marker wall14 seam4 .low b16145 16145 408 2476 60 := next13
theorem crossing16145 : Crossing wall14 seam4 .low b16145 b16302 157 41 :=
  Crossing.check wall14 seam4 .low b16145 b16302 157 41
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter16145 : Station seam4 Part.low.fromCorner b16145 16145 408 2476 60 := mark14.sight
theorem sweep14 : Sweep wall14 seam4 .low b16145 b16302
    157 0 41 0 .low := crossing16145.sweep
theorem next14 : Marker wall15 seam4 .low b16302 16302 408 2517 60 :=
  mark14.after sweep14 (by decide) (243) (-244) (by decide +kernel) (by
    intro n
    simp only [wall14,wall15,add,Part.delta]
    omega)
theorem range14 (n i : Nat) (big : 4≤n)
    (lo : tick n 16145 408≤i) (hi : i<tick n 16302 408) :
    wall14.exactAt n i := mark14.boxInterval sweep14 big lo hi
end StripMotion.Triangle
