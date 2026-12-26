import Traffic25
import Spacing24

/- Price and spacing together exclude trip 18 even after one extra visit.
   The pose may be anywhere shared by the two contacts. In the three
   templates one can use (1,5,N). -/
namespace Contact
open West Flow Paint Axis PairBounds Traffic Recovery ReturnSpacing
variable {a b c d : Board} {l xs ys : List Pose} {n m q : Nat} {z : Pose}

theorem uniqueEnd (r : Reach a H) (u : Trip a b H l) (v : Trip a c H xs)
    (lu : l ≠ []) (lv : xs ≠ []) : b = c := by
  obtain ⟨fu,ou,su⟩ := geometry r u
  obtain ⟨fv,ov,sv⟩ := geometry r v
  have eq : l.length = xs.length := by
    have gu : 0 < l.length := List.length_pos_iff.mpr lu
    have gv : 0 < xs.length := List.length_pos_iff.mpr lv
    exact Nat.le_antisymm (Nat.le_of_not_lt (fun h => ou _ gv h fv))
      (Nat.le_of_not_lt (fun h => ov _ gu h fu))
  funext x y
  have j := su x y
  rw [eq,←sv] at j
  have ub := smallDigits (Earlier.realAt r u) x y
  have uc := smallDigits (Earlier.realAt r v) x y
  omega

theorem wait (r : Reach b H) (hi : 5 ≤ val b H ∧ 5 ≤ val b E)
    (g : Skips z b n c q) (bound : n < delay b) :
    Reach c H ∧ val c H = (val b H + n)%10 ∧ val c E = (val b E + n)%10 ∧ ¬live c := by
  have stop (i : Nat) (f : Board) (lim : i < delay b)
      (h : val f H = (val b H + i)%10) (e : val f E = (val b E + i)%10) : ¬live f := by
    unfold delay at lim
    unfold live active PairBounds.left
    rw [h,e]
    omega
  induction g with
  | start =>
    have h : val b H = (val b H + 0)%10 := (Nat.mod_eq_of_lt (smallDigits r 0 0)).symm
    have e : val b E = (val b E + 0)%10 := (Nat.mod_eq_of_lt (smallDigits r 1 0)).symm
    exact ⟨r,h,e,stop 0 b bound h e⟩
  | @next f k j m w _ tr ne _ ih =>
    obtain ⟨rf,h,e,no⟩ := ih (by omega)
    obtain ⟨y,v,p,s⟩ := short rf no
    have eq := uniqueEnd rf tr v ne (by decide)
    subst y
    have a1 : val k H = (val b H + (j+1))%10 := by rw [p,h,Nat.mod_add_mod,Nat.add_assoc]
    have a2 : val k E = (val b E + (j+1))%10 := by rw [s,e,Nat.mod_add_mod,Nat.add_assoc]
    exact ⟨Earlier.realAt rf tr,a1,a2,stop _ _ bound a1 a2⟩

/-- The last long trip of the twelve uses z, and the next trip using z
    is long as well. n counts the complete trips in between. -/
theorem contact (run : Counted 12 b m) (r : Reach a H)
    (u : Trip a b H l) (hit : z∈l)
    (g : Skips z b n c q) (v : Trip c d H ys) (again : z∈ys) (long : 4 < ys.length) :
    n%2=0 ∧ delay b ≤ n ∧ (m≤19 → 19≤13+n) ∧
    (13+n<19 → (13+n=15 ∧ m≥22) ∨ (13+n=17 ∧ m≥20)) := by
  have evenGap := (consecutive r u hit g v again).1
  have chain := (charged run).1
  have rb := (accumulated chain).1
  have highDigits := (afterTwelve chain).1
  unfold high at highDigits
  have gap : delay b ≤ n := by
    apply Nat.le_of_not_lt
    intro early
    obtain ⟨rc,_,_,no⟩ := wait rb (by omega) g early
    exact no (longLive rc v long)
  have floor := (exactDelay chain).1
  have cost := (price run).2.1
  omega

#print axioms contact
end Contact
