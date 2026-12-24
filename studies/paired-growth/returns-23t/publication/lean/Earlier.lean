import Axis
namespace Earlier
open West Paint
variable {a b : Board} {p : Pose} {l : List Pose}
theorem realAt (r : Reach a H) (tr : Trip a b p l) : Reach b p := by
  induction tr with
  | beginTrip => exact r
  | next _ _ ih => exact .step ih

end Earlier
