import Axis
/- Conservation tests for a proposed home board. The enumeration need only
   cover the nonzero FINAL digits. Earlier visits outside the list are allowed. -/
namespace Residues
open West Flow Paint Axis
abbrev XY := Int × Int
def loc (p : Pose) : XY := (p.1,p.2.1)
def covers (b : Board) (L : List XY) := ∀ z : XY, z ∉ L → b z.1 z.2 = 0
def score (w : XY → Nat → Int) (b : Board) (L : List XY) :=
  (L.map fun z => w z (b z.1 z.2)).sum

variable {p : Pose} {b : Board} {L : List XY} {w : XY → Nat → Int}
theorem stable {z : XY} (h : z ≠ loc p) :
    update b p z.1 z.2 = b z.1 z.2 := by
  have ne : ¬ (z.1=p.1 ∧ z.2=p.2.1) := fun e => h (Prod.ext e.1 e.2)
  simp [update,put,ne]

theorem off (h : loc p ∉ L) : score w (update b p) L = score w b L := by
  unfold score
  congr 1
  apply List.map_congr_left
  intro z m
  rw [stable (show z ≠ loc p from fun e => h (e ▸ m))]

theorem onSite (d : L.Nodup) (m : loc p ∈ L) :
    score w (update b p) L - score w b L =
      w (loc p) ((val b p+1)%10) - w (loc p) (val b p) := by
  induction L with
  | nil => simp at m
  | cons z L ih =>
    obtain ⟨absent,du⟩ := List.nodup_cons.mp d
    change w z (update b p z.1 z.2) + score w (update b p) L -
      (w z (b z.1 z.2) + score w b L) = _
    by_cases e : z=loc p
    · subst z
      rw [off absent]
      change w (loc p) (val (update b p) p) + _ - (w (loc p) (val b p) + _) = _
      rw [change]
      omega
    · rw [stable e]
      have := ih du ((List.mem_cons.mp m).resolve_left (Ne.symm e))
      omega

theorem before (m : loc p ∈ L) (s : covers (update b p) L) : covers b L := by
  intro z absent
  have a := s z absent
  rwa [stable (show z≠loc p from fun e => absent (e.symm ▸ m))] at a

def law (w : XY → Nat → Int) (φ : Pose → Int) (n : Int) :=
  (∀ z, w z 0=0) ∧
  ∀ p, legal p → ∀ c : Nat, c<10 →
    (w (loc p) ((c+1)%10) - w (loc p) c)%n=(φ (nextPose p c)-φ p)%n

theorem invariant {φ : Pose → Int} {n : Int} (good : law w φ n)
    (r : Reach b p) (d : L.Nodup) (s : covers b L) :
    score w b L % n = (φ p - φ H) % n := by
  induction r generalizing L with
  | origin =>
    have zero : score w (fun _ _ => 0) L = 0 := by
      clear d s
      induction L with
      | nil => rfl
      | cons z L ih => change w z 0 + score w (fun _ _ => 0) L = _;rw [good.1,ih,Int.add_zero]
    rw [zero,Int.sub_self]
  | @step a q reach ih =>
    have aux : ∀ K : List XY, K.Nodup → covers (update a q) K → loc q ∈ K →
        score w (update a q) K % n = (φ (F a q)-φ H)%n := by
      intro K nd cov mem
      have prev := ih nd (before mem cov)
      have diff := good.2 q (colours reach).1 (val a q) (smallDigits reach _ _)
      rw [← onSite nd mem] at diff
      have step : ((score w (update a q) K - score w a K)%n + score w a K % n)%n = ((φ (nextPose q (val a q))-φ q)%n + (φ q - φ H)%n)%n := by rw [diff,prev]
      rw [← Int.add_emod,← Int.add_emod] at step
      rw [Int.sub_add_cancel,show φ (nextPose q (val a q)) - φ q + (φ q - φ H) = φ (nextPose q (val a q))-φ H by omega] at step
      exact step
    by_cases m : loc q ∈ L
    · exact aux L d s m
    · have ext : covers (update a q) (loc q :: L) :=
        fun z e => s z (fun h => e (List.mem_cons_of_mem _ h))
      have result := aux _ (List.nodup_cons.mpr ⟨m,d⟩) ext (by simp)
      change (w (loc q) (update a q (loc q).1 (loc q).2) + score w (update a q) L)%n = _ at result
      rwa [s _ m,good.1,Int.zero_add] at result

def alt (z : XY) (c : Nat) : Int := if (z.1+z.2)%2=0 then c else -(c:Int)
def rowW (y : Int) (z : XY) (c : Nat) := if z.2=y then alt z c else 0
def colW (x : Int) (z : XY) (c : Nat) := if z.1=x then alt z c else 0
def localW (x y : Int) (z : XY) (c : Nat) : Int :=
  (if z.1>x ∧ z.2=y then (c:Int) else 0) +
  (if z.1=x ∧ z.2>y then (c:Int) else 0) +
  (if z.1=x ∧ z.2=y then
    (if (x+y)%2=0 then (c:Int) else 0) + (leftPrefix c : Int)
   else 0)

theorem rowLaw (y : Int) : law (rowW y) (hr y) 10 := by
  refine ⟨fun z => by simp [rowW,alt],?_⟩
  intro p h c small
  have a := (balance p c 0 y h).2.1
  simp only [rowW,alt,loc,row] at *
  by_cases f : p.2.1=y <;> by_cases g : (p.1+p.2.1)%2=0 <;> simp only [f,g,ite_true,ite_false] at a ⊢ <;> omega

theorem colLaw (x : Int) : law (colW x) (fun p => - vc x p) 10 := by
  refine ⟨fun z => by simp [colW,alt],?_⟩
  intro p h c small
  have a := (balance p c x 0 h).2.2
  simp only [colW,alt,loc,col] at *
  by_cases f : p.1=x <;> by_cases g : (p.1+p.2.1)%2=0 <;> simp only [f,g,ite_true,ite_false] at a ⊢ <;> omega

theorem localLaw (x y : Int) :
    law (localW x y) (fun p => (pending x y p : Int)) 2 := by
  refine ⟨fun z => by simp [localW,leftPrefix],?_⟩
  intro p h c small
  have a := parity p c x y h
  have t := left_count c small
  simp only [localW,loc,delta] at *
  by_cases here : p.1=x ∧ p.2.1=y
  · by_cases l : 1≤c ∧ c≤4 <;> by_cases k : (x+y)%2=0 <;>
      simp [here,l,k] at a t ⊢ <;> omega
  · by_cases e : p.1>x ∧ p.2.1=y <;> by_cases u : p.1=x ∧ p.2.1>y <;>
      simp [here,e,u] at a ⊢ <;> (first | omega | split at a <;> omega)

theorem tests (x y : Int) (r : Reach b H) (d : L.Nodup) (s : covers b L) :
    score (rowW y) b L % 10 = 0 ∧ score (colW x) b L % 10 = 0 ∧
    score (localW x y) b L % 2 = 0 := by
  exact ⟨by simpa using invariant (rowLaw y) r d s,
    by simpa using invariant (colLaw x) r d s,
    by simpa using invariant (localLaw x y) r d s⟩
#print axioms tests
end Residues
