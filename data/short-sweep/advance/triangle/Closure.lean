import Seams

/-!
Compose the one-block comparison with an arbitrary expansion. An advancing
left point can fall in the wedge, or cross column 220 on a fixed face.
A point newly included in the wedge comes from the right-hand sweep.
-/
namespace StripMotion.Triangle
open StripGeometry

set_option maxHeartbeats 4000000

variable {z p : Cell} {n : Nat}

theorem gapBack (h : gap (n+1) p) :
    gap n p ∨ ∃ y, usable y ∧ Lands std n y p ∧ gap 1 y := by
  simp only [gap,slope] at h
  by_cases hx : p.1<220+6*(n:Int)
  · left
    simp only [gap,slope]
    omega
  right
  by_cases lo : p.2+6*(n:Int)< -70
  · refine ⟨(p.1-6*n,p.2+6*n),Or.inl (by simp only;omega),?_,?_⟩
    · apply (Lands.low (c:=std) (n:=n) (z:=(p.1-6*n,p.2+6*n))
        (by simp only [Part.has,std];omega)).change <;> simp only <;> omega
    · simp only [gap,slope]
      split at h <;> split <;> omega
  by_cases hi : -58≤p.2-6*(n:Int)
  · refine ⟨(p.1-6*n,p.2-6*n),Or.inl (by simp only;omega),?_,?_⟩
    · apply (Lands.high (c:=std) (n:=n) (z:=(p.1-6*n,p.2-6*n))
        (by simp only [Part.has,std];omega)).change <;> simp only <;> omega
    · simp only [gap,slope]
      split at h <;> split <;> omega
  let i := ((p.2+6*n+70)/12).toNat
  have idx : i≤n := by unfold i;omega
  have ht : -70≤p.2+6*n-12*i ∧ p.2+6*n-12*i< -58 := by unfold i;omega
  refine ⟨(p.1-6*n,p.2+6*n-12*i),Or.inl (by simp only;omega),?_,?_⟩
  · apply (Lands.vert (c:=std) (z:=(p.1-6*n,p.2+6*n-12*i))
      (by simp only [Part.has,std];omega) i idx).change <;> simp only <;> omega
  · simp only [gap,slope]
    split <;> omega

def Reaches (n : Nat) (z p : Cell) : Prop :=
  (usable z ∧ Lands std n z p) ∨ (gap 0 z ∧ gap n p)

private theorem wedge {q y : Cell} (hx : y.1<220)
    (inc : slope q = slope y + 12*n)
    (left : q.1 ≤ y.1+6*n)
    (fresh : 142≤y.1) (lo : 414≤slope y)
    (g : Lands std n y q) : Reaches n y q := by
  by_cases h : slope y ≤ 515
  · exact Or.inl ⟨Or.inr ⟨fresh,hx,lo,h⟩,g⟩
  · right
    unfold gap
    omega

