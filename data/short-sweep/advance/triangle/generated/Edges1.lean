import Edges0

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem mark3 : Marker wall3 seam1 .low b3398 3398 88 499 12 := (next2.change seamCheck1)
theorem crossing3398 : Crossing wall3 seam1 .low b3398 b3998 600 154 :=
  Crossing.check wall3 seam1 .low b3398 b3998 600 154
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter3398 : Station seam1 Part.low.fromCorner b3398 3398 88 499 12 := mark3.sight
theorem crossing3998 : Crossing wall3 seam1 .low b3998 b4057 59 14 :=
  Crossing.check wall3 seam1 .low b3998 b4057 59 14
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter3998 : Station seam1 Part.low.fromCorner b3998 3998 88 653 12 := (mark3.sight.next crossing3398.sweep)
theorem crossing4057 : Crossing wall3 seam1 .vert b4057 b4105 48 12 :=
  Crossing.check wall3 seam1 .vert b4057 b4105 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter4057 : Station seam1 Part.vert.fromCorner b4057 4057 88 667 12 := (mark3.sight.next (Sweep.join crossing3398.sweep crossing3998.sweep))
theorem crossing4105 : Crossing wall3 seam1 .high b4105 b4705 600 150 :=
  Crossing.check wall3 seam1 .high b4105 b4705 600 150
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter4105 : Station seam1 Part.high.fromCorner b4105 4105 136 679 24 := (mark3.sight.next (Sweep.join crossing3398.sweep (Sweep.join crossing3998.sweep crossing4057.sweep)))
theorem crossing4705 : Crossing wall3 seam1 .high b4705 b5195 490 123 :=
  Crossing.check wall3 seam1 .high b4705 b5195 490 123
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter4705 : Station seam1 Part.high.fromCorner b4705 4705 136 829 24 := (mark3.sight.next (Sweep.join (Sweep.join crossing3398.sweep crossing3998.sweep) (Sweep.join crossing4057.sweep crossing4105.sweep)))
theorem sweep3 : Sweep wall3 seam1 .low b3398 b5195
    1797 48 453 12 .high := (Sweep.join (Sweep.join crossing3398.sweep crossing3998.sweep) (Sweep.join crossing4057.sweep (Sweep.join crossing4105.sweep crossing4705.sweep)))
theorem next3 : Marker wall4 seam1 .high b5195 5195 136 952 24 :=
  mark3.after sweep3 (by decide) (239) (213) (by decide +kernel) (by
    intro n
    simp only [wall3,wall4,add,Part.delta]
    omega)
theorem range3 (n i : Nat) (big : 4≤n)
    (lo : tick n 3398 88≤i) (hi : i<tick n 5195 136) :
    wall3.exactAt n i := mark3.boxInterval sweep3 big lo hi
theorem mark4 : Marker wall4 seam1 .high b5195 5195 136 952 24 := next3
theorem crossing5195 : Crossing wall4 seam1 .high b5195 b5675 480 10 :=
  Crossing.check wall4 seam1 .high b5195 b5675 480 10
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter5195 : Station seam1 Part.high.fromCorner b5195 5195 136 952 24 := mark4.sight
theorem crossing5675 : Crossing wall4 seam1 .down b5675 b5687 12 0 :=
  Crossing.check wall4 seam1 .down b5675 b5687 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter5675 : Station seam1 Part.down.fromCorner b5675 5675 136 962 24 := (mark4.sight.next crossing5195.sweep)
theorem crossing5687 : Crossing wall4 seam1 .inner b5687 b5923 236 0 :=
  Crossing.check wall4 seam1 .inner b5687 b5923 236 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter5687 : Station seam1 Part.inner.fromCorner b5687 5687 148 962 24 := (mark4.sight.next (Sweep.join crossing5195.sweep crossing5675.sweep))
theorem crossing5923 : Crossing wall4 seam1 .back b5923 b5935 12 0 :=
  Crossing.check wall4 seam1 .back b5923 b5935 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter5923 : Station seam1 Part.back.fromCorner b5923 5923 148 962 24 := (mark4.sight.next (Sweep.join crossing5195.sweep (Sweep.join crossing5675.sweep crossing5687.sweep)))
theorem crossing5935 : Crossing wall4 seam1 .low b5935 b6235 300 0 :=
  Crossing.check wall4 seam1 .low b5935 b6235 300 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter5935 : Station seam1 Part.low.fromCorner b5935 5935 160 962 24 := (mark4.sight.next (Sweep.join (Sweep.join crossing5195.sweep crossing5675.sweep) (Sweep.join crossing5687.sweep crossing5923.sweep)))
theorem sweep4 : Sweep wall4 seam1 .high b5195 b6235
    1040 24 10 0 .low := (Sweep.join (Sweep.join crossing5195.sweep crossing5675.sweep) (Sweep.join crossing5687.sweep (Sweep.join crossing5923.sweep crossing5935.sweep)))
theorem next4 : Marker wall5 seam1 .low b6235 6235 160 962 24 :=
  mark4.after sweep4 (by decide) (201) (-241) (by decide +kernel) (by
    intro n
    simp only [wall4,wall5,add,Part.delta]
    omega)
theorem range4 (n i : Nat) (big : 4≤n)
    (lo : tick n 5195 136≤i) (hi : i<tick n 6235 160) :
    wall4.exactAt n i := mark4.boxInterval sweep4 big lo hi
theorem mark5 : Marker wall5 seam1 .low b6235 6235 160 962 24 := next4
theorem crossing6235 : Crossing wall5 seam1 .low b6235 b6392 157 39 :=
  Crossing.check wall5 seam1 .low b6235 b6392 157 39
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter6235 : Station seam1 Part.low.fromCorner b6235 6235 160 962 24 := mark5.sight
theorem sweep5 : Sweep wall5 seam1 .low b6235 b6392
    157 0 39 0 .low := crossing6235.sweep
theorem next5 : Marker wall6 seam1 .low b6392 6392 160 1001 24 :=
  mark5.after sweep5 (by decide) (240) (-241) (by decide +kernel) (by
    intro n
    simp only [wall5,wall6,add,Part.delta]
    omega)
theorem range5 (n i : Nat) (big : 4≤n)
    (lo : tick n 6235 160≤i) (hi : i<tick n 6392 160) :
    wall5.exactAt n i := mark5.boxInterval sweep5 big lo hi
end StripMotion.Triangle
