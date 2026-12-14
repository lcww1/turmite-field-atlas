import Std
/-!
A physical move on a packed row-major board. Cells occupy 32 bits each.
The second integer holds 32 × the slot plus the compass heading.
Base-4 digit q of 3758096375 is 1 for q=1 or 14, and 3 otherwise.
The displacement table uses four 13-bit entries with bias 32 × 68.
The correspondence with the ordinary lattice is proved separately.
-/
namespace Blank16
abbrev Code := Nat × Nat

def tick (a : Code) : Code :=
  let shift := Nat.mul 32 (Nat.div a.2 32)
  let label := Nat.mod (Nat.shiftRight a.1 shift) 16
  let d := Nat.mod (Nat.add a.2 (Nat.shiftRight 3758096375 (Nat.mul 2 label))) 4
  let q := Nat.sub (Nat.add shift (Nat.mod (Nat.shiftRight 1180325884735744 (Nat.mul 13 d)) 8192)) 2176
  (Nat.add a.1 (Nat.shiftLeft 1 shift),q)

noncomputable def spin (p : Code) (n : Nat) :=
  Nat.rec (motive:=fun _=>Code) p (fun _ a => tick a) n

theorem next (p : Code) (n : Nat) : spin p (n+1)=tick (spin p n) := rfl

theorem compose (p : Code) (n m : Nat) : spin p (n+m)=spin (spin p n) m := by
  induction m with
  | zero => rfl
  | succ m ih => rw [Nat.add_succ,next,next,ih]

def start : Code := (0,72896)

structure Done (p : Code) (n : Nat) (q : Code) : Prop where
  checked : spin p n=q

theorem chain {p q r : Code} {n m : Nat} (h : Done p n q) (t : Done q m r) :
    Done p (n+m) r := ⟨by rw [compose,h.checked,t.checked]⟩

end Blank16