theorem back (hz : usable z) (h : Lands std (n+1) z p) :
    ∃ y, Lands std 1 z y ∧ Reaches n y p := by
  cases h with
  | low k =>
    refine ⟨_,.low k,?_⟩
    have low : Part.low.has std (z.1+6*(1:Nat),z.2-6*(1:Nat)) := by
      simp only [Part.has,std] at k ⊢
      omega
    have g:= Lands.low (n:=n) low
    have g' := g.change (y:=(z.1+6*(n+1:Nat),z.2-6*(n+1:Nat))) (by simp only;omega) (by simp only;omega)
    by_cases e : z.1+6≥220
    · exact Or.inl ⟨Or.inl (by simp only;omega),g'⟩
    refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
      (try split at hz) <;> (try split) <;> (try split) <;> omega
  | high k =>
    refine ⟨_,.high k,?_⟩
    have high : Part.high.has std (z.1+6*(1:Nat),z.2+6*(1:Nat)) := by
      simp only [Part.has,std] at k ⊢
      omega
    have g:= Lands.high (n:=n) high
    have g' := g.change (y:=(z.1+6*(n+1:Nat),z.2+6*(n+1:Nat))) (by simp only;omega) (by simp only;omega)
    by_cases e : z.1+6≥220
    · exact Or.inl ⟨Or.inl (by simp only;omega),g'⟩
    refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
      (try split at hz) <;> (try split) <;> (try split) <;> omega
  | inner k =>
    refine ⟨_,.inner k,?_⟩
    have small : z.1<214 := by
      simp only [Part.has,std] at k
      simp only [usable,slope] at hz
      split at hz <;> omega
    have m : Part.inner.has std (z.1+4*(1:Nat),z.2) := by
      simp only [Part.has,std] at k ⊢
      omega
    have g:= Lands.inner (n:=n) m
    have g' := g.change (y:=(z.1+4*(n+1:Nat),z.2)) (by simp only;omega) rfl
    refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
      (try split at hz) <;> (try split) <;> (try split) <;> omega
  | vert k i hi =>
    simp only [Part.has,std] at k
    by_cases j : i=0
    · subst i
      refine ⟨_,.vert (by simp only [Part.has,std];omega) 0 (by decide),
        Or.inl ⟨Or.inl (by simp only;omega),?_⟩⟩
      by_cases low : z.2-6< -70
      · refine (Lands.low (n:=n) (c:=std) (z:=(z.1+6*(1:Nat),z.2-6*(1:Nat)+12*(0:Nat)))
            (by simp only [Part.has,std];omega)).change ?_ ?_ <;> simp only <;> omega
      · refine (Lands.vert (c:=std) (z:=(z.1+6*(1:Nat),z.2-6*(1:Nat)+12*(0:Nat)))
            (by simp only [Part.has,std];omega) 0 (Nat.zero_le n)).change ?_ ?_ <;> simp only <;> omega
    by_cases m : z.2+6< -58
    · refine ⟨_,.vert (by simp only [Part.has,std];omega) 1 (by decide),
        Or.inl ⟨Or.inl (by simp only;omega),?_⟩⟩
      refine (Lands.vert (c:=std) (z:=(z.1+6*(1:Nat),z.2-6*(1:Nat)+12*(1:Nat)))
          (by simp only [Part.has,std];omega) (i-1) (by omega : i-1≤n)).change ?_ ?_ <;> simp only <;> omega
    by_cases jj : i≤n
    · refine ⟨_,.vert (by simp only [Part.has,std];omega) 0 (by decide),
        Or.inl ⟨Or.inl (by simp only;omega),?_⟩⟩
      refine (Lands.vert (c:=std) (z:=(z.1+6*(1:Nat),z.2-6*(1:Nat)+12*(0:Nat)))
          (by simp only [Part.has,std];omega) i jj).change ?_ ?_ <;> simp only <;> omega
    · refine ⟨_,.vert (by simp only [Part.has,std];omega) 1 (by decide),
        Or.inl ⟨Or.inl (by simp only;omega),?_⟩⟩
      refine (Lands.high (n:=n) (c:=std) (z:=(z.1+6*(1:Nat),z.2-6*(1:Nat)+12*(1:Nat)))
          (by simp only [Part.has,std];omega)).change ?_ ?_ <;> simp only <;> omega
  | up k i hi =>
    have small : z.1<210 := by
      simp only [Part.has,std] at k
      simp only [usable,slope] at hz
      split at hz <;> omega
    by_cases m : i≤n
    · refine ⟨_,.up k 0 (by decide),?_⟩
      have g:=Lands.up (z:=(z.1+4*(1:Nat)+2*(0:Nat),z.2+6*(0:Nat))) (c:=std)
        (by simp only [Part.has,std] at k ⊢;omega) i m
      have g':=g.change (y:=(z.1+4*(n+1:Nat)+2*i,z.2+6*i)) (by simp only;omega) (by simp only;omega)
      refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
        (try split at hz) <;> (try split) <;> (try split) <;> omega
    · refine ⟨_,.up k 1 (by decide),?_⟩
      have g:=Lands.high (z:=(z.1+4*(1:Nat)+2*(1:Nat),z.2+6*(1:Nat))) (n:=n) (c:=std)
        (by simp only [Part.has,std] at k ⊢;omega)
      have g':=g.change (y:=(z.1+4*(n+1:Nat)+2*i,z.2+6*i)) (by simp only;omega) (by simp only;omega)
      refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
        (try split at hz) <;> (try split) <;> (try split) <;> omega
  | dn k i hi =>
    have small : z.1<210 := by
      simp only [Part.has,std] at k
      simp only [usable,slope] at hz
      split at hz <;> omega
    by_cases m : i≤n
    · refine ⟨_,.dn k 0 (by decide),?_⟩
      have g:=Lands.dn (z:=(z.1+4*(1:Nat)+2*(0:Nat),z.2-6*(0:Nat))) (c:=std)
        (by simp only [Part.has,std] at k ⊢;omega) i m
      have g':=g.change (y:=(z.1+4*(n+1:Nat)+2*i,z.2-6*i)) (by simp only;omega) (by simp only;omega)
      refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
        (try split at hz) <;> (try split) <;> (try split) <;> omega
    · refine ⟨_,.dn k 1 (by decide),?_⟩
      have g:=Lands.low (z:=(z.1+4*(1:Nat)+2*(1:Nat),z.2-6*(1:Nat))) (n:=n) (c:=std)
        (by simp only [Part.has,std] at k ⊢;omega)
      have g':=g.change (y:=(z.1+4*(n+1:Nat)+2*i,z.2-6*i)) (by simp only;omega) (by simp only;omega)
      refine wedge ?_ ?_ ?_ ?_ ?_ g' <;> simp only [usable,slope,Part.has,std] at hz k ⊢ <;>
        (try split at hz) <;> (try split) <;> (try split) <;> omega

theorem compose {s t u : State Nat} (rest : ∀ y, gap 0 y → t.tape y=4) (base : Matches std 1 s t) (actual : Matches std n t u) :
    Matches std (n+1) s u := by
  constructor
  · intro z hz p hp
    obtain ⟨y,ys,hrs⟩:=back hz hp
    rw [←base.1 z hz y ys]
    rcases hrs with ⟨h,k⟩|⟨h,k⟩
    · exact actual.1 y h p k
    · rw [actual.2 p k]
      -- The reference block leaves the original wedge unchanged.
      exact (rest y h).symm
  · intro p hp
    rcases gapBack hp with h|⟨y,hy,e,g⟩
    · exact actual.2 _ h
    · rw [actual.1 _ hy _ e]
      exact base.2 _ g
end StripMotion.Triangle
