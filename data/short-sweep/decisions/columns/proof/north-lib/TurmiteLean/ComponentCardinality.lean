import TurmiteLean.SequentialRepairing

namespace TurmiteLean
namespace ComponentCardinality

noncomputable def count (A : Type u) (finite : FinitePorts A) : Nat :=
  Classical.choose (finite_cardinality_exists finite)
theorem count_spec (A : Type u) (finite : FinitePorts A) : HasCardinality A (count A finite) :=
  Classical.choose_spec (finite_cardinality_exists finite)
theorem count_eq {A : Type u} (finite : FinitePorts A) {n : Nat} (h : HasCardinality A n) : count A finite = n :=
  cardinality_unique (count_spec A finite) h

theorem finite_image {A : Type u} {B : Type v} (finite : FinitePorts A) (f : A → B)
    (onto : ∀ b, ∃ a, f a = b) : FinitePorts B := by
  obtain ⟨xs,hxs⟩ := finite
  refine ⟨xs.map f,?_⟩
  intro b; obtain ⟨a,rfl⟩ := onto b
  exact List.mem_map.mpr ⟨a,hxs a,rfl⟩

theorem finite_injection {A : Type u} {B : Type v} (finite : FinitePorts B) (f : A → B)
    (inj : ∀ a b, f a = f b → a = b) : FinitePorts A := by
  classical
  obtain ⟨ys,covers⟩ := finite
  let pre (b : B) : Option A := if h : ∃ a, f a = b then some (Classical.choose h) else none
  refine ⟨ys.filterMap pre,?_⟩
  intro a
  apply List.mem_filterMap.mpr
  refine ⟨f a,covers _,?_⟩
  have h : ∃ b, f b = f a := ⟨a,rfl⟩
  simp only [pre,dite_eq_left h]
  exact congrArg some (inj _ _ (Classical.choose_spec h))

theorem finite_subtype {A : Type u} (finite : FinitePorts A) (P : A → Prop) : FinitePorts {a // P a} :=
  finite_injection finite Subtype.val (fun _ _ h => Subtype.ext h)

noncomputable def restrict {A : Type u} {B : Type v} (e : Bijection A B) (P : A → Prop) (Q : B → Prop)
    (same : ∀ a, P a ↔ Q (e.toFun a)) : Bijection {a // P a} {b // Q b} where
  toFun a := ⟨e.toFun a.val,(same a.val).mp a.property⟩
  invFun b := ⟨e.invFun b.val,(same _).mpr (by rw [e.right_inv]; exact b.property)⟩
  left_inv a := Subtype.ext (e.left_inv a.val)
  right_inv b := Subtype.ext (e.right_inv b.val)

def sumBijection {A : Type u} {B : Type v} {C : Type u'} {D : Type v'}
    (e : Bijection A C) (f : Bijection B D) : Bijection (A ⊕ B) (C ⊕ D) where
  toFun := Sum.map e.toFun f.toFun
  invFun := Sum.map e.invFun f.invFun
  left_inv a := by cases a <;> simp [e.left_inv,f.left_inv]
  right_inv b := by cases b <;> simp [e.right_inv,f.right_inv]

def finSum (m n : Nat) : Bijection (Fin m ⊕ Fin n) (Fin (m+n)) where
  toFun := fun a => match a with
    | .inl i => ⟨i.val,by omega⟩
    | .inr j => ⟨m+j.val,by omega⟩
  invFun k := if h : k.val < m then .inl ⟨k.val,h⟩ else .inr ⟨k.val-m,by omega⟩
  left_inv a := by
    cases a with
    | inl i => simp [i.isLt]
    | inr j =>
      simp [show ¬ m+j.val < m by omega]
  right_inv k := by
    by_cases h : k.val < m
    · simp [h]
    · simp only [dite_eq_right h]
      apply Fin.ext
      dsimp
      omega

theorem sum_cardinality {A : Type u} {B : Type v} {m n : Nat}
    (a : HasCardinality A m) (b : HasCardinality B n) : HasCardinality (A ⊕ B) (m+n) := by
  obtain ⟨e⟩ := a; obtain ⟨f⟩ := b
  exact ⟨(sumBijection e f).trans (finSum m n)⟩

theorem count_bijection {A : Type u} {B : Type v} (a : FinitePorts A) (b : FinitePorts B)
    (e : Bijection A B) : count A a = count B b := by
  obtain ⟨f⟩ := count_spec B b
  exact count_eq a ⟨e.trans f⟩

theorem finite_components {P : Type u} (G : AlternatingGraph P) (finite : FinitePorts P) : FinitePorts G.Component :=
  finite_image finite G.component (by intro c; induction c using Quotient.inductionOn with | h p => exact ⟨p,rfl⟩)

noncomputable def affectedCount (U : Configuration) (F : ExchangedCells) : Nat :=
  count (F.AffectedComponents U) (SequentialRepairing.affected_finite U F)

theorem affectedCount_spec (U : Configuration) (F : ExchangedCells) :
    HasCardinality (F.AffectedComponents U) (affectedCount U F) := count_spec _ _

theorem affectedCount_eq (U : Configuration) (F : ExchangedCells) {n : Nat}
    (h : HasCardinality (F.AffectedComponents U) n) : affectedCount U F = n := count_eq _ h

/-- Transport quotient classes along a proved equivalence of their relations. -/
def quotientBijection {A : Type u} {B : Type v} (e : Bijection A B) (s : Setoid A) (t : Setoid B)
    (same : ∀ a b, s.r a b ↔ t.r (e.toFun a) (e.toFun b)) : Bijection (Quotient s) (Quotient t) where
  toFun := Quotient.lift (fun a => Quotient.mk t (e.toFun a)) (fun a b h => Quotient.sound ((same a b).mp h))
  invFun := Quotient.lift (fun b => Quotient.mk s (e.invFun b)) (fun a b h => Quotient.sound ((same _ _).mpr (by simpa [e.right_inv] using h)))
  left_inv c := by induction c using Quotient.inductionOn with | h a => exact congrArg (Quotient.mk s) (e.left_inv a)
  right_inv c := by induction c using Quotient.inductionOn with | h a => exact congrArg (Quotient.mk t) (e.right_inv a)
end ComponentCardinality
end TurmiteLean
