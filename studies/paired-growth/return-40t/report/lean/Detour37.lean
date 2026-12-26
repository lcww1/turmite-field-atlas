import Flow
import Paint
/- Start at the original successor of the one changed outgoing edge.
   The proof works on any legal frozen cycle, independent of the trip
   that changed the board. It does not imply detachment from home. -/
namespace Detour37
open West Flow Paint

def walk (a : Board) (s : Pose) : Nat → Pose
  | 0 => s
  | k+1 => F a (walk a s k)

variable {a b : Board} {s : Pose} {m n : Nat}

def tick (p : Pose) : Int := 2*p.1 - ((p.2.2%2:Nat):Int)

theorem phase (p : Pose) (v : legal p) (c : Nat) :
    tick (nextPose p c)%4 = (tick p+1)%4 := by
  rcases p with ⟨x,y,h⟩
  simp only [legal] at v
  have d : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases d with rfl|rfl|rfl|rfl <;> by_cases t : 1≤c ∧ c≤4 <;>
    simp [tick,nextPose,t] <;> omega

theorem period (v : legal s) (close : walk a s m=s) : m%4=0 := by
  have every (j : Nat) : legal (walk a s j) ∧
      tick (walk a s j)%4 = (tick s+(j:Int))%4 := by
    induction j with
    | zero => simpa [walk] using v
    | succ j h =>
      rw [walk]
      refine ⟨valid a _ h.1,?_⟩
      unfold F
      rw [phase _ h.1]
      omega
  have z := (every m).2
  rw [close] at z
  omega

/-- The original m+1 poses occur as a contiguous prefix of the enlarged
    loop, starting at the old successor. A first return on the new field
    needs at least four additional moves, in multiples of four. -/
theorem detour (v : legal s)
    (close : walk a s (m+1)=s)
    (first : ∀ j, 0<j → j<m+1 → walk a s j≠s)
    (keep : ∀ j, j<m → F b (walk a s j)=F a (walk a s j))
    (change : F b (walk a s m)≠F a (walk a s m))
    (positive : 0<n) (back : walk b s n=s) :
    (∀ j, j≤m → walk b s j=walk a s j) ∧
      m+1+4≤n ∧ (n-(m+1))%4=0 := by
  have same (j : Nat) (h : j≤m) : walk b s j=walk a s j := by
    induction j with
    | zero => rfl
    | succ j ih => rw [walk,walk,ih (by omega),keep j (by omega)]
  have longer : m+1<n := by
    rcases Nat.lt_trichotomy n (m+1) with u|u|u
    · rw [same n (by omega)] at back
      exact False.elim (first n positive u back)
    · rw [u,walk,same m (by omega)] at back
      rw [walk] at close
      exact False.elim (change (back.trans close.symm))
    exact u
  have before := period v close
  have after := period v back
  exact ⟨same,by omega,by omega⟩
#print axioms detour
end Detour37
