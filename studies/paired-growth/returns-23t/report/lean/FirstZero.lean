import Saved20
namespace FirstZero
open West Flow Paint Axis Passage Nested MapCheck Saved20
variable {a : Board} {n : Nat}

/-- An arbitrary protected family whose accessible sites all start at 5
    or above. The first switch reads zero, even after intervening writes. -/
theorem right {U A : Region} (r : Reach a H) (g : Closed a U) (m : paired U)
    (s : Upper U A) (rightOnly : ∀ p, candidate U A p → 5 ≤ val a p)
    (f : first a U n) : val (atMove a n).1 (atMove a n).2=0 := by
  have high := rightOnly _ (candidateAt r g m s f)
  obtain ⟨_,⟨q,mem,eq⟩,possible⟩ := port r g f
  have keep0 := f.1 n (Nat.le_refl _) q mem
  rw [atCell eq,atCell eq] at keep0
  unfold instant at possible
  unfold left at keep0
  omega

/-- Physical conclusion for the packed 20-trillion table. Only its guarded
    digits are prescribed. Neither the other digits nor the cutoff time
    occurs in the hypotheses. -/
theorem saved (r : Reach a H) (fit : fits field a)
    (f : first a (guard field) n) :
    let p := (atMove a n).2
    0≤p.2.1 ∧ candidate (guard field) (area field) p ∧
    val (atMove a n).1 p=0 ∧
    ∃ i m, i<m ∧ m<n ∧ (atMove a i).2=p ∧ (atMove a m).2=H := by
  have g := closed verified fit
  have h := mirrored verified
  have s := upperCheck verified
  exact ⟨above r h f,candidateAt r g h s f,
         right r g h s (fun _ c => (bounded verified fit c).1) f,
         separated r fit f⟩
#print axioms right
#print axioms saved
end FirstZero
