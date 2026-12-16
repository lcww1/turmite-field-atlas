import Midpoints

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem pass3398 : Lane seam1 (Part.low.fromCorner) b3398 b4048
    650 (Part.low.last 1*650) 166 (Part.low.last 1*166) Part.low.toCorner :=
  Lane.check seam1 .low b3398 b4048 650 166
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass4048 : Lane seam1 (Part.low.fromCorner) b4048 b4057
    9 (Part.low.last 1*9) 2 (Part.low.last 1*2) Part.low.toCorner :=
  Lane.check seam1 .low b4048 b4057 9 2
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass4057 : Lane seam1 (Part.vert.fromCorner) b4057 b4105
    48 (Part.vert.last 1*48) 12 (Part.vert.last 1*12) Part.vert.toCorner :=
  Lane.check seam1 .vert b4057 b4105 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass4105 : Lane seam1 (Part.high.fromCorner) b4105 b4755
    650 (Part.high.last 1*650) 162 (Part.high.last 1*162) Part.high.toCorner :=
  Lane.check seam1 .high b4105 b4755 650 162
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass4755 : Lane seam1 (Part.high.fromCorner) b4755 b5405
    650 (Part.high.last 1*650) 121 (Part.high.last 1*121) Part.high.toCorner :=
  Lane.check seam1 .high b4755 b5405 650 121
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass5405 : Lane seam1 (Part.high.fromCorner) b5405 b5675
    270 (Part.high.last 1*270) 0 (Part.high.last 1*0) Part.high.toCorner :=
  Lane.check seam1 .high b5405 b5675 270 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass5675 : Lane seam1 (Part.down.fromCorner) b5675 b5687
    12 (Part.down.last 1*12) 0 (Part.down.last 1*0) Part.down.toCorner :=
  Lane.check seam1 .down b5675 b5687 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass5687 : Lane seam1 (Part.inner.fromCorner) b5687 b5923
    236 (Part.inner.last 1*236) 0 (Part.inner.last 1*0) Part.inner.toCorner :=
  Lane.check seam1 .inner b5687 b5923 236 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass5923 : Lane seam1 (Part.back.fromCorner) b5923 b5935
    12 (Part.back.last 1*12) 0 (Part.back.last 1*0) Part.back.toCorner :=
  Lane.check seam1 .back b5923 b5935 12 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass5935 : Lane seam1 (Part.low.fromCorner) b5935 b6392
    457 (Part.low.last 1*457) 39 (Part.low.last 1*39) Part.low.toCorner :=
  Lane.check seam1 .low b5935 b6392 457 39
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem row1 : Lane seam1 .low b3398 b6392
    2994 72 502 12 .low :=
  (Lane.join (Lane.join (Lane.join pass3398 pass4048) (Lane.join pass4057 (Lane.join pass4105 pass4755))) (Lane.join (Lane.join pass5405 pass5675) (Lane.join pass5687 (Lane.join pass5923 pass5935))))

theorem seamCheck1 : Periodic (inflate b3398) :=
  periodic b3398 (by decide +kernel)
end StripMotion.Triangle
