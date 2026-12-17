import Inventory

/-! The small excursion observed at offset j = 17,711 one scale earlier.
The old field is specified only on the 24 cells actually used. -/
namespace Inventory.Loop
open StripGeometry StripMotion

def tile (z : Cell) : Nat :=
  if z.1<0 ∨ z.2<0 ∨ z.1>2 ∨ z.2>9 then 0 else
    match z.1.toNat, z.2.toNat with
    | 0,0 => 6
    | 0,_ => 5
    | 1,0 | 1,9 => 5
    | 1,2 | 1,3 => 7
    | 1,5 | 1,6 => 6
    | 1,_ => 8
    | 2,2 | 2,3 | 2,6 | 2,7 => 10
    | _,_ => 0

def allowed (z : Cell) := tile z ≠ 0
def start : State Nat := ⟨⟨(0,0),(1,0)⟩,tile⟩
def source := run literal.physical start 60
def check : Nat → State Nat → Bool
  | 0,_ => true
  | n+1,s => tile s.head.loc != 0 && check n (step literal.physical s)
def rights : Nat → State Nat → Nat
  | 0,_ => 0
  | n+1,s => (if literal.bit (s.tape s.head.loc) then 1 else 0) +
      rights n (step literal.physical s)

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 8192 in
theorem finite :
   check 60 start ∧ source.head=⟨(0,0),(-1,0)⟩ ∧ source.tape (0,0)=7 ∧
   rights 60 start=19 := by decide +kernel

theorem safe (n : Nat) (s : State Nat) (ok : check n s) :
    Within literal.physical allowed s n := by
  induction n generalizing s with
  | zero => exact fun i h=>False.elim (by omega)
  | succ n ih =>
    simp only [check,Bool.and_eq_true,bne_iff_ne] at ok
    intro i hi
    cases i with
    | zero => exact ok.1
    | succ i => exact ih _ ok.2 i (by omega)

/-- The same 60 moves hold at any translation of the local field.
With the new heading and read 7, the next step leaves south. -/
theorem translated (s : State Nat) (v : Cell) (h : Same allowed v start s) :
    let t := run literal.physical s 60
    t.head=⟨v,(-1,0)⟩ ∧ t.tape v=7 ∧
    (step literal.physical t).head=⟨(v.1,v.2-1),(0,-1)⟩ := by
  have good:=h.move (safe 60 start finite.1)
  have pose : (run literal.physical s 60).head=⟨v,(-1,0)⟩ := by
    rw [good.1]
    change source.head.shift v=_
    rw [finite.2.1]
    simp [Pose.shift,add]
  have val:=good.2 (0,0) (by unfold allowed; decide +kernel)
  change (run literal.physical s 60).tape (add (0,0) v)=source.tape (0,0) at val
  rw [finite.2.2.1,show add (0,0) v=v by simp [add]] at val
  refine ⟨pose,val,?_⟩
  simp only [step,pose,val]
  simp [Word.physical,literal,turn,add]
  omega

#print axioms finite
#print axioms translated
end Inventory.Loop
