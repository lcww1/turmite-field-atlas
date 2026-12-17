import TurmiteLean.Highways.Memory.Repeat
import TurmiteLean.Highways.Memory.Bound
import TurmiteLean.Highways.Recurrence

/-!
# The memory criterion and exact test on a certified highway
-/

namespace TurmiteLean.Highways.Memory

variable {w : Word} {s : State} {D N p A : Nat} {v : Cell}

theorem Highway.of_memory (hw : Mixed w) (hv : Valid w s)
    (h : BoundedMemory w s) : Highway w s := by
  obtain ⟨_,_,h⟩ := h
  obtain ⟨a,p,v,hp,ne,_,r⟩ := short_implies_repeat hw hv h
  exact ⟨a,p,v,hp,ne,r.translates⟩

theorem Highway.memory (h : Highway w s) (paint : Painted s) :
    BoundedMemory w s := by
  obtain ⟨_,p,v,hp,ne,tr⟩ := h
  obtain ⟨a,_,short⟩ := short_of_translation paint tr hp ne
  exact ⟨horizon p v,a,short⟩

/-- Main criterion. Mixed literal rule, any legitimate finite seed, any pose.
Only the forward implication from a highway requires finite support. -/
theorem highway_iff_memory (hw : Mixed w) (hv : Valid w s) (paint : Painted s) :
    Highway w s ↔ BoundedMemory w s :=
  ⟨fun h => h.memory paint,Highway.of_memory hw hv⟩

theorem highway_iff_full_repeat (hw : Mixed w) (hv : Valid w s) (paint : Painted s) :
    Highway w s ↔ ∃ a p v, 0 < p ∧ v ≠ (0,0) ∧ Repeats w s a p v := by
  constructor
  · intro h
    obtain ⟨_,_,short⟩ := h.memory paint
    obtain ⟨a,p,v,hp,ne,_,r⟩ := short_implies_repeat hw hv short
    exact ⟨a,p,v,hp,ne,r⟩
  · rintro ⟨a,p,v,hp,ne,r⟩
    exact ⟨a,p,v,hp,ne,r.translates⟩

theorem translatedTail_iff (w : Word) (s : State) :
    TranslatedTail (pos w s) ↔ Highway w s := by
  constructor
  · rintro ⟨a,p,hp,d,hd,r⟩
    refine ⟨a,p,d,hp,hd,fun t ht => ?_⟩
    let k := (t-a)/p
    let j := (t-a)%p
    have hj : j < p := Nat.mod_lt _ hp
    have he : p*k + j = t-a := Nat.div_add_mod _ _
    have e1 := r k j hj
    have e2 := r (k+1) j hj
    rw [Nat.mul_succ,show a+(p*k+p)+j=t+p by omega] at e2
    rw [show a+p*k+j=t by omega] at e1
    rw [e2,e1]
    apply Prod.ext <;> simp [shift,PrefixCertificate.shift,Int.add_mul,Int.add_assoc]
  · rintro ⟨a,p,v,hp,ne,tr⟩
    apply translatedTail_of_lag _ a p v hp ne
    intro t ht
    rw [tr t ht]
    simp [shift,PrefixCertificate.shift]

/-- The criterion directly on the established blank orbit and translated-tail definition. -/
theorem blank_iff (hw : Mixed w) :
    TranslatedTail (fun t => (orbit w t).cell) ↔
      ∃ D N : Nat, ∀ t : Nat, N ≤ t → (orbit w t).read ≠ 0 →
      ∃ j : Nat, j < t ∧ t ≤ j+D ∧ (orbit w j).cell = (orbit w t).cell := by
  have h := (translatedTail_iff w blank).trans (highway_iff_memory hw (valid_blank w) paint_blank)
  simp only [BoundedMemory,ShortAfter,LongRead,pos,old,walk_blank] at h
  have pe : (fun t => (orbit w t).cell) = pos w blank := by
    funext t; simp only [pos,walk_blank]
  rw [pe,h]
  constructor
  · rintro ⟨d,n,h⟩
    refine ⟨d,n,fun t ht hr => ?_⟩
    apply Classical.byContradiction
    intro hex
    exact h t ht ⟨hr,fun j hj he eq => hex ⟨j,hj,he,eq⟩⟩
  · rintro ⟨d,n,h⟩
    refine ⟨d,n,fun t ht long => ?_⟩
    obtain ⟨j,hj,le,he⟩ := h t ht long.1
    exact long.2 j hj le he

