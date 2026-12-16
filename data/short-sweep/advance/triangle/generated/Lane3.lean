import Midpoints

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem pass9822 : Lane seam3 (Part.low.fromCorner) b9822 b10472
    650 (Part.low.last 1*650) 166 (Part.low.last 1*166) Part.low.toCorner :=
  Lane.check seam3 .low b9822 b10472 650 166
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass10472 : Lane seam3 (Part.low.fromCorner) b10472 b10495
    23 (Part.low.last 1*23) 5 (Part.low.last 1*5) Part.low.toCorner :=
  Lane.check seam3 .low b10472 b10495 23 5
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass10495 : Lane seam3 (Part.vert.fromCorner) b10495 b10543
    48 (Part.vert.last 1*48) 12 (Part.vert.last 1*12) Part.vert.toCorner :=
  Lane.check seam3 .vert b10495 b10543 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass10543 : Lane seam3 (Part.high.fromCorner) b10543 b11193
    650 (Part.high.last 1*650) 163 (Part.high.last 1*163) Part.high.toCorner :=
  Lane.check seam3 .high b10543 b11193 650 163
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass11193 : Lane seam3 (Part.high.fromCorner) b11193 b11843
    650 (Part.high.last 1*650) 121 (Part.high.last 1*121) Part.high.toCorner :=
  Lane.check seam3 .high b11193 b11843 650 121
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass11843 : Lane seam3 (Part.high.fromCorner) b11843 b12119
    276 (Part.high.last 1*276) 0 (Part.high.last 1*0) Part.high.toCorner :=
  Lane.check seam3 .high b11843 b12119 276 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass12119 : Lane seam3 (Part.down.fromCorner) b12119 b12131
    12 (Part.down.last 1*12) 0 (Part.down.last 1*0) Part.down.toCorner :=
  Lane.check seam3 .down b12119 b12131 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass12131 : Lane seam3 (Part.inner.fromCorner) b12131 b12367
    236 (Part.inner.last 1*236) 0 (Part.inner.last 1*0) Part.inner.toCorner :=
  Lane.check seam3 .inner b12131 b12367 236 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass12367 : Lane seam3 (Part.back.fromCorner) b12367 b12379
    12 (Part.back.last 1*12) 0 (Part.back.last 1*0) Part.back.toCorner :=
  Lane.check seam3 .back b12367 b12379 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass12379 : Lane seam3 (Part.low.fromCorner) b12379 b12840
    461 (Part.low.last 1*461) 39 (Part.low.last 1*39) Part.low.toCorner :=
  Lane.check seam3 .low b12379 b12840 461 39
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem row3 : Lane seam3 .low b9822 b12840
    3018 72 506 12 .low :=
  (Lane.join (Lane.join (Lane.join pass9822 pass10472) (Lane.join pass10495 (Lane.join pass10543 pass11193))) (Lane.join (Lane.join pass11843 pass12119) (Lane.join pass12131 (Lane.join pass12367 pass12379))))

theorem seamCheck3 : Periodic (inflate b9822) :=
  periodic b9822 (by decide +kernel)
end StripMotion.Triangle
