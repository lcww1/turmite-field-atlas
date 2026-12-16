import Edges1

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem mark6 : Marker wall6 seam2 .low b6392 6392 160 1001 24 := (next5.change seamCheck2)
theorem crossing6392 : Crossing wall6 seam2 .low b6392 b6992 600 148 :=
  Crossing.check wall6 seam2 .low b6392 b6992 600 148
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter6392 : Station seam2 Part.low.fromCorner b6392 6392 160 1001 24 := mark6.sight
theorem crossing6992 : Crossing wall6 seam2 .low b6992 b7077 85 21 :=
  Crossing.check wall6 seam2 .low b6992 b7077 85 21
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter6992 : Station seam2 Part.low.fromCorner b6992 6992 160 1149 24 := (mark6.sight.next crossing6392.sweep)
theorem crossing7077 : Crossing wall6 seam2 .vert b7077 b7125 48 12 :=
  Crossing.check wall6 seam2 .vert b7077 b7125 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter7077 : Station seam2 Part.vert.fromCorner b7077 7077 160 1170 24 := (mark6.sight.next (Sweep.join crossing6392.sweep crossing6992.sweep))
theorem crossing7125 : Crossing wall6 seam2 .high b7125 b7725 600 151 :=
  Crossing.check wall6 seam2 .high b7125 b7725 600 151
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter7125 : Station seam2 Part.high.fromCorner b7125 7125 208 1182 36 := (mark6.sight.next (Sweep.join crossing6392.sweep (Sweep.join crossing6992.sweep crossing7077.sweep)))
theorem crossing7725 : Crossing wall6 seam2 .high b7725 b8217 492 123 :=
  Crossing.check wall6 seam2 .high b7725 b8217 492 123
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter7725 : Station seam2 Part.high.fromCorner b7725 7725 208 1333 36 := (mark6.sight.next (Sweep.join (Sweep.join crossing6392.sweep crossing6992.sweep) (Sweep.join crossing7077.sweep crossing7125.sweep)))
theorem sweep6 : Sweep wall6 seam2 .low b6392 b8217
    1825 48 455 12 .high := (Sweep.join (Sweep.join crossing6392.sweep crossing6992.sweep) (Sweep.join crossing7077.sweep (Sweep.join crossing7125.sweep crossing7725.sweep)))
theorem next6 : Marker wall7 seam2 .high b8217 8217 208 1456 36 :=
  mark6.after sweep6 (by decide) (240) (214) (by decide +kernel) (by
    intro n
    simp only [wall6,wall7,add,Part.delta]
    omega)
theorem range6 (n i : Nat) (big : 4≤n)
    (lo : tick n 6392 160≤i) (hi : i<tick n 8217 208) :
    wall6.exactAt n i := mark6.boxInterval sweep6 big lo hi
theorem mark7 : Marker wall7 seam2 .high b8217 8217 208 1456 36 := next6
theorem crossing8217 : Crossing wall7 seam2 .high b8217 b8817 600 6 :=
  Crossing.check wall7 seam2 .high b8217 b8817 600 6
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter8217 : Station seam2 Part.high.fromCorner b8217 8217 208 1456 36 := mark7.sight
theorem crossing8817 : Crossing wall7 seam2 .high b8817 b8923 106 0 :=
  Crossing.check wall7 seam2 .high b8817 b8923 106 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter8817 : Station seam2 Part.high.fromCorner b8817 8817 208 1462 36 := (mark7.sight.next crossing8217.sweep)
theorem crossing8923 : Crossing wall7 seam2 .down b8923 b8943 20 0 :=
  Crossing.check wall7 seam2 .down b8923 b8943 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter8923 : Station seam2 Part.down.fromCorner b8923 8923 208 1462 36 := (mark7.sight.next (Sweep.join crossing8217.sweep crossing8817.sweep))
theorem crossing8943 : Crossing wall7 seam2 .inner b8943 b9335 392 0 :=
  Crossing.check wall7 seam2 .inner b8943 b9335 392 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter8943 : Station seam2 Part.inner.fromCorner b8943 8943 228 1462 36 := (mark7.sight.next (Sweep.join crossing8217.sweep (Sweep.join crossing8817.sweep crossing8923.sweep)))
theorem crossing9335 : Crossing wall7 seam2 .back b9335 b9355 20 0 :=
  Crossing.check wall7 seam2 .back b9335 b9355 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter9335 : Station seam2 Part.back.fromCorner b9335 9335 228 1462 36 := (mark7.sight.next (Sweep.join (Sweep.join crossing8217.sweep crossing8817.sweep) (Sweep.join crossing8923.sweep crossing8943.sweep)))
theorem crossing9355 : Crossing wall7 seam2 .low b9355 b9665 310 1 :=
  Crossing.check wall7 seam2 .low b9355 b9665 310 1
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter9355 : Station seam2 Part.low.fromCorner b9355 9355 248 1462 36 := (mark7.sight.next (Sweep.join (Sweep.join crossing8217.sweep crossing8817.sweep) (Sweep.join crossing8923.sweep (Sweep.join crossing8943.sweep crossing9335.sweep))))
theorem sweep7 : Sweep wall7 seam2 .high b8217 b9665
    1448 40 7 0 .low := (Sweep.join (Sweep.join crossing8217.sweep (Sweep.join crossing8817.sweep crossing8923.sweep)) (Sweep.join crossing8943.sweep (Sweep.join crossing9335.sweep crossing9355.sweep)))
theorem next7 : Marker wall8 seam2 .low b9665 9665 248 1463 36 :=
  mark7.after sweep7 (by decide) (200) (-242) (by decide +kernel) (by
    intro n
    simp only [wall7,wall8,add,Part.delta]
    omega)
theorem range7 (n i : Nat) (big : 4≤n)
    (lo : tick n 8217 208≤i) (hi : i<tick n 9665 248) :
    wall7.exactAt n i := mark7.boxInterval sweep7 big lo hi
theorem mark8 : Marker wall8 seam2 .low b9665 9665 248 1463 36 := next7
theorem crossing9665 : Crossing wall8 seam2 .low b9665 b9822 157 41 :=
  Crossing.check wall8 seam2 .low b9665 b9822 157 41
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter9665 : Station seam2 Part.low.fromCorner b9665 9665 248 1463 36 := mark8.sight
theorem sweep8 : Sweep wall8 seam2 .low b9665 b9822
    157 0 41 0 .low := crossing9665.sweep
theorem next8 : Marker wall9 seam2 .low b9822 9822 248 1504 36 :=
  mark8.after sweep8 (by decide) (241) (-242) (by decide +kernel) (by
    intro n
    simp only [wall8,wall9,add,Part.delta]
    omega)
theorem range8 (n i : Nat) (big : 4≤n)
    (lo : tick n 9665 248≤i) (hi : i<tick n 9822 248) :
    wall8.exactAt n i := mark8.boxInterval sweep8 big lo hi
end StripMotion.Triangle