/-- Beyond a full D-step window, a long read repeats in both directions. -/
theorem long_periodic (h : Repeats w s A p v) {t : Nat} (ht : A+D ≤ t) :
    LongRead w s D (t+p) ↔ LongRead w s D t := by
  obtain ⟨hc,_,hr⟩ := h t (by omega)
  unfold LongRead
  rw [hr,hc]
  constructor
  · rintro ⟨ne,hp⟩
    refine ⟨ne,fun j hj hle eq => ?_⟩
    apply hp (j+p) (by omega) (by omega)
    rw [(h j (by omega)).1,eq]
  · rintro ⟨ne,hp⟩
    refine ⟨ne,fun j hj hle eq => ?_⟩
    apply hp (j-p) (by omega) (by omega)
    apply shift_injective v
    rw [← (h (j-p) (by omega)).1,Nat.sub_add_cancel (by omega),eq]

/-- Callers can check one finite window to determine any candidate D exactly. -/
theorem one_window_iff (h : Repeats w s A p v) (hp : 0 < p) (D : Nat) :
    (∃ N, ShortAfter w s D N) ↔ ∀ j : Fin p, ¬ LongRead w s D (A+D+j.val) := by
  constructor
  · rintro ⟨n,hn⟩ j hj
    have unb : ∀ k, ∃ t, k ≤ t ∧ A+D ≤ t ∧ LongRead w s D t := by
      intro k
      induction k with
      | zero => exact ⟨_,Nat.zero_le _,by omega,hj⟩
      | succ k ih =>
        obtain ⟨t,ht,ht',hL⟩ := ih
        exact ⟨t+p,by omega,by omega,(long_periodic h ht').mpr hL⟩
    obtain ⟨t,ht,_,hL⟩ := unb n
    exact hn t ht hL
  · intro window
    refine ⟨A+D,?_⟩
    intro t
    induction t using Nat.strongRecOn with
    | ind t ih =>
      intro ht ht'
      by_cases lt : t < A+D+p
      · apply window ⟨t-(A+D),by omega⟩
        simpa only [Nat.add_sub_of_le ht] using ht'
      · apply ih (t-p) (by omega) (by omega)
        apply (long_periodic h (by omega : A+D ≤ t-p)).mp
        rwa [Nat.sub_add_cancel (by omega)]

/-- Finite formulation for a position/colour trace, including the boundary lag D. -/
def Miss (f : Nat → Reading) (D t : Nat) : Prop :=
  (f t).symbol ≠ 0 ∧ ∀ j : Fin D, (f (t-(j.val+1))).cell ≠ (f t).cell

instance (f : Nat → Reading) (D t : Nat) : Decidable (Miss f D t) := by
  unfold Miss
  infer_instance

theorem miss_iff {t : Nat} (h : D ≤ t) :
    Miss (fun i => (walk w s i).observe) D t ↔ LongRead w s D t := by
  constructor
  · rintro ⟨ne,hne⟩
    refine ⟨ne,fun j hj hle => ?_⟩
    have he := hne ⟨t-j-1,by omega⟩
    change pos w s (t-(t-j-1+1)) ≠ pos w s t at he
    rwa [show t-(t-j-1+1)=j by omega] at he
  · rintro ⟨ne,hne⟩
    exact ⟨ne,fun j => hne (t-(j.val+1)) (by omega) (by omega)⟩

theorem short_mono {d : Nat} (h : ShortAfter w s D N) (hd : D ≤ d) :
    ShortAfter w s d N := by
  intro t ht hl
  exact h t ht ⟨hl.1,fun j hj hle => hl.2 j hj (by omega)⟩

end TurmiteLean.Highways.Memory
