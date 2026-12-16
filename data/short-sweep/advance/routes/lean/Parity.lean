import Cofinite

/-! Exact eventual spectrum for the prescribed displacement (-2,+2). -/
namespace Diagonal
open Choice.Detour.Network

def clock (p : Pose) : Int :=
  2*p.x - match p.d with
  | .E | .W => 1
  | _ => 0

theorem tick (p : Pose) (b : Bool) : clock (advance p b) % 4 = (clock p+1) % 4 := by
  rcases p with ⟨h,x,d⟩
  cases d <;> cases b <;> simp [clock,advance,turn] <;> omega

theorem elapsed (f : Policy) (w : Walk) (t : Nat) :
    clock (run f w t).pose % 4 = (clock w.pose+t) % 4 := by
  induction t with
  | zero => simp [run]
  | succ t ih =>
    rw [run]
    simp only [step,tick]
    omega

theorem must_be_four {g : Grid} {f : Policy} {p : Nat}
    (h : Highway f g p) : 4∣p := by
  have launch := h.2 0
  rw [Nat.zero_add] at launch
  have q := elapsed f ⟨origin,g⟩ p
  rw [launch] at q
  simp [clock,run,origin,Pose.shift] at q
  omega

theorem spectrum {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (p : Nat) (large : 872 ≤ p) :
    (∃ w, Order f m p w) ↔ 4∣p := by
  constructor
  · rintro ⟨_,_,_,_,h,_⟩
    exact must_be_four h
  · intro h
    obtain ⟨_,pack,_⟩ := highway_at hm ext periodic large h
    have pos : 0 < 64 * 16 ^ ((p - 872) / 128) :=
      Nat.mul_pos (by decide) (Nat.pow_pos (by decide))
    exact ⟨_,pack ⟨0,pos⟩⟩

theorem twelve_spectrum (p : Nat) (large : 872 ≤ p) :
    (∃ w, Order word12 12 p w) ↔ 4∣p :=
  spectrum (by decide) twelve_fits (by intro i; simp [word12]) p large

end Diagonal
#print axioms Diagonal.must_be_four
#print axioms Diagonal.spectrum
#print axioms Diagonal.twelve_spectrum

