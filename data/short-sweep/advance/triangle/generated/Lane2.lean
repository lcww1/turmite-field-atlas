import Midpoints

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem pass6392 : Lane seam2 (Part.low.fromCorner) b6392 b7042
    650 (Part.low.last 1*650) 160 (Part.low.last 1*160) Part.low.toCorner :=
  Lane.check seam2 .low b6392 b7042 650 160
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass7042 : Lane seam2 (Part.low.fromCorner) b7042 b7077
    35 (Part.low.last 1*35) 9 (Part.low.last 1*9) Part.low.toCorner :=
  Lane.check seam2 .low b7042 b7077 35 9
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass7077 : Lane seam2 (Part.vert.fromCorner) b7077 b7125
    48 (Part.vert.last 1*48) 12 (Part.vert.last 1*12) Part.vert.toCorner :=
  Lane.check seam2 .vert b7077 b7125 48 12
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass7125 : Lane seam2 (Part.high.fromCorner) b7125 b7775
    650 (Part.high.last 1*650) 163 (Part.high.last 1*163) Part.high.toCorner :=
  Lane.check seam2 .high b7125 b7775 650 163
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass7775 : Lane seam2 (Part.high.fromCorner) b7775 b8425
    650 (Part.high.last 1*650) 117 (Part.high.last 1*117) Part.high.toCorner :=
  Lane.check seam2 .high b7775 b8425 650 117
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass8425 : Lane seam2 (Part.high.fromCorner) b8425 b8923
    498 (Part.high.last 1*498) 0 (Part.high.last 1*0) Part.high.toCorner :=
  Lane.check seam2 .high b8425 b8923 498 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass8923 : Lane seam2 (Part.down.fromCorner) b8923 b8943
    20 (Part.down.last 1*20) 0 (Part.down.last 1*0) Part.down.toCorner :=
  Lane.check seam2 .down b8923 b8943 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass8943 : Lane seam2 (Part.inner.fromCorner) b8943 b9335
    392 (Part.inner.last 1*392) 0 (Part.inner.last 1*0) Part.inner.toCorner :=
  Lane.check seam2 .inner b8943 b9335 392 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass9335 : Lane seam2 (Part.back.fromCorner) b9335 b9355
    20 (Part.back.last 1*20) 0 (Part.back.last 1*0) Part.back.toCorner :=
  Lane.check seam2 .back b9335 b9355 20 0
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem pass9355 : Lane seam2 (Part.low.fromCorner) b9355 b9822
    467 (Part.low.last 1*467) 42 (Part.low.last 1*42) Part.low.toCorner :=
  Lane.check seam2 .low b9355 b9822 467 42
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem row2 : Lane seam2 .low b6392 b9822
    3430 88 503 12 .low :=
  (Lane.join (Lane.join (Lane.join pass6392 pass7042) (Lane.join pass7077 (Lane.join pass7125 pass7775))) (Lane.join (Lane.join pass8425 pass8923) (Lane.join pass8943 (Lane.join pass9335 pass9355))))

theorem seamCheck2 : Periodic (inflate b6392) :=
  periodic b6392 (by decide +kernel)
end StripMotion.Triangle
