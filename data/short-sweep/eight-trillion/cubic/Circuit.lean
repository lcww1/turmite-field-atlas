import Series
/-!
Every repeated packet returns to the original head and changes precisely
a fixed 4 × 4 square of the tape. The four middle visits increase by the
whole modulus, the surrounding twelve by three. Reversal of a whole
modulus never turns a previously visited cell into a virgin one.
-/
namespace Cubic
open StripMotion StripGeometry

def small : Panel := ⟨-2,-2,4,4⟩
def square := small.cells

def patch (inc : Cell → Line) : List Cell → Grid → Option Grid
  | [],g => some g
  | z::l,g =>
    if g.fits z (inc z) then patch inc l (g.increase z (inc z)) else none

theorem patch_sound {g f : Grid} {l : List Cell} {inc : Cell → Line}
    (ok : patch inc l g=some f) (distinct : l.Nodup) (z : Cell) (u v : Nat) :
    (f.read z).eval u v=(g.read z).eval u v +
      if z∈l then (inc z).eval u v else 0 := by
  induction l generalizing g with
  | nil => simp [patch] at ok;subst f;simp
  | cons x l ih =>
    simp only [patch] at ok
    split at ok <;> try contradiction
    rename_i fits
    have ⟨fresh,d⟩:=List.nodup_cons.mp distinct
    rw [ih ok d,Grid.rise fits]
    by_cases z=x
    · subst z;simp [fresh]
    · simp_all

theorem distinct : square.Nodup := by decide +kernel

theorem covers {z : Cell} (nz : z∉square) : core z=false ∧ ring z=0 := by
  have e : ¬ small.Inside z := fun h=>nz (small.covers h)
  simp only [Panel.Inside,small] at e
  simp only [core,ring,Bool.not_eq_true',Bool.and_eq_true,decide_eq_true_eq,
    decide_eq_false_iff_not]
  split <;> omega

theorem core_inside {z : Cell} (a : core z=true) : ¬outside z := by
  simp only [core,decide_eq_true_eq] at a
  simp only [outside,Plan.Exterior,East.layout]
  omega

def delta (n t : Line) (z : Cell) : Line :=
  if core z then n else t.times (ring z)

theorem patch_delta {n t : Line} {g f : Grid} (ok : patch (delta n t) square g=some f)
    (z : Cell) (u v : Nat) :
    (f.read z).eval u v=(g.read z).eval u v +
      (if core z then n.eval u v else 0) + ring z * t.eval u v := by
  rw [patch_sound ok distinct z]
  by_cases inside : z∈square
  · by_cases inner : core z=true
    · simp [inside,delta,inner,ring]
    · simp [inside,delta,inner,Nat.mul_comm]
  · have ⟨off,flat⟩:=covers inside
    simp [inside,off,flat]

def registered (g : Grid) := square.all fun z=> !core z || decide (0<(g.read z).c)

theorem positive {g : Grid} {z : Cell} (ok : registered g=true) (u v)
    (inside : core z=true) : 0<(g.read z).eval u v := by
  have mem : z∈square := by
    by_cases a:z∈square
    · exact a
    · have b:=(covers a).1
      simp [b] at inside
  have good:=List.all_eq_true.mp ok z mem
  simp [inside] at good
  exact Nat.lt_of_lt_of_le good ((g.read z).lower u v)

variable {u v h : Nat} {g f : Grid} {n t : Line} {w : Board Nat}

theorem roll (ok : patch (delta n (Line.fix 1)) square g=some f)
    (reg : registered g=true)
    (k : Matches (n.eval u v) u v h f w) :
    Matches (n.eval u v) u v (h+1) g w := by
  intro z
  apply (k z).trans
  rw [patch_delta ok,Line.fix_eval,Nat.mul_one,Nat.mul_succ]
  by_cases e : core z=true
  · simp only [e,ite_true]
    have inner:=core_inside e
    have nonneg:=positive reg u v e
    exact ⟨1,by omega,fun q=> by rcases q with q|q; exact False.elim (inner q); omega⟩
  · simp only [e,Bool.false_eq_true,ite_false]
    exact ⟨0,by omega,fun _=>rfl⟩

theorem collect (ok : patch (delta (Line.fix 0) t) square g=some f)
    {m : Nat} (k : Matches m u v (t.eval u v) g w) :
    Matches m u v 0 f w := by
  intro z
  simpa [patch_delta ok] using k z

theorem cycle {p : Pose} (r : Line)
    (closed : patch (delta n (Line.fix 1)) square g=some f)
    (reg : registered g=true)
    {d c : Nat}
    (packet : ∀ h,h<r.eval u v → Link (n.eval u v) u v h ⟨p,g⟩ ⟨p,f⟩ d c)
    {q : Grid} (after : patch (delta (Line.fix 0) r) square g=some q) :
    Link (n.eval u v) u v 0 ⟨p,g⟩ ⟨p,q⟩ (r.eval u v*d) (r.eval u v*c) := by
  intro a ha
  have reach (i : Nat) (bound : i≤r.eval u v) :
      ∃ b,Trip (turns (n.eval u v)) a (i*d) b (i*c) ∧
        (Scene.mk p g).has (n.eval u v) u v i b := by
    induction i with
    | zero => exact ⟨a,by simpa using Trip.empty (v:=turns (n.eval u v)) a,ha⟩
    | succ i ih =>
      obtain ⟨b,e,hb⟩:=ih (by omega)
      obtain ⟨w,j,hw⟩:=packet i bound b hb
      rw [Nat.succ_mul,Nat.succ_mul]
      exact ⟨w,e.thenDo j,hw.1,roll closed reg hw.2⟩
  obtain ⟨b,e,hb⟩:=reach _ (Nat.le_refl _)
  exact ⟨b,e,hb.1,collect after hb.2⟩

end Cubic
#print axioms Cubic.cycle
