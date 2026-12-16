import Replay

/-!
At the beginning of the reference block the east sweep starts at (238,-239).
Use the coordinate 3x-|y+60| on the two return faces. At one expansion the
faces and vertex advance by 12 in this coordinate, while the east column
advances by six cells horizontally. The intervening wedge has constant count 4.
-/
namespace StripMotion.Triangle
open StripGeometry

set_option maxHeartbeats 4000000
def slope (z : Cell) := if z.2 ≥ -60 then 3*z.1-z.2-60 else 3*z.1+z.2+60

def usable (z : Cell) : Prop :=
  z.1 ≥ 220 ∨ (142 ≤ z.1 ∧ z.1 < 220 ∧ 414 ≤ slope z ∧ slope z ≤ 515)
instance (z : Cell) : Decidable (usable z) := by unfold usable; infer_instance

def gap (n : Nat) (p : Cell) : Prop :=
  p.1 < 220+6*(n:Int) ∧ 515+12*(n:Int)<slope p
instance (n : Nat) (z : Cell) : Decidable (gap n z) := by unfold gap; infer_instance

structure Cut where
  v : Int
  u : Int
  d : Int
  sv : -72 ≤ v ∧ v ≤ -70
  su : -2 ≤ u ∧ u ≤ -1
  sd : -126 ≤ d ∧ d ≤ -124

def std : Cut := ⟨-70,-1,-126,by decide,by decide,by decide⟩

inductive Part where
  | low | vert | high | down | inner | back
deriving DecidableEq,Repr

namespace Part

def has (q : Part) (c : Cut) (z : Cell) : Prop :=
  match q with
  | low => (220 ≤ z.1 ∧ z.2<c.v) ∨ (z.1<220 ∧ z.2<c.d)
  | high => (220 ≤ z.1 ∧ c.v+12≤z.2) ∨ (z.1<220 ∧ c.u+6≤z.2)
  | inner => z.1<220 ∧ c.d+6≤z.2 ∧ z.2<c.u
  | vert => 220≤z.1 ∧ c.v≤z.2 ∧ z.2<c.v+12
  | down => z.1<220 ∧ c.u≤z.2 ∧ z.2<c.u+6
  | back => z.1<220 ∧ c.d≤z.2 ∧ z.2<c.d+6

instance (q : Part) (c : Cut) (z : Cell) : Decidable (has q c z) := by
  cases q <;> unfold has <;> infer_instance

def last (q : Part) (n : Nat) : Nat :=
  match q with
  | low | high | inner => 0
  | _ => n

def delta (q : Part) (n i : Nat) : Cell :=
  match q with
  | low => (6*n, -6*n)
  | high => (6*n,6*n)
  | inner => (4*n,0)
  | vert => (6*n,-6*n+12*i)
  | down => (6*n-2*i,6*n-6*i)
  | back => (4*n+2*i,-6*i)

theorem one {p q : Part} {c : Cut} {z : Cell} (h : p.has c z) (g : q.has c z) :
    p=q := by
  have := c.su
  have := c.sd
  cases p <;> cases q <;> simp only [has] at h g <;> first | rfl | omega

theorem unique {q : Part} {n i j : Nat} (u : i≤q.last n) (v : j≤q.last n)
    (eq : q.delta n i=q.delta n j) : i=j := by
  cases q <;> simp only [last,delta,Prod.mk.injEq] at u v eq <;> omega
end Part

/-- Natural indexing from the inner vertex toward either outer corner. -/
inductive Lands (c : Cut) (n : Nat) (z : Cell) : Cell → Prop
  | low (h : Part.low.has c z) : Lands c n z (z.1+6*n,z.2-6*n)
  | high (h : Part.high.has c z) : Lands c n z (z.1+6*n,z.2+6*n)
  | inner (h : Part.inner.has c z) : Lands c n z (z.1+4*n,z.2)
  | vert (h : Part.vert.has c z) (i : Nat) (hi : i≤n) :
      Lands c n z (z.1+6*n,z.2-6*n+12*i)
  | up (h : Part.down.has c z) (i : Nat) (hi : i≤n) :
      Lands c n z (z.1+4*n+2*i,z.2+6*i)
  | dn (h : Part.back.has c z) (i : Nat) (hi : i≤n) :
      Lands c n z (z.1+4*n+2*i,z.2-6*i)

variable {c : Cut} {n : Nat} {z y p : Cell}

theorem Lands.change {y : Cell} (h : Lands c n z p) (a : p.1=y.1) (b : p.2=y.2) :
    Lands c n z y := (Prod.ext a b : p=y) ▸ h

theorem placed {q : Part} (h : q.has c z) (i : Nat) (hi : i ≤ q.last n) :
    Lands c n z (add z (q.delta n i)) := by
  cases q <;> simp only [Part.last,Part.delta,add] at hi ⊢
  · refine (Lands.low (n:=n) h).change ?_ ?_ <;> simp only <;> omega
  · refine (Lands.vert h i hi).change ?_ ?_ <;> simp only <;> omega
  · exact .high h
  · refine (Lands.up h (n-i) (by omega : n-i≤n)).change ?_ ?_ <;> simp only <;> omega
  · refine (Lands.inner (n:=n) h).change ?_ ?_ <;> simp only <;> omega
  · refine (Lands.dn h i hi).change ?_ ?_ <;> simp only <;> omega

theorem copies {q : Part} (h : q.has c z) (g : Lands c n z p) :
    ∃ i, i ≤ q.last n ∧ p=add z (q.delta n i) := by
  cases g with
  | low a | high a | inner a =>
    obtain rfl := Part.one h a
    exact ⟨0,by simp [Part.last],by apply Prod.ext <;> simp only [Part.delta, add] <;> omega⟩
  | vert a i hi | dn a i hi =>
    obtain rfl := Part.one h a
    exact ⟨i,hi,by apply Prod.ext <;> simp only [Part.delta, add] <;> omega⟩
  | up a i hi =>
    obtain rfl := Part.one h a
    exact ⟨n-i,by simp [Part.last],by apply Prod.ext <;> simp only [Part.delta, add] <;> omega⟩

theorem sameSide (h : Lands c n z p) : 220 ≤ z.1 ↔ 220+6*(n:Int) ≤ p.1 := by
  cases h <;> unfold Part.has at * <;> simp only <;> omega

theorem outside (u : usable z) (h : Lands c n z p) : ¬ gap n p := by
  intro hp
  have lo : z.1<220 := by have:=sameSide h; unfold gap at hp; omega
  have su:=c.su
  have sd:=c.sd
  unfold usable at u
  cases h <;> unfold Part.has at * <;> simp only [gap,slope] at u hp <;>
    split at u <;> split at hp <;> omega

theorem unique_source (a : Lands c n z p) (b : Lands c n y p) :
    z=y := by
  have side := (sameSide a).trans (sameSide b).symm
  have su:=c.su
  have sd:=c.sd
  generalize e : p = r at b
  have x := congrArg Prod.fst e
  have v := congrArg Prod.snd e
  clear e
  cases a <;> cases b <;> unfold Part.has at * <;>
    simp only at x v <;> apply Prod.ext <;> omega

end StripMotion.Triangle

