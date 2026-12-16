import DEnc

/-!
# Every mixed-radix path is realised

The integer d in these stacks is the current relative separation, in cells.
Each outward block increases d by three. The cap is supplied by exactly d
unit inward blocks after the middle. Each innermost block is verified for
either parity, including the cases where an outer block flipped parity.
-/
namespace Diagonal.Choice

def atGap (h x : Int) (d : Nat) : Frame := ⟨h,x,x+d⟩

theorem good (h x : Int) (d : Nat) : (atGap h x d).left ≤ (atGap h x d).right := by
  simp [atGap]
  omega

theorem build_back {f : Policy} (ext : Extends f) (d : Nat) (a : Fin 2)
    (h x : Int) (r : Nat) :
    Marked f h ((atGap h x d).ports (exitPort a)) (147+32*d) (restore d a r) := by
  induction d generalizing h x r a with
  | zero =>
    have k := top_ok a
    have g := mark_block (n:=0) ext (good h x 0) k.1 (marked_nil _ _)
    rw [Frame.collapse (F:=atGap h x 0) (by simp [atGap]),k.2.1] at g
    simpa [atGap,restore] using g
  | succ d ih =>
    let F := atGap h x d
    let b := binary r
    have q := back_ok a b
    have source : F.plus ⟨0,0,1⟩ = atGap h x (d+1) := by
      simp [F,atGap,Frame.plus]; omega
    have target : F.plus ⟨2,0,0⟩ = atGap (2+h) x d := by simp [F,atGap,Frame.plus]
    have upper : Marked f (0+((inward a b).length:Int)+F.base)
        (F.ports (Frame.adjustPorts ⟨2,0,0⟩ (exitPort b))) (147+32*d) (restore d b (r/2)) := by
      rw [Frame.shift_ports,target,q.2.2,Int.zero_add]
      exact ih b (2+h) x (r/2)
    have lower := mark_block ext (good h x d) q.1 upper
    rw [Frame.shift_ports,source,Int.zero_add,q.2.1] at lower
    rw [restore,show 147+32*(d+1)=32+(147+32*d) by omega]
    exact lower

theorem Middle.build_across (m : Middle) {f : Policy} (ext : Extends f)
    (d : Nat) (a : Fin 2) (h x : Int) (r : Nat) :
    Marked f h ((atGap h x d).ports (entrance a))
      (m.bill+(147+32*d)) (m.ahead 0 d a r) := by
  let F := atGap h x d
  let i := m.pick r
  have q := m.check a i
  have target : F.plus ⟨m.rows,1,1⟩ = atGap (m.rows+h) (1+x) d := by
    simp [F,atGap,Frame.plus,Int.add_assoc]
  have upper : Marked f (0+((m.body a i).length:Int)+F.base)
      (F.ports (Frame.adjustPorts ⟨m.rows,1,1⟩ (exitPort (bit i))))
      (147+32*d) (restore d (bit i) (r/m.radix)) := by
    rw [Frame.shift_ports,target,q.2.2,Int.zero_add]
    exact build_back ext d _ _ _ _
  have lower := mark_block ext (good h x d) q.1 upper
  rw [q.2.1,Int.zero_add] at lower
  exact lower

theorem Middle.build_out (m : Middle) {f : Policy} (ext : Extends f)
    (k d : Nat) (a : Fin 2) (h x : Int) (r : Nat) :
    Marked f h ((atGap h x d).ports (entrance a))
      (m.bill+(147+32*d)+128*k) (m.ahead k d a r) := by
  induction k generalizing h x r a d with
  | zero => exact m.build_across ext d a h x r
  | succ k ih =>
    let F := atGap h x d
    let b := binary r
    have q := out_ok a b
    have target : F.plus ⟨2,0,3⟩ = atGap (2+h) x (d+3) := by
      simp [F,atGap,Frame.plus]; omega
    have upper : Marked f (0+((outward a b).length:Int)+F.base)
        (F.ports (Frame.adjustPorts ⟨2,0,3⟩ (entrance b)))
        (m.bill+(147+32*(d+3))+128*k) (m.ahead k (d+3) b (r/2)) := by
      rw [Frame.shift_ports,target,q.2.2,Int.zero_add]
      exact ih (d+3) b (2+h) x (r/2)
    have lower := mark_block ext (good h x d) q.1 upper
    rw [q.2.1,Int.zero_add] at lower
    rw [ahead,show m.bill+(147+32*d)+128*(k+1)=32+(m.bill+(147+32*(d+3))+128*k) by omega]
    exact lower

theorem Middle.build (m : Middle) {f : Policy} (ext : Extends f)
    (p : Bool) (k i : Nat) :
    Physical f (256+offset p+m.bill+128*k) (m.full p k i) := by
  let F : Frame := ⟨0,0,0⟩
  have legal : F.left ≤ F.right := Int.le_refl _
  let b := four i
  have q := first_ok p b
  have upper : Marked f (1+((first p b).length:Int)+F.base)
      (F.ports (fixed (Frame.adjustPorts ⟨prefixDepth p,prefixX p,prefixX p⟩ (entrance (bit b)))))
      (m.bill+(147+32*0)+128*k) (m.ahead k 0 (bit b) (i/4)) := by
    rw [Frame.collapse (F:=F) rfl,Frame.shift_ports,q.2.2]
    have depth : 1+((prefixDepth p-1:Nat):Int)+F.base=prefixDepth p := by
      cases p <;> decide
    rw [depth]
    simpa [F,Frame.plus,atGap] using m.build_out ext k 0 (bit b) (prefixDepth p) (prefixX p) (i/4)
  have lower := mark_block ext legal q.1 upper
  rw [q.2.1] at lower
  have fin := finish_floor ext ground_ok ground_port ground_line lower
  have bill : 3+(prefixCost p+(m.bill+(147+32*0)+128*k))=256+offset p+m.bill+128*k := by
    unfold prefixCost
    omega
  rw [bill] at fin
  exact fin

theorem Middle.many (m : Middle) {n : Nat} {f : Policy} (hn : 0<n)
    (ext : Extends f) (periodic : ∀ i, f i=f (i%n))
    (p : Bool) (k : Nat) :
    Many f n (256+offset p+m.bill+128*k) (4*m.options k 0) :=
  many_of_codes hn periodic (m.full p k) (m.build ext p k)
    (m.full_size p k) (m.full_injective p k)

end Diagonal.Choice
