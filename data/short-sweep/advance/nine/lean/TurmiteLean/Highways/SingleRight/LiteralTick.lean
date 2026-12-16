import TurmiteLean.Highways.SingleRight.GridSound

/-!
# One physical move on the packed grid

A grouped proof can stop at a verified state after a right turn. To find
the first matching departure we then need individual physical clocks.
The four-cell machine already knows how to do all the right turns. On
a left move only the current corner is decremented, with no square shift.
-/
namespace TurmiteLean.Highways.SingleRight.KernelMachine.Literal

local notation "L" => Parity.turnLeft

def leftResult (m : Nat) (z : Grid) : Result :=
  let v := view m z
  ⟨L z.h,⟨Nat.pred v.a,v.b,v.c,v.d⟩,1⟩

def tick (m : Nat) (z : Grid) : Grid :=
  if (view m z).a = 0 then advance m z else place m z (leftResult m z)

variable {m o : Nat} {z : Grid}

theorem clock (m : Nat) (z : Grid) : (tick m z).clock = z.clock + 1 := by
  unfold tick
  split
  · rename_i hit
    rw [advance,hop_clock]
    change (place m z (sweep _ z.h (view m z))).clock + 1 = _
    simp [place,sweep,hit,smaller]
  · rfl

theorem exact_tick (e : Exact m o z) (hm : m+1 < 4096)
    (ok : (tick m z).ok = true) : Exact m o (tick m z) := by
  by_cases nonzero : (view m z).a = 0
  · simp only [tick, nonzero, ↓reduceIte] at ok ⊢
    exact e.advanced hm ok
  · simp only [tick, nonzero, ↓reduceIte] at ok ⊢
    have b := view_bound e.valid
    have c : (leftResult m z).vals.bound m :=
      ⟨Nat.le_trans (Nat.pred_le _) b.1,b.2⟩
    refine ⟨place_valid e.valid hm c,?_⟩
    obtain ⟨f,loc,eq⟩ := (beginAt m o z).left nonzero b.1
    have g := loc.unique (placed_local z o hm c).rot
    subst f
    change orbit (word m) (z.clock+1) = _
    rw [orbit,e.orbit_eq]
    exact eq

def ticks (m : Nat) : Nat → Grid → Grid
  | 0,z => z
  | i+1,z => ticks m i (tick m z)

theorem ticks_clock (m k : Nat) (z : Grid) : (ticks m k z).clock = z.clock+k := by
  induction k generalizing z with
  | zero => rfl
  | succ k ih => rw [ticks,ih,clock]; omega

theorem previous (ok : (tick m z).ok = true) : z.ok = true := by
  unfold tick at ok
  split at ok
  · exact hop_ok (z := paint m (Nat.succ m) z) ok
  · exact ok

theorem before {k : Nat} (ok : (ticks m k z).ok = true) : z.ok = true := by
  induction k generalizing z with
  | zero => exact ok
  | succ k ih => exact previous (ih (z := tick m z) ok)

theorem exact_ticks (e : Exact m o z) (hm : m+1 < 4096) (k : Nat)
    (ok : (ticks m k z).ok = true) : Exact m o (ticks m k z) := by
  induction k generalizing z with
  | zero => exact e
  | succ k ih =>
    rw [ticks] at ok ⊢
    exact ih (exact_tick e hm (before ok)) ok

/-- The packed digit at the focused corner decodes to the old colour. -/
theorem head_read (m o : Nat) (z : Grid) :
    (decode m o z).read = Compression.colour m (view m z).a :=
  congrArg (Compression.colour m) (ordered m o z z.h).1

end TurmiteLean.Highways.SingleRight.KernelMachine.Literal
