import KernelMove
/-!
Each 32-bit slot is an unreduced counter. This argument works even
before the trajectory has been shown to stay inside the selected panel.
It follows that a zero terminal digit has never been used.
-/
namespace Blank16

def base : Nat := 4294967296
def digit (a i : Nat) := a / base^i % base
def value (a i : Nat) := Nat.mod (Nat.shiftRight a (Nat.mul 32 i)) 16
def turnBy (c : Nat) := Nat.shiftRight 3758096375 (Nat.mul 2 c)
def offset (d : Nat) := Nat.mod (Nat.shiftRight 1180325884735744 (Nat.mul 13 d)) 8192
def direction (a : Code) := (a.2+turnBy (value a.1 (a.2/32)))%4
noncomputable def tape (t : Nat) := (spin start t).1
noncomputable def compass (t : Nat) := (spin start t).2

theorem shift (i : Nat) : Nat.shiftLeft 1 (Nat.mul 32 i)=base^i := by
  change 1 <<< (32*i)=base^i
  rw [Nat.shiftLeft_eq,Nat.one_mul,Nat.pow_mul]
  rfl

theorem low (a i : Nat) : value a i=digit a i%16 := by
  change (a >>> (32*i)) % 16=a / base^i % base % 16
  rw [Nat.shiftRight_eq_div_pow,Nat.pow_mul]
  change _=(a / base^i) % base % 16
  exact (Nat.mod_mod_of_dvd _ (show 16∣base by decide)).symm

theorem charge (a : Code) : (tick a).1=a.1+base^(a.2/32) := by
  rw [←shift];rfl

theorem head_move (a : Code) :
    (tick a).2=32*(a.2/32)+offset (direction a)-2176 := rfl

theorem bump (a i j : Nat) (f : digit a i+1<base) :
    digit (a+base^i) j=if j=i then digit a i+1 else digit a j := by
  unfold digit at *
  induction i generalizing j a with
  | zero =>
    cases j with
    | zero => simp [base] at *;omega
    | succ j =>
      simp only [Nat.pow_zero,Nat.pow_succ',←Nat.div_div_eq_div_mul,
        Nat.succ_ne_zero,ite_false] at *
      rw [show (a+1)/base=a/base by simp [base] at *;omega]
  | succ i ih =>
    rw [Nat.pow_succ',←Nat.div_div_eq_div_mul] at f
    cases j with
    | zero => simp [Nat.pow_succ']
    | succ j =>
      simp only [Nat.pow_succ',←Nat.div_div_eq_div_mul,Nat.succ.injEq]
      rw [Nat.add_mul_div_left _ _ (by decide),ih _ _ f]

theorem small (t : Nat) (h : t<base) : ∀ i,digit (tape t) i≤t := by
  induction t with
  | zero => change ∀ i,digit 0 i≤0;simp [digit]
  | succ t ih =>
    intro i
    have low:=ih (show t<base by omega) ((spin start t).2/32)
    have hi:=ih (show t<base by omega) i
    unfold tape at *
    rw [next,charge,bump _ _ _ (by omega)]
    split <;> omega

theorem raised {t : Nat} (ht : t+1<base) (i : Nat) :
    digit (tape (t+1)) i=
      if i=compass t/32 then digit (tape t) i+1 else digit (tape t) i := by
  have h:=small t (by omega) (compass t/32)
  unfold tape compass at *
  rw [next,charge,bump _ _ _ (by omega)]
  split <;> simp_all

theorem monotone {t u : Nat} (bound : u<base) (e : t≤u) (i : Nat) :
    digit (tape t) i ≤ digit (tape u) i := by
  induction u with
  | zero => rw [show t=0 by omega];exact Nat.le_refl _
  | succ u ih =>
    by_cases f:t=u+1
    · rw [f];exact Nat.le_refl _
    have low:=ih (by omega) (by omega)
    rw [raised bound]
    split <;> omega

theorem used {t u : Nat} (bound : u<base) (e : t<u) :
    0<digit (tape u) (compass t/32) := by
  have h:=monotone bound e (compass t/32)
  rw [raised (by omega)] at h
  simp only [ite_true] at h
  omega

end Blank16
#print axioms Blank16.used
