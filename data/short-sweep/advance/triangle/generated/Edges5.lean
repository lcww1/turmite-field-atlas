import Edges4

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem mark15 : Marker wall15 seam5 .low b16302 16302 408 2517 60 := (next14.change seamCheck5)
theorem crossing16302 : Crossing wall15 seam5 .low b16302 b16902 600 154 :=
  Crossing.check wall15 seam5 .low b16302 b16902 600 154
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter16302 : Station seam5 Part.low.fromCorner b16302 16302 408 2517 60 := mark15.sight
theorem crossing16902 : Crossing wall15 seam5 .low b16902 b16977 75 18 :=
  Crossing.check wall15 seam5 .low b16902 b16977 75 18
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter16902 : Station seam5 Part.low.fromCorner b16902 16902 408 2671 60 := (mark15.sight.next crossing16302.sweep)
theorem crossing16977 : Crossing wall15 seam5 .vert b16977 b17025 48 12 :=
  Crossing.check wall15 seam5 .vert b16977 b17025 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter16977 : Station seam5 Part.vert.fromCorner b16977 16977 408 2689 60 := (mark15.sight.next (Sweep.join crossing16302.sweep crossing16902.sweep))
theorem crossing17025 : Crossing wall15 seam5 .high b17025 b17625 600 150 :=
  Crossing.check wall15 seam5 .high b17025 b17625 600 150
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter17025 : Station seam5 Part.high.fromCorner b17025 17025 456 2701 72 := (mark15.sight.next (Sweep.join crossing16302.sweep (Sweep.join crossing16902.sweep crossing16977.sweep)))
theorem crossing17625 : Crossing wall15 seam5 .high b17625 b18131 506 127 :=
  Crossing.check wall15 seam5 .high b17625 b18131 506 127
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter17625 : Station seam5 Part.high.fromCorner b17625 17625 456 2851 72 := (mark15.sight.next (Sweep.join (Sweep.join crossing16302.sweep crossing16902.sweep) (Sweep.join crossing16977.sweep crossing17025.sweep)))
theorem sweep15 : Sweep wall15 seam5 .low b16302 b18131
    1829 48 461 12 .high := (Sweep.join (Sweep.join crossing16302.sweep crossing16902.sweep) (Sweep.join crossing16977.sweep (Sweep.join crossing17025.sweep crossing17625.sweep)))
theorem next15 : Marker wall16 seam5 .high b18131 18131 456 2978 72 :=
  mark15.after sweep15 (by decide) (243) (217) (by decide +kernel) (by
    intro n
    simp only [wall15,wall16,add,Part.delta]
    omega)
theorem range15 (n i : Nat) (big : 4≤n)
    (lo : tick n 16302 408≤i) (hi : i<tick n 18131 456) :
    wall15.exactAt n i := mark15.boxInterval sweep15 big lo hi
theorem mark16 : Marker wall16 seam5 .high b18131 18131 456 2978 72 := next15
theorem crossing18131 : Crossing wall16 seam5 .high b18131 b18619 488 10 :=
  Crossing.check wall16 seam5 .high b18131 b18619 488 10
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter18131 : Station seam5 Part.high.fromCorner b18131 18131 456 2978 72 := mark16.sight
theorem crossing18619 : Crossing wall16 seam5 .down b18619 b18631 12 0 :=
  Crossing.check wall16 seam5 .down b18619 b18631 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter18619 : Station seam5 Part.down.fromCorner b18619 18619 456 2988 72 := (mark16.sight.next crossing18131.sweep)
theorem crossing18631 : Crossing wall16 seam5 .inner b18631 b18867 236 0 :=
  Crossing.check wall16 seam5 .inner b18631 b18867 236 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter18631 : Station seam5 Part.inner.fromCorner b18631 18631 468 2988 72 := (mark16.sight.next (Sweep.join crossing18131.sweep crossing18619.sweep))
theorem crossing18867 : Crossing wall16 seam5 .back b18867 b18879 12 0 :=
  Crossing.check wall16 seam5 .back b18867 b18879 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter18867 : Station seam5 Part.back.fromCorner b18867 18867 468 2988 72 := (mark16.sight.next (Sweep.join crossing18131.sweep (Sweep.join crossing18619.sweep crossing18631.sweep)))
theorem crossing18879 : Crossing wall16 seam5 .low b18879 b19187 308 0 :=
  Crossing.check wall16 seam5 .low b18879 b19187 308 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter18879 : Station seam5 Part.low.fromCorner b18879 18879 480 2988 72 := (mark16.sight.next (Sweep.join (Sweep.join crossing18131.sweep crossing18619.sweep) (Sweep.join crossing18631.sweep crossing18867.sweep)))
theorem sweep16 : Sweep wall16 seam5 .high b18131 b19187
    1056 24 10 0 .low := (Sweep.join (Sweep.join crossing18131.sweep crossing18619.sweep) (Sweep.join crossing18631.sweep (Sweep.join crossing18867.sweep crossing18879.sweep)))
theorem next16 : Marker wall17 seam5 .low b19187 19187 480 2988 72 :=
  mark16.after sweep16 (by decide) (205) (-245) (by decide +kernel) (by
    intro n
    simp only [wall16,wall17,add,Part.delta]
    omega)
theorem range16 (n i : Nat) (big : 4≤n)
    (lo : tick n 18131 456≤i) (hi : i<tick n 19187 480) :
    wall16.exactAt n i := mark16.boxInterval sweep16 big lo hi
theorem mark17 : Marker wall17 seam5 .low b19187 19187 480 2988 72 := next16
theorem crossing19187 : Crossing wall17 seam5 .low b19187 b19344 157 39 :=
  Crossing.check wall17 seam5 .low b19187 b19344 157 39
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem enter19187 : Station seam5 Part.low.fromCorner b19187 19187 480 2988 72 := mark17.sight
theorem sweep17 : Sweep wall17 seam5 .low b19187 b19344
    157 0 39 0 .low := crossing19187.sweep
theorem next17 : Marker wall18 seam5 .low b19344 19344 480 3027 72 :=
  mark17.after sweep17 (by decide) (244) (-245) (by decide +kernel) (by
    intro n
    simp only [wall17,wall18,add,Part.delta]
    omega)
theorem range17 (n i : Nat) (big : 4≤n)
    (lo : tick n 19187 480≤i) (hi : i<tick n 19344 480) :
    wall17.exactAt n i := mark17.boxInterval sweep17 big lo hi
end StripMotion.Triangle
