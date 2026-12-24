import ThirdHistory
import ThirdCheck
/- Liam Welsh (lcww1). The natural walk uses physical single moves.
   k counts complete trips, so the next entry has trip index k+1.
   The sixth landing distinguishes the two hypotheses. -/
namespace Third
open West Flow Paint Axis
variable {e : Bool} {k : Nat} {a b : Board} {l : List Pose} {p : Pose}

theorem approach (v : History e k a) (after : 12≤k)
    (pass : Passage e k a b p l false) (x : 3≤p.1) (y : 0≤p.2.1) (z : p.2.1<3) :
    limit e ≤ k := reduction (fun w => checked w e) v after pass x y z

theorem thirteenth (v : History e k a) (after : 12≤k)
    (pass : Passage e k a b p l false) (entry : F b p=(3,3,0)) :
    (if e then 23 else 21) ≤ k+1 := by
  have st := Window.shift entry
  have x := approach v after pass (by simp only at st;omega)
    (by simp only at st;omega) (by simp only at st;omega)
  cases e <;> simp [limit] at x ⊢ <;> omega

theorem trip21 (v : History false k a) (after : 12≤k)
    (pass : Passage false k a b p l false) (entry : F b p=(3,3,0)) :
    21 ≤ k+1 := thirteenth v after pass entry

theorem trip23 (v : History true k a) (after : 12≤k)
    (pass : Passage true k a b p l false) (entry : F b p=(3,3,0)) :
    23 ≤ k+1 := thirteenth v after pass entry

#print axioms trip21
#print axioms trip23
end Third
