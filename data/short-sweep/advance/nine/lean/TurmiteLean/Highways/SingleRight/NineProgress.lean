import TurmiteLean.Highways.SingleRight.FrontierProgress
import TurmiteLean.Highways.SingleRight.NineIndex
import TurmiteLean.Highways.SingleRight.Checked9

/-!
# Restricting the outstanding obligations to 571 and 31

This file uses the full blank-start proof for length 9. The first three
equivalences state precisely which obligations remain. The implications
from recorded entrances keep their outstanding hypotheses explicit.
-/
namespace TurmiteLean.Highways.SingleRight.Blank.AfterNine

open Compression

theorem additional (n : Nat) (h : n ∈ batch) : HasPeriod (n-2) (56*n-52) := by
  simp [batch] at h
  subst n
  exact ⟨_,_,Checked9.least⟩

theorem finite_iff :
    (∀ n, 7 ≤ n → HasPeriod (n-2) (predicted n)) ↔
    (∀ n ∈ outstanding, HasPeriod (n-2) (56*n-52)) :=
  Frontier.finite_iff.trans (Frontier.restrict (all := Frontier.outstanding) additional)

theorem first_iff :
    (¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → StandardPath n) ↔
    (∀ n ∈ low, StandardPath n) :=
  Frontier.first_iff.trans (Frontier.restrict (all := Frontier.low) (done := batch)
    (P := StandardPath) fun n h => translates (additional n h))

theorem least_first_iff :
    (¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → HasPeriod (n-2) (56*n-52)) ↔
    (∀ n ∈ low, HasPeriod (n-2) (56*n-52)) :=
  Frontier.least_first_iff.trans (Frontier.restrict (all := Frontier.low) additional)

theorem failure_location (n : Nat) (lo : 7 ≤ n)
    (fail : ¬ HasPeriod (n-2) (predicted n)) : n ∈ outstanding := by
  refine mem.mpr ⟨Frontier.failure_location n lo fail,?_⟩
  intro b
  have small : n < 65 := by simp [batch] at b; omega
  rw [Combined.ordinary_of_lt small] at fail
  exact fail (additional n b)

theorem verified (n : Nat) (lo : 7 ≤ n) (done : n ∉ outstanding) :
    HasPeriod (n-2) (predicted n) := by
  apply Classical.byContradiction
  exact fun fail => done (failure_location n lo fail)

theorem classification (observed : observations) (n : Nat) (lo : 7 ≤ n) :
    HasPeriod (n-2) (predicted n) := by
  by_cases a : n ∈ outstanding
  · have previous := (Frontier.mem.mp (mem.mp a).1).1
    have small := ((remaining_spec n).mp (Combined.remaining_of_mem previous)).1.2
    apply single_row Ledger.checked n lo small
    intro r hr eq
    exact observed r hr (by rwa [eq])
  exact verified n lo a

theorem iff_exception (observed : observations) (n : Nat) (lo : 7 ≤ n) :
    ¬ StandardPath n ↔ n = 65 ∨ n = 143 ∨ n = 283 := by
  rw [standard_iff lo (classification observed n lo)]
  omega

theorem least_first (observed : lowObservations) :
    ¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → HasPeriod (n-2) (56*n-52) := by
  apply least_first_iff.mpr
  intro n hn
  have h := (Frontier.low_mem.mp (List.mem_filter.mp hn).1)
  have h' := Combined.low_mem.mpr ⟨(Frontier.mem.mp h.1).1,h.2⟩
  obtain ⟨lo,hi⟩ := Combined.low_bounds h'
  rw [← Combined.ordinary_of_lt hi]
  apply single_row Ledger.checked n lo (by omega)
  intro r hr eq
  exact observed r hr (by rwa [eq])

end TurmiteLean.Highways.SingleRight.Blank.AfterNine
