import Joined

/-!
For every bridge from A to B, one extra pair before the bridge
can be absorbed by three pairs after it. Each interior choice
is recovered by the row turns, using exactly the same check as
the finite network. Prefix and suffix may use rigid edges.
-/

namespace Diagonal.Choice.Detour.Network.Joined

def Fixed (u z c v w : Nat) :=
  ∀ p n, Paths bank v w p n → Paths bank u z (c+p) n

def Moving (u z c v w : Nat) :=
  ∀ d p n, Paths bank v (d+w) p n → Paths bank u (d+z) (c+p) n

theorem stopFixed {u z} : Fixed u z 0 u z := by
  intro _ _ t; simpa using t

theorem stopMoving {u z} : Moving u z 0 u z := by
  intro _ _ _ t; simpa using t

theorem fixedStep {u z c v w y h p tag : Nat} {m : Bool}
    (r : Rule bank u v z w m c tag) (d : Nat) (mobile : m=true ∨ d=0)
    (t : Fixed v (d+w) p y h) : Fixed u (d+z) (c+p) y h := by
  intro l n e
  rw [Nat.add_assoc]
  exact onePath (lift r d mobile (t _ _ e))

theorem movingStep {u z c v w y h p tag : Nat}
    (r : Rule bank u v z w true c tag) (d : Nat)
    (t : Moving v (d+w) p y h) : Moving u (d+z) (c+p) y h := by
  intro x l n e
  rw [←Nat.add_assoc x,Nat.add_assoc c]
  have t' := t x l n e
  rw [←Nat.add_assoc x] at t'
  exact onePath (lift r (x+d) (Or.inl rfl) t')

/-- A has two encodings of the same separation. At the smallest width
only vertex 4 is needed. -/
def Front (z p n : Nat) :=
  Paths bank 4 (z+1) p n ∧ (0<z → Paths bank 16 z p n)

theorem startFront {z p n : Nat} (t : Paths bank 16 (z+3) p n) :
    Front z (32+p) n := by
  have mid := onePath (lift r37 z (Or.inl rfl) t)
  rw [show 32+p=16+(16+p) by omega]
  constructor
  · exact onePath (lift r5 z (Or.inl rfl) mid)
  · intro h
    have k := mid
    rw [show z+1=z-1+2 by omega] at k
    simpa only [show z-1+1=z by omega] using onePath (lift r39 (z-1) (Or.inl rfl) k)

theorem growFront {z p n : Nat} (t : Front (z+3) p n) :
    Front z (32+p) (2*n) := by
  have left := onePath (lift r56 z (Or.inl rfl) t.1)
  have right := onePath (lift r37 z (Or.inl rfl) (t.2 (by omega)))
  rw [show 32+p=16+(16+p) by omega,Nat.two_mul]
  constructor
  · exact forget (insert (lift r7 z (Or.inl rfl) left)
                    (single (lift r5 z (Or.inl rfl) right)) (by decide))
  · intro h
    rw [show z+1=z-1+2 by omega] at left right
    have out := forget (insert (lift r41 (z-1) (Or.inl rfl) left)
                    (single (lift r39 (z-1) (Or.inl rfl) right)) (by decide))
    simpa only [show z-1+1=z by omega] using out

theorem front {p n : Nat} (j z : Nat) (t : Paths bank 16 (z+3*(j+1)) p n) :
    Front z (32*(j+1)+p) (2^j*n) := by
  induction j generalizing z with
  | zero =>
    rw [Nat.pow_zero,Nat.one_mul]
    exact startFront t
  | succ j ih =>
    rw [show z+3*(j+1+1)=z+3+3*(j+1) by omega] at t
    rw [show 32*(j+1+1)+p=32+(32*(j+1)+p) by omega,Nat.pow_succ',Nat.mul_assoc]
    exact growFront (ih _ t)

/-- Both B interfaces carry a common surplus of at least two. -/
def Back (z p n : Nat) := Paths bank 60 (z+2) p n ∧ Paths bank 76 (z+2) p n

theorem growBack {z p n : Nat} (t : Back z p n) :
    Back (z+1) (32+p) (2*n) := by
  rw [show 32+p=16+(16+p) by omega,Nat.two_mul]
  constructor
  · have mid := forget (insert (lift r109 z (Or.inl rfl) t.2)
                       (single (lift r108 z (Or.inl rfl) t.1)) (by decide))
    exact onePath (lift r106 z (Or.inl rfl) mid)
  · have mid := forget (insert (lift r122 (z+1) (Or.inl rfl) t.2)
                       (single (lift r121 (z+1) (Or.inl rfl) t.1)) (by decide))
    exact onePath (lift r119 (z+1) (Or.inl rfl) mid)

theorem back {z p n : Nat} (j : Nat) (t : Back z p n) :
    Back (z+j) (32*j+p) (2^j*n) := by
  induction j with
  | zero => simpa using t
  | succ j ih =>
    rw [show 32*(j+1)+p=32+(32*j+p) by omega,Nat.pow_succ',Nat.mul_assoc]
    exact growBack ih

def Layout (r : Nat) :=
  ∃ p k z c t : Nat, r=3+p+32*(k+1)+c+t ∧ 6≤k ∧
    Fixed 1 0 p 4 1 ∧ Moving 16 (3*(k+1)) c 60 (z+2) ∧ Back z t 1

theorem reduce {P : Code → Prop} {n k : Nat} (e : Pack n P) (h : k≤n) : Pack k P := by
  obtain ⟨a,b,u⟩ := e
  exact ⟨fun i => a (Fin.castLE h i),fun _ => b _,fun _ _ eq =>
    by have e := congrArg Fin.val (u _ _ eq); exact Fin.ext e⟩

theorem repeat_layout {r : Nat} (layout : Layout r) (q : Nat) :
    Paths bank 1 0 (r+128*q-3) (64*16^q) := by
  obtain ⟨p,k,z,c,t,rfl,bound,pref,bridge,tail⟩ := layout
  have ret := (back (3*q) tail).1
  rw [show z+3*q+2=3*q+(z+2) by omega,Nat.mul_one] at ret
  have lifted := bridge (3*q) _ _ ret
  rw [show 3*q+3*(k+1)=0+3*(k+q+1) by omega] at lifted
  have endResult := pref _ _ (front (k+q) 0 lifted).1
  rw [show 3+p+32*(k+1)+c+t+128*q-3=p+(32*(k+q+1)+(c+(32*(3*q)+t))) by omega]
  apply reduce endResult
  rw [←Nat.pow_add,show (2:Nat)^(k+q+3*q)=2^k*16^q by
    rw [show k+q+3*q=k+4*q by omega,Nat.pow_add,Nat.pow_mul]]
  exact Nat.mul_le_mul_right _ (Nat.pow_le_pow_right (by decide : 0<(2:Nat)) bound)

end Diagonal.Choice.Detour.Network.Joined

