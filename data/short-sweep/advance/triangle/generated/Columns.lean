import Lane0
import Lane1
import Lane2
import Lane3
import Lane4
import Lane5

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem seamCheck6 : Periodic (inflate b19344) :=
  periodic b19344 (by decide +kernel)
theorem lap : Lane std .low b0 b19344 19344 480 3027 72 .low :=
  (Lane.join (Lane.join (Lane.standard row0 seamCheck0 seamCheck1) (Lane.join (Lane.standard row1 seamCheck1 seamCheck2) (Lane.standard row2 seamCheck2 seamCheck3))) (Lane.join (Lane.standard row3 seamCheck3 seamCheck4) (Lane.join (Lane.standard row4 seamCheck4 seamCheck5) (Lane.standard row5 seamCheck5 seamCheck6))))
end StripMotion.Triangle
#print axioms StripMotion.Triangle.lap
