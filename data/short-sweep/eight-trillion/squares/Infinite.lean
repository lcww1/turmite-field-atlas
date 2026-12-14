import Bounds
/-!
After arbitrary finite prefixes, matching square-lattice paths would have
the same coordinate ranges, possibly interchanged. We use a weaker relation
which permits unrelated signs for each pair of times.
-/
namespace StripMotion
open StripGeometry

abbrev Path := Nat → Cell
def sep (s t : Int) : Prop := s=t ∨ s= -t

def Similar (X Y : Path) : Prop :=
  ∃ i j : Nat,
    (∀ k l,sep ((X (i+k)).1-(X (i+l)).1) ((Y (j+k)).1-(Y (j+l)).1) ∧
           sep ((X (i+k)).2-(X (i+l)).2) ((Y (j+k)).2-(Y (j+l)).2)) ∨
    (∀ k l,sep ((X (i+k)).1-(X (i+l)).1) ((Y (j+k)).2-(Y (j+l)).2) ∧
           sep ((X (i+k)).2-(X (i+l)).2) ((Y (j+k)).1-(Y (j+l)).1))

theorem isometry_similar {X Y : Path} {i j : Nat} (swap a b : Bool) (v : Cell)
    (h : ∀ t,Y (j+t)=
      if swap then add (signed a (X (i+t)).2,signed b (X (i+t)).1) v
      else add (signed a (X (i+t)).1,signed b (X (i+t)).2) v) :
    Similar X Y := by
  refine ⟨i,j,?_⟩
  cases swap
  · left
    intro k l
    cases a <;> cases b <;> simp [h,signed,add,sep] <;> omega
  · right
    intro k l
    cases a <;> cases b <;> simp [h,signed,add,sep] <;> omega

namespace Certificate.Opposite
variable {σ : Type} {p : Plan} {w : Rule σ} {f : Certificate p w}
variable (o : Opposite f)

def limit := max (f.capX + f.capY - o.baseX - o.baseY) (2*f.capY-2*o.baseX)

theorem bounded_difference {a b : Nat} (e : Similar (f.path a) (f.path b)) :
    2*span p.step b - 2*span p.step a ≤ o.limit := by
  obtain ⟨i,j,same⟩:=e
  let t:=f.clock a 0 (i+1) + f.clock b 0 (j+1)
  obtain ⟨r,h,ix,iy,ixh,iyh,ap,aq⟩:=o.bounds a i t (by unfold t;omega)
  obtain ⟨s,g,jx,jy,jxh,jyh,bp,_⟩:=o.bounds b j t (by unfold t;omega)
  rcases same with kept | swapped
  · have first:=(kept jx jy).1
    have second:=(kept iy ix).2
    have c1:=(h jx jy jxh jyh).1
    have c2:=(h jy jx jyh jxh).1
    have c3:=(g iy ix iyh ixh).2
    have c4:=(g ix iy ixh iyh).2
    apply Int.le_trans _ (Int.le_max_left _ _)
    unfold sep at first second
    omega
  · have first:=(swapped jx jy).2
    have second:=(swapped ix iy).1
    have c1:=(h jx jy jxh jyh).2
    have c2:=(h jy jx jyh jxh).2
    have c3:=(g iy ix iyh ixh).2
    have c4:=(g ix iy ixh iyh).2
    have := span_pos p.pos a
    apply Int.le_trans _ (Int.le_max_right _ _)
    unfold sep at first second
    omega

def spacing : Nat := o.limit.natAbs+1

theorem far {i j : Nat} (h : i<j) :
    ¬Similar (f.path (i*o.spacing)) (f.path (j*o.spacing)) := by
  intro e
  have bad:=o.bounded_difference e
  have hm := Nat.mul_le_mul_right o.spacing (show i+1≤j from h)
  rw [Nat.succ_mul] at hm
  have hl:=span_le p.pos hm
  rw [span_add] at hl
  have gap : (o.spacing:Int) ≤ span p.step o.spacing := by
    have g:=Int.mul_le_mul_of_nonneg_left (show 1≤p.step from p.pos)
      (show 0≤(o.spacing:Int) by omega)
    simpa [span] using g
  have length : o.spacing = o.limit.natAbs+1 := rfl
  omega

def FiniteSeed (blank : σ) (tape : Board σ) : Prop :=
  ∃ L R B T : Int, ∀ z : Cell, (z.1<L ∨ R<z.1 ∨ z.2<B ∨ T<z.2) → tape z=blank

/-- Each state in this infinite sequence has finite support. No distinct
pair of paths can be made equal by deleting finite prefixes and applying
a square-lattice isometry. The certificate and opposite join are finite
obligations on a single reference block. -/
theorem infinitely_many (o : Opposite f) :
    ∃ seeds : Nat → State σ, (∀ i,FiniteSeed f.blank (seeds i).tape) ∧
      ∀ i j,i<j → ¬ Similar (fun t => (run w (seeds i) t).head.loc)
                           (fun t => (run w (seeds j) t).head.loc) := by
  refine ⟨fun i => f.seed (i*o.spacing) 0,?_,fun i j h => o.far h⟩
  intro i
  let a:=i*o.spacing
  refine ⟨p.left-f.margin-span p.step a, p.right+f.margin+span p.step a,
    p.low-f.margin-span p.step 0,p.high+f.margin+span p.step 0,?_⟩
  exact (f.prepared a 0).2
end Certificate.Opposite
end StripMotion

#print axioms StripMotion.isometry_similar
#print axioms StripMotion.Certificate.Opposite.infinitely_many
