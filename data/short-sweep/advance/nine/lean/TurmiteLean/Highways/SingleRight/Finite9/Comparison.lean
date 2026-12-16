import TurmiteLean.Highways.SingleRight.Finite9.Clip0
import TurmiteLean.Highways.SingleRight.Finite9.Clip1
import TurmiteLean.Highways.SingleRight.Finite9.Clip2
import TurmiteLean.Highways.SingleRight.Finite9.Clip3
import TurmiteLean.Highways.SingleRight.Finite9.Clip4
import TurmiteLean.Highways.SingleRight.Finite9.Clip5
import TurmiteLean.Highways.SingleRight.Finite9.Clip6
import TurmiteLean.Highways.SingleRight.FirstEvents

/-!
# Reconstruct the final 25,967 physical clocks before the certified phase

Each interval is anchored to the same proposed entry of the final part.
The last remaining step is to connect this entry to the blank prefix and
the later orbit to the protected strip.
-/
namespace TurmiteLean.Highways.SingleRight.Blank.Checked9

open KernelMachine Literal

theorem comparison (start : Exact 7 662 srCut9._entry) :
    ∀ t, 756289063 ≤ t → t < 756315030 →
      AtGates ⟨756289068,756289069,756289256⟩ (-2,2) t
        (orbit (word 7) t) (orbit (word 7) (t+452)) := by
  intro t lo hi
  by_cases a : t < 756293335
  · exact clip0 start t lo a
  by_cases b : t < 756297658
  · exact clip1 start t (by omega) b
  by_cases c : t < 756301930
  · exact clip2 start t (by omega) c
  by_cases d : t < 756306254
  · exact clip3 start t (by omega) d
  by_cases e : t < 756310522
  · exact clip4 start t (by omega) e
  by_cases f : t < 756314873
  · exact clip5 start t (by omega) f
  exact clip6 start t (by omega) hi

theorem with_prefix (start : Exact 7 662 srCut9._entry)
    (tail : Highway (fun i => orbit (word 7) (756315030+i)) 452 (-2,2)) :
    FirstEvents (orbit (word 7)) 452 (-2,2) ⟨756289068,756289069,756289256⟩ :=
  FirstEvents.of_interval (L := 756289063) (U := 756315030)
    (by decide) (by decide) (by decide) (by decide) (comparison start) tail

/-- The same least period at the earliest full event. -/
theorem shift_back
    (starts : FirstEvents (orbit (word 7)) 452 (-2,2) ⟨756289068,756289069,756289256⟩)
    (tail : Highway (fun i => orbit (word 7) (756315030+i)) 452 (-2,2)) :
    Highway (fun i => orbit (word 7) (756289256+i)) 452 (-2,2) := by
  have e : FullFrom (orbit (word 7)) 756289256 452 (-2,2) := starts.full
  refine ⟨tail.positive,tail.moving,⟨?_,?_,?_⟩,?_⟩
  · intro i _
    simpa only [Nat.add_assoc] using e.1.1 (756289256+i) (by omega)
  · intro i
    simpa only [Nat.add_assoc] using e.1.2 (756289256+i) (by omega)
  · intro i
    simpa only [Nat.add_assoc] using e.2 (756289256+i) (by omega)
  · intro start q D pos other
    apply tail.least start q D pos
    intro i hi
    have hit := other (25774+i) (by omega)
    dsimp only at hit ⊢
    rw [show 756289256+(25774+i+q) = 756315030+(i+q) by omega,
        show 756289256+(25774+i) = 756315030+i by omega] at hit
    exact hit

end TurmiteLean.Highways.SingleRight.Blank.Checked9
