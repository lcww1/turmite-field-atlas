import Samples

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem mark0 : Marker wall0 seam0 .low b0 0 0 0 0 := initialMark
theorem crossing0 : Crossing wall0 seam0 .low b0 b600 600 148 :=
  Crossing.check wall0 seam0 .low b0 b600 600 148
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter0 : Station seam0 Part.low.fromCorner b0 0 0 0 0 := mark0.sight
theorem crossing600 : Crossing wall0 seam0 .low b600 b685 85 21 :=
  Crossing.check wall0 seam0 .low b600 b685 85 21
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter600 : Station seam0 Part.low.fromCorner b600 600 0 148 0 := (mark0.sight.next crossing0.sweep)
theorem crossing685 : Crossing wall0 seam0 .vert b685 b733 48 12 :=
  Crossing.check wall0 seam0 .vert b685 b733 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter685 : Station seam0 Part.vert.fromCorner b685 685 0 169 0 := (mark0.sight.next (Sweep.join crossing0.sweep crossing600.sweep))
theorem crossing733 : Crossing wall0 seam0 .high b733 b1333 600 151 :=
  Crossing.check wall0 seam0 .high b733 b1333 600 151
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter733 : Station seam0 Part.high.fromCorner b733 733 48 181 12 := (mark0.sight.next (Sweep.join crossing0.sweep (Sweep.join crossing600.sweep crossing685.sweep)))
theorem crossing1333 : Crossing wall0 seam0 .high b1333 b1809 476 119 :=
  Crossing.check wall0 seam0 .high b1333 b1809 476 119
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter1333 : Station seam0 Part.high.fromCorner b1333 1333 48 332 12 := (mark0.sight.next (Sweep.join (Sweep.join crossing0.sweep crossing600.sweep) (Sweep.join crossing685.sweep crossing733.sweep)))
theorem sweep0 : Sweep wall0 seam0 .low b0 b1809
    1809 48 451 12 .high := (Sweep.join (Sweep.join crossing0.sweep crossing600.sweep) (Sweep.join crossing685.sweep (Sweep.join crossing733.sweep crossing1333.sweep)))
theorem next0 : Marker wall1 seam0 .high b1809 1809 48 451 12 :=
  mark0.after sweep0 (by decide) (238) (212) (by decide +kernel) (by
    intro n
    simp only [wall0,wall1,add,Part.delta]
    omega)
theorem range0 (n i : Nat) (big : 4≤n)
    (lo : tick n 0 0≤i) (hi : i<tick n 1809 48) :
    wall0.exactAt n i := mark0.boxInterval sweep0 big lo hi
theorem mark1 : Marker wall1 seam0 .high b1809 1809 48 451 12 := next0
theorem crossing1809 : Crossing wall1 seam0 .high b1809 b2409 600 6 :=
  Crossing.check wall1 seam0 .high b1809 b2409 600 6
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter1809 : Station seam0 Part.high.fromCorner b1809 1809 48 451 12 := mark1.sight
theorem crossing2409 : Crossing wall1 seam0 .high b2409 b2505 96 0 :=
  Crossing.check wall1 seam0 .high b2409 b2505 96 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter2409 : Station seam0 Part.high.fromCorner b2409 2409 48 457 12 := (mark1.sight.next crossing1809.sweep)
theorem crossing2505 : Crossing wall1 seam0 .down b2505 b2525 20 0 :=
  Crossing.check wall1 seam0 .down b2505 b2525 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter2505 : Station seam0 Part.down.fromCorner b2505 2505 48 457 12 := (mark1.sight.next (Sweep.join crossing1809.sweep crossing2409.sweep))
theorem crossing2525 : Crossing wall1 seam0 .inner b2525 b2919 394 0 :=
  Crossing.check wall1 seam0 .inner b2525 b2919 394 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter2525 : Station seam0 Part.inner.fromCorner b2525 2525 68 457 12 := (mark1.sight.next (Sweep.join crossing1809.sweep (Sweep.join crossing2409.sweep crossing2505.sweep)))
theorem crossing2919 : Crossing wall1 seam0 .back b2919 b2939 20 0 :=
  Crossing.check wall1 seam0 .back b2919 b2939 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter2919 : Station seam0 Part.back.fromCorner b2919 2919 68 457 12 := (mark1.sight.next (Sweep.join (Sweep.join crossing1809.sweep crossing2409.sweep) (Sweep.join crossing2505.sweep crossing2525.sweep)))
theorem crossing2939 : Crossing wall1 seam0 .low b2939 b3241 302 1 :=
  Crossing.check wall1 seam0 .low b2939 b3241 302 1
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter2939 : Station seam0 Part.low.fromCorner b2939 2939 88 457 12 := (mark1.sight.next (Sweep.join (Sweep.join crossing1809.sweep crossing2409.sweep) (Sweep.join crossing2505.sweep (Sweep.join crossing2525.sweep crossing2919.sweep))))
theorem sweep1 : Sweep wall1 seam0 .high b1809 b3241
    1432 40 7 0 .low := (Sweep.join (Sweep.join crossing1809.sweep (Sweep.join crossing2409.sweep crossing2505.sweep)) (Sweep.join crossing2525.sweep (Sweep.join crossing2919.sweep crossing2939.sweep)))
theorem next1 : Marker wall2 seam0 .low b3241 3241 88 458 12 :=
  mark1.after sweep1 (by decide) (198) (-240) (by decide +kernel) (by
    intro n
    simp only [wall1,wall2,add,Part.delta]
    omega)
theorem range1 (n i : Nat) (big : 4≤n)
    (lo : tick n 1809 48≤i) (hi : i<tick n 3241 88) :
    wall1.exactAt n i := mark1.boxInterval sweep1 big lo hi
theorem mark2 : Marker wall2 seam0 .low b3241 3241 88 458 12 := next1
theorem crossing3241 : Crossing wall2 seam0 .low b3241 b3398 157 41 :=
  Crossing.check wall2 seam0 .low b3241 b3398 157 41
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter3241 : Station seam0 Part.low.fromCorner b3241 3241 88 458 12 := mark2.sight
theorem sweep2 : Sweep wall2 seam0 .low b3241 b3398
    157 0 41 0 .low := crossing3241.sweep
theorem next2 : Marker wall3 seam0 .low b3398 3398 88 499 12 :=
  mark2.after sweep2 (by decide) (239) (-240) (by decide +kernel) (by
    intro n
    simp only [wall2,wall3,add,Part.delta]
    omega)
theorem range2 (n i : Nat) (big : 4≤n)
    (lo : tick n 3241 88≤i) (hi : i<tick n 3398 88) :
    wall2.exactAt n i := mark2.boxInterval sweep2 big lo hi
end StripMotion.Triangle
