/- Binary labels on a frozen permutation after secondary edge exchanges.
   The domain V is the closed union of the two original circuits. -/
namespace Labels42
variable {V : Type}
def Constant (g : V → V) (L : V → Bool) := ∀ v, L (g v) = L v
def jump (f : V → V) (L : V → Bool) (v : V) := L (f v) != L v
def Fits (f σ : V → V) (L : V → Bool) :=
  ∀ v, jump f L v = (L (σ v) != L v)

private theorem cancel (x y z : Bool) : ((x != z) = (y != z)) ↔ x = y := by
  cases x <;> cases y <;> cases z <;> decide

theorem equations (f σ : V → V) (inv : ∀ x, σ (σ x) = x) (L : V → Bool) :
    Fits f σ L ↔ Constant (f ∘ σ) L := by
  unfold Fits jump
  simp only [cancel]
  constructor
  · intro h x
    simpa [inv] using h (σ x)
  · intro h x
    simpa [Function.comp, inv] using h (σ x)

theorem sharedJump {f σ : V → V} {L : V → Bool} (h : Fits f σ L)
    (inv : ∀ x, σ (σ x) = x) (x : V) : jump f L (σ x) = jump f L x := by
  rw [h, h, inv]
  cases L x <;> cases L (σ x) <;> rfl

inductive Linked (g : V → V) : V → V → Prop where
  | refl (x) : Linked g x x
  | edge (x) : Linked g x (g x)
  | sym {x y} : Linked g x y → Linked g y x
  | trans {x y z} : Linked g x y → Linked g y z → Linked g x z

variable {g : V → V} {x y : V}

theorem sameLabel (p : Linked g x y) (L : V → Bool) (h : Constant g L) :
    L x = L y := by
  induction p with
  | refl => rfl
  | edge u => exact (h u).symm
  | sym _ ih => exact ih.symm
  | trans _ _ ih ik => exact ih.trans ik

noncomputable def outside (g : V → V) (x y : V) : Bool := by
  classical
  exact if Linked g x y then false else true

theorem outside_iff : outside g x y = false ↔ Linked g x y := by
  classical
  simp [outside]
theorem indicator (x : V) : Constant g (outside g x) := by
  intro z
  have t : Linked g x (g z) ↔ Linked g x z :=
    ⟨fun p => p.trans (.sym (.edge z)), fun p => p.trans (.edge z)⟩
  classical
  simp [outside,t]

theorem connected : Linked g x y ↔ ∀ L : V → Bool, Constant g L → L x = L y := by
  constructor
  · exact sameLabel
  · intro h
    apply outside_iff.mp
    rw [← h _ (indicator x)]
    exact outside_iff.mpr (.refl x)

def Prepared (g : V → V) (A a H : V) :=
  Linked g A H ∧ ¬Linked g A a ∧ ∀ v, Linked g A v ∨ Linked g a v

/-- Pin the label of A to zero. There must be exactly two choices, the
    zero function and a labelling that separates a but keeps H at zero. -/
theorem twoLabels (g : V → V) (A a H : V) :
    Prepared g A a H ↔ ∃ L : V → Bool, Constant g L ∧ L A = false ∧
      L H = false ∧ L a = true ∧
      ∀ F : V → Bool, Constant g F → F A = false → F = (fun _ => false) ∨ F = L := by
  constructor
  · rintro ⟨home,sep,cover⟩
    have zero : outside g A A = false := outside_iff.mpr (.refl A)
    have one : outside g A a = true := by
      cases e : outside g A a with
      | false => exact False.elim (sep (outside_iff.mp e))
      | true => rfl
    refine ⟨outside g A, indicator A, zero, outside_iff.mpr home, one, ?_⟩
    intro F h fA
    cases fa : F a with
    | false =>
      left
      funext v
      rcases cover v with p|p
      · exact (sameLabel p F h).symm.trans fA
      · exact (sameLabel p F h).symm.trans fa
    | true =>
      right
      funext v
      rcases cover v with p|p
      · rw [← sameLabel p F h, ← sameLabel p _ (indicator A), fA, zero]
      · rw [← sameLabel p F h, ← sameLabel p _ (indicator A), fa, one]
  · rintro ⟨L,h,z,w,o,unique⟩
    have x : outside g A A = false := outside_iff.mpr (.refl A)
    refine ⟨?_, ?_, ?_⟩
    · apply outside_iff.mp
      rcases unique _ (indicator A) x with eq|eq
      · rw [eq]
      · rw [eq,w]
    · intro p
      have e := sameLabel p L h
      simp [z,o] at e
    · intro v
      let F := fun u => outside g A u && outside g a u
      have fixed : Constant g F := by
        intro u
        simp only [F, indicator A u, indicator a u]
      have a0 : F A = false := by simp [F,x]
      have y : F a = false := by simp [F,show outside g a a = false from outside_iff.mpr (.refl a)]
      have all : F = fun _ => false := by
        rcases unique F fixed a0 with r|r
        · exact r
        · rw [r,o] at y
          contradiction
      have fv : F v = false := by rw [all]
      change (outside g A v && outside g a v) = false at fv
      rw [← outside_iff, ← outside_iff]
      cases e : outside g A v <;> simp_all
end Labels42
