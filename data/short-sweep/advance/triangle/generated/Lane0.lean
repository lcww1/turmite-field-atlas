import Midpoints

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem pass0 : Lane seam0 (Part.low.fromCorner) b0 b650
    650 (Part.low.last 1*650) 160 (Part.low.last 1*160) Part.low.toCorner :=
  Lane.check seam0 .low b0 b650 650 160
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass650 : Lane seam0 (Part.low.fromCorner) b650 b685
    35 (Part.low.last 1*35) 9 (Part.low.last 1*9) Part.low.toCorner :=
  Lane.check seam0 .low b650 b685 35 9
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass685 : Lane seam0 (Part.vert.fromCorner) b685 b733
    48 (Part.vert.last 1*48) 12 (Part.vert.last 1*12) Part.vert.toCorner :=
  Lane.check seam0 .vert b685 b733 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass733 : Lane seam0 (Part.high.fromCorner) b733 b1383
    650 (Part.high.last 1*650) 163 (Part.high.last 1*163) Part.high.toCorner :=
  Lane.check seam0 .high b733 b1383 650 163
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass1383 : Lane seam0 (Part.high.fromCorner) b1383 b2033
    650 (Part.high.last 1*650) 113 (Part.high.last 1*113) Part.high.toCorner :=
  Lane.check seam0 .high b1383 b2033 650 113
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass2033 : Lane seam0 (Part.high.fromCorner) b2033 b2505
    472 (Part.high.last 1*472) 0 (Part.high.last 1*0) Part.high.toCorner :=
  Lane.check seam0 .high b2033 b2505 472 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass2505 : Lane seam0 (Part.down.fromCorner) b2505 b2525
    20 (Part.down.last 1*20) 0 (Part.down.last 1*0) Part.down.toCorner :=
  Lane.check seam0 .down b2505 b2525 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass2525 : Lane seam0 (Part.inner.fromCorner) b2525 b2919
    394 (Part.inner.last 1*394) 0 (Part.inner.last 1*0) Part.inner.toCorner :=
  Lane.check seam0 .inner b2525 b2919 394 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass2919 : Lane seam0 (Part.back.fromCorner) b2919 b2939
    20 (Part.back.last 1*20) 0 (Part.back.last 1*0) Part.back.toCorner :=
  Lane.check seam0 .back b2919 b2939 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass2939 : Lane seam0 (Part.low.fromCorner) b2939 b3398
    459 (Part.low.last 1*459) 42 (Part.low.last 1*42) Part.low.toCorner :=
  Lane.check seam0 .low b2939 b3398 459 42
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem row0 : Lane seam0 .low b0 b3398
    3398 88 499 12 .low :=
  (Lane.join (Lane.join (Lane.join pass0 pass650) (Lane.join pass685 (Lane.join pass733 pass1383))) (Lane.join (Lane.join pass2033 pass2505) (Lane.join pass2525 (Lane.join pass2919 pass2939))))

theorem seamCheck0 : Periodic (inflate b0) :=
  periodic b0 (by decide +kernel)
end StripMotion.Triangle
