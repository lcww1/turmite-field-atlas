import TurmiteLean.Highways.PrefixCertificate

/-!
# The blank highway shared by every extension of LLRLLR

The literal blank trajectory translates by (−1,−1) in 18 steps.
The shared certificate checker computes the sites read during one block and their
forward translates from the rule. The onset checks distinguish position alone
from the full position, heading and old-symbol trace.
-/

namespace TurmiteLean.Highways.LLRLLR

def opening : List Rotor := [.left, .left, .right, .left, .left, .right]

def pattern : PrefixCertificate.Pattern where
  opening := ⟨opening, by decide⟩
  start := 55
  period := 18
  drift := (-1,-1)

def rule (suffix : List Rotor) : Word := pattern.word suffix

def trace (suffix : List Rotor) (t : Nat) : Reading := (orbit (rule suffix) t).observe

/-- Translation by k copies of the physical period displacement. -/
def southwest (k : Nat) (c : Cell) : Cell := (c.1 - k, c.2 - k)

def translate (k : Nat) (v : Reading) : Reading := { v with cell := southwest k v.cell }

private theorem shift_eq (k : Nat) (c : Cell) :
    PrefixCertificate.shift pattern.drift k c = southwest k c := by
  simp [PrefixCertificate.shift, pattern, southwest, Int.sub_eq_add_neg]

private theorem translate_eq (k : Nat) (v : Reading) :
    PrefixCertificate.translate pattern.drift k v = translate k v := by
  simp [PrefixCertificate.translate, translate, shift_eq]

-- All four finite obligations reduce inside Lean's kernel.
set_option maxRecDepth 8192

theorem checked : PrefixCertificate.Checked pattern := by decide +kernel

private theorem primitiveX : PrefixCertificate.PrimitiveX pattern := by decide +kernel
private theorem fullOnset : PrefixCertificate.StartsAt pattern id 55 := by decide +kernel
private theorem pathOnset : PrefixCertificate.StartsAt pattern Reading.cell 38 := by decide +kernel

/-- Every suffix shares the empty suffix's block, including heading and old symbol. -/
theorem blank_highway (suffix : List Rotor) (k j : Nat) (hj : j < 18) :
    trace suffix (55+18*k+j) = translate k (trace [] (55+j)) := by
  rw [← translate_eq]
  exact PrefixCertificate.blank_highway checked suffix k j hj

theorem same_trace_from_blank (a b : List Rotor) (t : Nat) : trace a t = trace b t :=
  PrefixCertificate.same_trace_from_blank checked a b t

theorem only_first_six_read (suffix : List Rotor) (t : Nat) : (trace suffix t).symbol < 6 :=
  PrefixCertificate.only_opening_read checked suffix t

theorem exact_trace_onset (suffix : List Rotor) (s : Nat) :
    (∀ t, s ≤ t → trace suffix (t+18) = translate 1 (trace suffix t)) ↔ 55 ≤ s := by
  simp only [← translate_eq]
  exact PrefixCertificate.exact_onset checked id fullOnset suffix s

theorem exact_path_onset (suffix : List Rotor) (s : Nat) :
    (∀ t, s ≤ t → (trace suffix (t+18)).cell = southwest 1 (trace suffix t).cell) ↔ 38 ≤ s := by
  simp only [← shift_eq]
  exact PrefixCertificate.exact_onset checked Reading.cell pathOnset suffix s

theorem period_multiple_of_eighteen (suffix : List Rotor) (s p : Nat) (dx : Int)
    (periodic : ∀ t, s ≤ t → (trace suffix (t+p)).cell.1 = (trace suffix t).cell.1 + dx) :
    18 ∣ p :=
  PrefixCertificate.period_dvd checked primitiveX suffix s p dx periodic

end TurmiteLean.Highways.LLRLLR
