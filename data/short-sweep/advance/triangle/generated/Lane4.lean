import Midpoints

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem pass12840 : Lane seam4 (Part.low.fromCorner) b12840 b13490
    650 (Part.low.last 1*650) 160 (Part.low.last 1*160) Part.low.toCorner :=
  Lane.check seam4 .low b12840 b13490 650 160
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass13490 : Lane seam4 (Part.low.fromCorner) b13490 b13541
    51 (Part.low.last 1*51) 13 (Part.low.last 1*13) Part.low.toCorner :=
  Lane.check seam4 .low b13490 b13541 51 13
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass13541 : Lane seam4 (Part.vert.fromCorner) b13541 b13589
    48 (Part.vert.last 1*48) 12 (Part.vert.last 1*12) Part.vert.toCorner :=
  Lane.check seam4 .vert b13541 b13589 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass13589 : Lane seam4 (Part.high.fromCorner) b13589 b14239
    650 (Part.high.last 1*650) 163 (Part.high.last 1*163) Part.high.toCorner :=
  Lane.check seam4 .high b13589 b14239 650 163
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass14239 : Lane seam4 (Part.high.fromCorner) b14239 b14889
    650 (Part.high.last 1*650) 117 (Part.high.last 1*117) Part.high.toCorner :=
  Lane.check seam4 .high b14239 b14889 650 117
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass14889 : Lane seam4 (Part.high.fromCorner) b14889 b15395
    506 (Part.high.last 1*506) 0 (Part.high.last 1*0) Part.high.toCorner :=
  Lane.check seam4 .high b14889 b15395 506 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass15395 : Lane seam4 (Part.down.fromCorner) b15395 b15415
    20 (Part.down.last 1*20) 0 (Part.down.last 1*0) Part.down.toCorner :=
  Lane.check seam4 .down b15395 b15415 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass15415 : Lane seam4 (Part.inner.fromCorner) b15415 b15805
    390 (Part.inner.last 1*390) 0 (Part.inner.last 1*0) Part.inner.toCorner :=
  Lane.check seam4 .inner b15415 b15805 390 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass15805 : Lane seam4 (Part.back.fromCorner) b15805 b15825
    20 (Part.back.last 1*20) 0 (Part.back.last 1*0) Part.back.toCorner :=
  Lane.check seam4 .back b15805 b15825 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass15825 : Lane seam4 (Part.low.fromCorner) b15825 b16302
    477 (Part.low.last 1*477) 42 (Part.low.last 1*42) Part.low.toCorner :=
  Lane.check seam4 .low b15825 b16302 477 42
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem row4 : Lane seam4 .low b12840 b16302
    3462 88 507 12 .low :=
  (Lane.join (Lane.join (Lane.join pass12840 pass13490) (Lane.join pass13541 (Lane.join pass13589 pass14239))) (Lane.join (Lane.join pass14889 pass15395) (Lane.join pass15415 (Lane.join pass15805 pass15825))))

theorem seamCheck4 : Periodic (inflate b12840) :=
  periodic b12840 (by decide +kernel)
end StripMotion.Triangle
