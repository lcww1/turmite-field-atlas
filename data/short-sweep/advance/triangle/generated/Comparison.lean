import Compare142
import Compare152
import Compare162
import Compare172
import Compare182
import Compare192
import Compare202
import Compare212
import Compare222
import Compare232
import Compare242

namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
theorem closed : Anchor (inflate b0) (inflate b19344) :=
  anchored (RangeOK.join (RangeOK.join (RangeOK.join band142 band152) (RangeOK.join band162 (RangeOK.join band172 band182))) (RangeOK.join (RangeOK.join band192 (RangeOK.join band202 band212)) (RangeOK.join band222 (RangeOK.join band232 band242))))
end StripMotion.Triangle
#print axioms StripMotion.Triangle.closed
