import Palette
/-!
A small executable verifier for a finite reference lap.
Counts use three bits. All departures must read at most six, so
incrementing a packed digit cannot carry into another site.
-/
namespace StripMotion
open StripGeometry

structure Panel where
  west : Int
  south : Int
  width : Nat
  height : Nat

namespace Panel
variable (c : Panel)
def Inside (z : Cell) := c.west≤z.1 ∧ z.1<c.west+c.width ∧ c.south≤z.2 ∧ z.2<c.south+c.height
instance (z : Cell) : Decidable (c.Inside z) := by unfold Inside; infer_instance

def slot (z : Cell) := (z.1-c.west).toNat+c.width*(z.2-c.south).toNat

theorem separate {z y : Cell} (hz : c.Inside z) (hy : c.Inside y) (e : c.slot z=c.slot y) :
    z=y := by
  unfold Inside at hz hy
  unfold slot at e
  have left : (z.1-c.west).toNat<c.width := by omega
  have right : (y.1-c.west).toNat<c.width := by omega
  have dx := congrArg (fun a : Nat => a%c.width) e
  have dy := congrArg (fun a : Nat => a/c.width) e
  simp [Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt left,Nat.mod_eq_of_lt right] at dx
  have pos : 0 < c.width := by omega
  simp [Nat.add_mul_div_left _ _ pos,Nat.div_eq_of_lt left,Nat.div_eq_of_lt right] at dy
  exact Prod.ext (by omega) (by omega)

def cells : List Cell :=
  (List.range c.height).flatMap fun (j : Nat) => (List.range c.width).map fun (i : Nat) =>
    (c.west+i,c.south+j)

theorem covers {z : Cell} (h : c.Inside z) : z∈c.cells := by
  unfold cells
  apply List.mem_flatMap.mpr
  unfold Inside at h
  refine ⟨(z.2-c.south).toNat,List.mem_range.mpr (by omega),List.mem_map.mpr ?_⟩
  exact ⟨(z.1-c.west).toNat,List.mem_range.mpr (by omega),Prod.ext (by simp;omega) (by simp;omega)⟩

def digit (code i : Nat) := (code / 8^i)%8

theorem digit_bump (code i j : Nat) (h : digit code i < 7) :
    digit (code+8^i) j=if j=i then digit code i+1 else digit code j := by
  unfold digit at *
  induction i generalizing j code with
  | zero =>
    cases j with
    | zero => simp;omega
    | succ j =>
      simp only [Nat.pow_zero,Nat.pow_succ',←Nat.div_div_eq_div_mul,Nat.succ_ne_zero,ite_false] at *
      rw [show (code+1)/8=code/8 by simp at h;omega]
  | succ i ih =>
    rw [Nat.pow_succ',←Nat.div_div_eq_div_mul] at h
    cases j with
    | zero => simp [Nat.pow_succ']
    | succ j =>
      simp only [Nat.pow_succ',←Nat.div_div_eq_div_mul,Nat.succ.injEq]
      rw [Nat.add_mul_div_left _ _ (by omega),ih _ _ h]

def decode (code : Nat) : Board Nat :=
  fun z => if c.Inside z then digit code (c.slot z) else 0

theorem decode_bump (code : Nat) {z : Cell} (hz : c.Inside z)
    (hv : digit code (c.slot z) < 7) :
    c.decode (code+8^(c.slot z)) = write (c.decode code) z (digit code (c.slot z)+1) := by
  funext y
  by_cases h : c.Inside y
  · have iff : c.slot y=c.slot z ↔ y=z := ⟨c.separate h hz, fun eq => eq ▸ rfl⟩
    simp [write,decode,h,digit_bump _ _ _ hv,iff]
  · have neq : y≠z := by intro e;subst y;exact h hz
    simp [write,decode,h,neq]
end Panel

structure Packed where
  head : Pose
  code : Nat
deriving DecidableEq

namespace Packed
def inflate (c : Panel) (s : Packed) : State Nat := ⟨s.head,c.decode s.code⟩

def replay (c : Panel) (v : Table) (bound : Nat) (accept : Cell → Bool) :
    Nat → Packed → Option Packed
  | 0,s => some s
  | n+1,s =>
    let z:=s.head.loc
    let i:=c.slot z
    let digit:=Panel.digit s.code i
    if accept z && decide (c.Inside z) && decide (digit≤bound) then
      let d := turn (v digit) s.head.dir
      replay c v bound accept n ⟨⟨add z d,d⟩,s.code+8^i⟩
    else none

theorem sound {c : Panel} {v u : Table} {bound : Nat} {accept : Cell → Bool}
    (low : bound<7) (compatible : ∀ n,n≤bound → u n = v n)
    {s t : Packed} {n : Nat} (ok : replay c v bound accept n s=some t) :
    run (raw u) (inflate c s) n=inflate c t ∧
    Within (raw u) (fun z=>accept z=true) (inflate c s) n := by
  induction n generalizing s with
  | zero =>
    simp [replay] at ok
    subst t
    exact ⟨rfl,fun i h => by omega⟩
  | succ n ih =>
    simp only [replay] at ok
    split at ok <;> try contradiction
    rename_i guard
    simp only [Bool.and_eq_true,decide_eq_true_eq] at guard
    obtain ⟨⟨here,inside⟩,limit⟩:=guard
    obtain ⟨endp,all⟩:=ih ok
    have hs : step (raw u) (inflate c s) =
        inflate c ⟨⟨add s.head.loc (turn (v (Panel.digit s.code (c.slot s.head.loc))) s.head.dir),
          turn (v (Panel.digit s.code (c.slot s.head.loc))) s.head.dir⟩,
          s.code+8^c.slot s.head.loc⟩ := by
      have old : c.decode s.code s.head.loc=Panel.digit s.code (c.slot s.head.loc) := by
        simp [Panel.decode,inside]
      simp only [step,inflate,raw,old,compatible _ limit,c.decode_bump s.code inside (by omega)]
    constructor
    · rw [run,hs]
      exact endp
    · intro j hj
      cases j with
      | zero => exact here
      | succ j =>
        rw [run,hs]
        exact all j (by omega)

end Packed
end StripMotion
#print axioms StripMotion.Packed.sound
