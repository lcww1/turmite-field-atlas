import Forced30

/- Liam Welsh. Up to a first change, a chain is traversed in order.
   Every site count is by cell. The ant is poised to read q next.
   No global recurrence or bound on the length of the chain is assumed. -/
namespace Chains31
open West Flow Paint Read30 Budget27 Forced30
variable {a b : Board} {p q u v : Pose} {l : List Pose}

def Only (u : Pose) (xs : List Pose) := ∀ z ∈ xs, same u z → z = u

/-- Count arrivals inclusive of the current pose at the destination.
    There is no visit at the destination without the source, and conversely.
    This strengthens the one-sided count to an equality. -/
theorem balance (edge : Arrow a p u v) (w : Steps a p b q l)
    (ok : ∀ z ∈ l, legal z) (src : Only u l) (dst : Only v (q::l))
    (safe : visits u l < due (val a u)) :
    visits u l = visits v (q::l) := by
  induction w with
  | start =>
    have h := edge.away
    unfold same at h
    simp [visits,h]
  | @more c z l prev ih =>
    have lt : visits u l < due (val a u) := by rw [visits] at safe; omega
    have before := ih (fun x h => ok x (List.mem_cons_of_mem _ h))
      (fun x h => src x (List.mem_cons_of_mem _ h))
      (fun x h => dst x (List.mem_cons_of_mem _ h)) lt
    have arrow : F c u = v := by
      rw [←edge.next]
      apply Paint.keep
      rw [written prev edge.digit]
      exact (Frozen30.digit edge.digit (Nat.le_of_lt lt)).mpr lt
    have matchEdge : same u z ↔ same v (F c z) := by
      constructor
      · intro h
        rw [src z (by simp) h,arrow]
        exact ⟨rfl,rfl⟩
      · intro h
        have eq := dst _ (by simp) h
        have a := Paint.inject c edge.legalFrom (ok z (by simp)) (arrow.trans eq.symm)
        rw [a]
        exact ⟨rfl,rfl⟩
    unfold same at matchEdge
    simp only [visits,matchEdge] at before ⊢
    omega

variable {S : Pose → Prop}

/-- The family protects the designated headings only up to this read.
    The cost threshold excludes any earlier switch in the family. -/
structure Prefix (S : Pose → Prop) (a : Board) (p : Pose) (b : Board)
    (q : Pose) (l : List Pose) : Prop where
  walk : Steps a p b q l
  legalSteps : ∀ z ∈ l, legal z
  only : ∀ z, S z → Only z (q::l)
  safe : ∀ z, S z → visits z l < due (val a z)

/-- Nonempty chain in the initial field, excluding entry to the starting cell. -/
inductive Chain (S : Pose → Prop) (a : Board) (p : Pose) : Pose → Pose → Prop where
  | edge {u v : Pose} (hu : S u) (hv : S v) (arrow : Arrow a p u v) : Chain S a p u v
  | snoc {u v z : Pose} (rest : Chain S a p u v)
      (hv : S v) (hz : S z) (arrow : Arrow a p v z) : Chain S a p u z

variable (window : Prefix S a p b q l)
include window

theorem upstream (path : Chain S a p u v) :
    visits v (q::l) ≤ visits u l := by
  have step : ∀ {x y}, S x → S y → Arrow a p x y → visits x l = visits y (q::l) := by
    intro x y hx hy e
    exact balance e window.walk window.legalSteps
      (fun z h => window.only _ hx z (List.mem_cons_of_mem _ h)) (window.only _ hy)
      (window.safe _ hx)
  induction path with
  | edge hu hv e => exact Nat.le_of_eq (step hu hv e).symm
  | snoc rest hv hz e ih =>
    rw [←step hv hz e]
    rw [visits] at ih
    omega

theorem noCycle (cycle : Chain S a p q q) : False := by
  have h := upstream window cycle
  simp [visits] at h
  omega

/-- At q's arrival every site strictly downstream has had exactly as many
    departures as q. In particular, visits to later cells cannot be skipped. -/
theorem downstream (path : Chain S a p q v) : visits v l = visits q l := by
  have eq : ∀ {x y}, S x → S y → Arrow a p x y → Chain S a p q y →
      visits y l = visits x l := by
    intro x y hx hy e ch
    have m := balance e window.walk window.legalSteps
      (fun z h => window.only _ hx z (List.mem_cons_of_mem _ h)) (window.only _ hy)
      (window.safe _ hx)
    have miss : ¬same y q := by
      intro h
      have samePose := window.only _ hy _ (by simp) h
      rw [←samePose] at ch
      exact noCycle window ch
    unfold same at miss
    rw [visits,ite_eq_right miss,Nat.add_zero] at m
    exact m.symm
  induction path with
  | edge hu hv e => exact eq hu hv e (.edge hu hv e)
  | snoc rest hv hz e ih => exact (eq hv hz e (.snoc rest hv hz e)).trans ih

/-- The first switch is the earliest minimum of the original costs on
    its whole chain. Ties upstream are forbidden and ties downstream are fine. -/
theorem earliestMinimum (now : visits q l + 1 = due (val a q)) :
    (∀ z, S z → Chain S a p z q → due (val a q) < due (val a z)) ∧
    (∀ z, S z → Chain S a p q z → due (val a q) ≤ due (val a z)) := by
  constructor
  · intro z hz ch
    have h := upstream window ch
    simp [visits] at h
    have g := window.safe z hz
    omega
  · intro z hz ch
    have h := downstream window ch
    have g := window.safe z hz
    omega

#print axioms balance
#print axioms earliestMinimum
end Chains31
