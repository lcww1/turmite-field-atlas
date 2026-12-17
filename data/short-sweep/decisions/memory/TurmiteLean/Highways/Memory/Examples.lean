import TurmiteLean.Highways.Memory.Remote
import TurmiteLean.Highways.LLRLLR
import TurmiteLean.Parity.History

/-!
# Two applications to literal walks from blank
-/

namespace TurmiteLean.Highways.Memory

private theorem agree (t : Nat) : walk llrr blank t = ofParity (Parity.W Parity.blank t) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [walk,ih,← ofParity_step];rfl

/-- Infinite blank LLRR returns from the pinned parity library. -/
theorem llrr_recurrent : Recurrent llrr blank (0,0) := by
  intro n
  let t := Parity.returnTime Parity.blank Parity.blank_blockAligned.finiteRotorSupport n
  refine ⟨t,Parity.returnTime_ge _ _ n,?_⟩
  unfold pos
  rw [agree]
  exact (Parity.blank_returns n).1.1

theorem llrr_remote (D N : Nat) (cs : List Cell) : Remote llrr blank D N cs := by
  apply remote_feedback (by unfold Mixed llrr;decide) (valid_blank _) paint_blank _ D N cs
  intro highway
  exact recurrent_excludes_translated_tail _ _ llrr_recurrent ((translatedTail_iff _ _).mpr highway)

namespace Period18

open LLRLLR

private theorem sw_equiv (c : Cell) : southwest 1 c = shift (-1,-1) c := by
  apply Prod.ext <;> simp [southwest,shift] <;> omega

set_option maxHeartbeats 1200000 in
private theorem repeat18 (suffix : List Rotor) :
    Repeats (rule suffix) blank 55 18 (-1,-1) := by
  intro t ht
  have he := (exact_trace_onset suffix 55).mpr (Nat.le_refl _) t ht
  simp only [translate,trace,State.observe,Reading.mk.injEq,sw_equiv] at he
  simp only [pos,dir,old,walk_blank]
  exact he

private def record (t : Nat) : Reading :=
  if t < 73 then (PrefixCertificate.sample pattern.opening t).observe
  else translate 1 (PrefixCertificate.sample pattern.opening (t-18)).observe

private theorem recorded (suffix : List Rotor) (t : Nat) (ht : t < 91) :
    record t = (walk (rule suffix) blank t).observe := by
  rw [walk_blank]
  change record t = trace suffix t
  unfold record
  split <;> rename_i h
  · exact (PrefixCertificate.initial_trace checked suffix (t:=t) h).symm
  · have he := (exact_trace_onset suffix 55).mpr (Nat.le_refl _) (t-18) (by omega)
    rw [Nat.sub_add_cancel (by omega)] at he
    rw [he]
    exact congrArg (translate 1)
      (PrefixCertificate.initial_trace checked suffix (t:=t-18)
        (show t-18 < 73 by omega)).symm

private theorem encoded (suffix : List Rotor) (D t : Nat) (ht : t < 91) (hd : D ≤ t) :
    Miss record D t ↔ LongRead (rule suffix) blank D t := by
  rw [← miss_iff hd]
  unfold Miss
  rw [recorded suffix t ht]
  apply and_congr_right
  intro _
  apply forall_congr'
  intro j
  rw [recorded suffix _ (show t-(j.val+1)<91 by omega)]

set_option maxRecDepth 16384
set_option maxHeartbeats 5000000

private theorem passes : ∀ j : Fin 18, ¬ Miss record 16 (55+16+j.val) := by decide +kernel

private theorem fails : Miss record 15 (55+15+3) := by decide +kernel

/-- Every literal extension of LLRLLR has exact least eventual window 16. -/
theorem exact_window (suffix : List Rotor) (D : Nat) :
    (∃ N, ShortAfter (rule suffix) blank D N) ↔ 16 ≤ D := by
  constructor
  · rintro ⟨n,short⟩
    apply Nat.le_of_not_lt
    intro hlt
    have hno := (one_window_iff (repeat18 suffix) (by decide) 15).mp
      ⟨n,short_mono short (by omega)⟩ ⟨3,by decide⟩
    exact hno ((encoded suffix 15 73 (by decide) (by decide)).mp fails)
  · intro h
    have short : ∃ n, ShortAfter (rule suffix) blank 16 n := by
      apply (one_window_iff (repeat18 suffix) (by decide) 16).mpr
      intro j hj
      exact passes j ((encoded suffix 16 _ (by omega) (by omega)).mpr hj)
    obtain ⟨n,hn⟩ := short
    exact ⟨n,short_mono hn h⟩

end Period18
end TurmiteLean.Highways.Memory
