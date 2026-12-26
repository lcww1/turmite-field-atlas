/- The two-colour criterion after grouping the old-order equations.
   X and Y are the two spaces of binary endpoint jumps. B and Bt denote
   the cross-colour matrix and its transpose. A link has one endpoint on
   each path. u is the indicator of links, bit x is its dot product with x.
   The geometric identification of these equations is an input. -/
namespace Colour42
variable {X Y : Type}
variable (x0 u : X) (y0 : Y) (B : Y → X) (Bt : X → Y) (bit : X → Bool)

/-- Give the two paths initial labels differing by d. The terminal
    home-path label differs from its starting label by bit x. -/
def System (d : Bool) (x : X) (y : Y) :=
  Bt x = y0 ∧ B y = if bit x = d then x0 else u

/-- A separating labelling with unchanged home-path exit exists
    exactly when the link indicator is in the column space. -/
theorem exit (z : Bt x0 = y0) (b0 : bit x0 = false) :
    (∃ x y, System x0 u y0 B Bt bit true x y ∧ bit x = false) ↔ ∃ y, B y = u := by
  constructor
  · rintro ⟨x,y,⟨_,e⟩,v⟩
    exact ⟨y,by simpa [v] using e⟩
  · rintro ⟨y,e⟩
    exact ⟨x0,y,⟨z,by simp [b0,e]⟩,b0⟩

/-- The adjoint hypothesis is the consequence xᵀ B y = (Bᵀ x)ᵀ y
    for an x in the kernel of Bt and a y with B y = u. -/
theorem ready (z : Bt x0 = y0) (w : B y0 = x0) (b0 : bit x0 = false)
    (adj : ∀ x y, Bt x = y0 → B y = u → bit x = false) :
    ((∃ x y, System x0 u y0 B Bt bit true x y ∧ bit x = false) ∧
     (∀ x y, System x0 u y0 B Bt bit false x y → x = x0 ∧ y = y0)) ↔
      (∃ y, B y = u) ∧ (∀ y, B y = x0 → y = y0) ∧ (∀ x, Bt x = y0 → x = x0) := by
  rw [exit x0 u y0 B Bt bit z b0]
  constructor
  · rintro ⟨⟨v,hv⟩,noLoop⟩
    refine ⟨⟨v,hv⟩,?_,?_⟩
    · intro y hy
      exact (noLoop x0 y ⟨z, by simp [hy,b0]⟩).2
    · intro x hx
      have b := adj x v hx hv
      exact (noLoop x y0 ⟨hx, by simp [w,b]⟩).1
  · rintro ⟨sol,right,left⟩
    refine ⟨sol,?_⟩
    rintro x y ⟨hx,hy⟩
    have eq := left x hx
    exact ⟨eq,right y (by simpa [eq,b0] using hy)⟩

#print axioms ready
end Colour42
