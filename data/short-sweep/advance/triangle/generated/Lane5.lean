import Midpoints

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem pass16302 : Lane seam5 (Part.low.fromCorner) b16302 b16952
    650 (Part.low.last 1*650) 166 (Part.low.last 1*166) Part.low.toCorner :=
  Lane.check seam5 .low b16302 b16952 650 166
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass16952 : Lane seam5 (Part.low.fromCorner) b16952 b16977
    25 (Part.low.last 1*25) 6 (Part.low.last 1*6) Part.low.toCorner :=
  Lane.check seam5 .low b16952 b16977 25 6
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass16977 : Lane seam5 (Part.vert.fromCorner) b16977 b17025
    48 (Part.vert.last 1*48) 12 (Part.vert.last 1*12) Part.vert.toCorner :=
  Lane.check seam5 .vert b16977 b17025 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass17025 : Lane seam5 (Part.high.fromCorner) b17025 b17675
    650 (Part.high.last 1*650) 162 (Part.high.last 1*162) Part.high.toCorner :=
  Lane.check seam5 .high b17025 b17675 650 162
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass17675 : Lane seam5 (Part.high.fromCorner) b17675 b18325
    650 (Part.high.last 1*650) 125 (Part.high.last 1*125) Part.high.toCorner :=
  Lane.check seam5 .high b17675 b18325 650 125
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass18325 : Lane seam5 (Part.high.fromCorner) b18325 b18619
    294 (Part.high.last 1*294) 0 (Part.high.last 1*0) Part.high.toCorner :=
  Lane.check seam5 .high b18325 b18619 294 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass18619 : Lane seam5 (Part.down.fromCorner) b18619 b18631
    12 (Part.down.last 1*12) 0 (Part.down.last 1*0) Part.down.toCorner :=
  Lane.check seam5 .down b18619 b18631 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass18631 : Lane seam5 (Part.inner.fromCorner) b18631 b18867
    236 (Part.inner.last 1*236) 0 (Part.inner.last 1*0) Part.inner.toCorner :=
  Lane.check seam5 .inner b18631 b18867 236 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass18867 : Lane seam5 (Part.back.fromCorner) b18867 b18879
    12 (Part.back.last 1*12) 0 (Part.back.last 1*0) Part.back.toCorner :=
  Lane.check seam5 .back b18867 b18879 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass18879 : Lane seam5 (Part.low.fromCorner) b18879 b19344
    465 (Part.low.last 1*465) 39 (Part.low.last 1*39) Part.low.toCorner :=
  Lane.check seam5 .low b18879 b19344 465 39
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem row5 : Lane seam5 .low b16302 b19344
    3042 72 510 12 .low :=
  (Lane.join (Lane.join (Lane.join pass16302 pass16952) (Lane.join pass16977 (Lane.join pass17025 pass17675))) (Lane.join (Lane.join pass18325 pass18619) (Lane.join pass18631 (Lane.join pass18867 pass18879))))

theorem seamCheck5 : Periodic (inflate b16302) :=
  periodic b16302 (by decide +kernel)
end StripMotion.Triangle
