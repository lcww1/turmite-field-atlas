import Memory
import TwoCells

/- A short waiting-time bound for a disconnected route through the
   westward pose at the eastern neighbour of home. No orbit size bound. -/
namespace Reopen
open West Flow Paint Axis Memory PairBounds
variable {a b c : Board} {z : Pose} {i n : Nat} {l : List Pose}

/-- On the right-turn arc, number of increments through the change 0 to 1. -/
def countdown (e : Nat) := if e = 0 then 1 else 11-e
def cost (h e : Nat) := countdown e +
  if PairBounds.left h then 5-h else if countdown e ≤ countdown h then 0 else 4
def pending (a : Board) := cost (val a H) (val a E)

set_option maxRecDepth 8000
set_option maxHeartbeats 10000000
set_option synthInstance.maxSize 2000
theorem chart : ∀ h ∈ List.range 10, ∀ e ∈ List.range 10, ¬PairBounds.left e →
    (1 ≤ cost h e ∧ cost h e ≤ 10) ∧
    (∀ i ∈ List.range 3, ∀ j ∈ List.range 3, permits h e i j →
      (¬PairBounds.left h → i=1 ∧ j=1) → ¬PairBounds.left ((e+j)%10) →
      cost ((h+i)%10) ((e+j)%10) < cost h e) := by
  unfold permits PairBounds.left
  decide +kernel

theorem small {h e : Nat} (x : h < 10) (y : e < 10) (ok : ¬PairBounds.left e) :
    1 ≤ cost h e ∧ cost h e ≤ 10 := by
  exact (chart h (List.mem_range.mpr x) e (List.mem_range.mpr y) ok).1

theorem decrease {h e j : Nat} (x : h < 10) (y : e < 10) (u : i < 3) (v : j < 3)
    (rule : permits h e i j) (square : ¬PairBounds.left h → i=1 ∧ j=1)
    (r : ¬PairBounds.left e) (s : ¬PairBounds.left ((e+j)%10)) :
    cost ((h+i)%10) ((e+j)%10) < cost h e := by
  exact (chart h (List.mem_range.mpr x) e (List.mem_range.mpr y) r).2 i (List.mem_range.mpr u)
    j (List.mem_range.mpr v) rule square s

theorem squareEnd (r : Reach a H) (tr : Trip a b H l) (ne : l ≠ []) (stop : ¬ live a) :
    val b H=(val a H+1)%10 ∧ val b E=(val a E+1)%10 := by
  have upper : l.length ≤ 4 := Nat.le_of_not_gt fun long => stop (longLive r tr long)
  have pos := List.length_pos_iff.mpr ne
  have ret := (geometry r tr).1
  obtain ⟨h,e,c,_⟩ := four r stop
  have eq : l.length=4 := by
    have cases : l.length=1 ∨ l.length=2 ∨ l.length=3 ∨ l.length=4 := by omega
    rcases cases with t|t|t|t
    · rw [t] at ret; simp only [orbit,h] at ret; exact False.elim ((by decide : E ≠ H) ret)
    · rw [t] at ret; simp only [orbit,h,e] at ret; exact False.elim ((by decide : C ≠ H) ret)
    · rw [t] at ret; simp only [orbit,h,e,c] at ret; exact False.elim ((by decide : D ≠ H) ret)
    · exact t
  obtain ⟨v,ts,u⟩ := short r stop
  have w := Earlier.physical tr
  rw [eq] at w
  have wb : b = v := congrArg Prod.fst (w.symm.trans (Earlier.physical ts))
  rw [wb]; exact u

theorem countdownStep (r : Reach a H) (tr : Trip a b H l) (ne : l ≠ [])
    (now : ¬PairBounds.left (val a E)) (later : ¬PairBounds.left (val b E)) :
    pending b < pending a := by
  have x : val a H < 10 := smallDigits r _ _
  have y : val a E < 10 := smallDigits r _ _
  unfold pending
  by_cases leftH : PairBounds.left (val a H)
  · have lim (p q : Pose) : visits l p q < 3 := by
      unfold visits;split <;> split <;> decide
    have h := counting (p:=H) (q:=S) r tr (by unfold legal H;decide)
      (by unfold legal S;decide) ⟨rfl,rfl⟩ (by decide)
    have e := counting (p:=E) (q:=W) r tr (by unfold legal E;decide)
      (by unfold legal W;decide) ⟨rfl,rfl⟩ (by decide)
    rw [e] at later
    rw [h,e]
    exact decrease x y (lim _ _) (lim _ _) (choices r tr ne)
      (fun h => False.elim (h leftH)) now later
  · obtain ⟨h,e⟩ := squareEnd r tr ne (fun t => t.elim leftH now)
    rw [e] at later
    rw [h,e]
    exact decrease x y (i:=1) (j:=1) (by decide) (by decide)
      (by unfold permits;omega) (fun _ => ⟨rfl,rfl⟩) now later

theorem held (ok : legal z) (path : follow a z i = W) (w : Apart z a b)
    (right : ¬PairBounds.left (val a E)) :
    follow b z i = W ∧ ¬PairBounds.left (val b E) := by
  have same := (unchanged ok w).2
  have endp := (same i).symm.trans path
  refine ⟨endp,?_⟩
  intro bad
  have eq := same (i+1)
  rw [follow,follow,path,endp] at eq
  unfold PairBounds.left val E at right bad
  simp [F,W,val,nextPose,right,bad] at eq

/-- A list of completed first returns, each staying disconnected at every write. -/
inductive Quiet (z : Pose) (s : Board) : Nat → Board → Prop where
  | start : Quiet z s 0 s
  | more {a b : Board} {n : Nat} {l : List Pose} (prev : Quiet z s n a)
      (tr : Trip a b H l) (ne : l ≠ []) (w : Apart z a b) : Quiet z s (n+1) b

theorem spent (r : Reach a H) (ok : legal z) (path : follow a z i = W)
    (right : ¬PairBounds.left (val a E)) (q : Quiet z a n b) :
    Reach b H ∧ follow b z i = W ∧ ¬PairBounds.left (val b E) ∧ n+pending b ≤ pending a := by
  induction q with
  | start => exact ⟨r,path,right,by omega⟩
  | more prev tr ne w ih =>
    obtain ⟨here,hit,turn,bound⟩ := ih
    obtain ⟨hit',turn'⟩ := held ok hit w turn
    have less := countdownStep here tr ne turn turn'
    exact ⟨Earlier.realAt here tr,hit',turn',by omega⟩

/-- Fewer than ten whole quiet trips. This guarantees a projected link,
    which may be cut again before the next return. -/
theorem deadline (r : Reach a H) (ok : legal z) (path : follow a z i = W)
    (right : ¬PairBounds.left (val a E)) (q : Quiet z a n b) :
    n < pending a ∧ pending a ≤ 10 := by
  obtain ⟨here,_,turn,bound⟩ := spent r ok path right q
  have lo : 1 ≤ pending b := (small (smallDigits here _ _) (smallDigits here _ _) turn).1
  exact ⟨by omega,(small (smallDigits r _ _) (smallDigits r _ _) right).2⟩

#print axioms deadline
end Reopen
