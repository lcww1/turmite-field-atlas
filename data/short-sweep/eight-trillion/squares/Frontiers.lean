import Infinite
/-!
Two opposite diagonal frontiers grow without bound. Every finite box
eventually stays behind the walk. These properties hold for each stretch.
-/
namespace StripMotion
open StripGeometry

def Frontiers (x : Path) : Prop :=
   ∀ m : Int, ∃ i j, (x i).1 < -m ∧ m < (x i).2 ∧ m < (x j).1 ∧ (x j).2 < -m

def Escapes (x : Path) : Prop :=
   ∀ m : Int, ∃ t, ∀ i, t≤i →
    (x i).1 < -m ∨ m < (x i).1 ∨ (x i).2 < -m ∨ m < (x i).2

theorem span_ge {s : Int} (hs : 0 < s) (n : Nat) : (n:Int) ≤ span s n := by
  have g:=Int.mul_le_mul_of_nonneg_left (show 1≤s from hs) (show 0≤(n:Int) by omega)
  simpa [span] using g

namespace Certificate
variable {σ : Type} {p : Plan} {w : Rule σ} (f : Certificate p w)

theorem escaped {a b : Nat} {s : State σ} (h : f.Ready a b s) :
    Escapes (fun t => (run w s t).head.loc) := by
  intro m
  let N:=m.natAbs+p.left.natAbs+p.right.natAbs+p.low.natAbs+p.high.natAbs+1
  refine ⟨f.clock a b N,?_⟩
  intro i after
  obtain ⟨n,before,endp⟩:=f.index a b i
  have hn : N≤n := by
    by_cases good : N≤n
    · exact good
    · have := f.clock_increases a b (m:=n+1) (n:=N) (by omega)
      omega
  have entry:=f.iterate a b s h n
  have stop:=(f.block _ _ _ entry).2
  rw [clock] at endp
  obtain ⟨z,hz,exp⟩:=stop (i-f.clock a b n) (by omega)
  rw [←run_add,Nat.add_sub_of_le before] at exp
  have outside:=(p.outward2 (m:=0) (by omega) exp).mp (f.outside z hz)
  have growth:=span_ge p.pos (a+n)
  have growth':=span_ge p.pos (b+n)
  unfold Plan.Beyond at outside
  unfold N at hn
  dsimp
  omega

namespace Opposite
variable {f}

theorem frontiers (o : Opposite f) {a b : Nat} {s : State σ} (h : f.Ready a b s) :
    Frontiers (fun t => (run w s t).head.loc) := by
  intro m
  let n:=m.natAbs + f.entrance.head.loc.1.natAbs + f.entrance.head.loc.2.natAbs +
    o.midway.head.loc.1.natAbs + o.midway.head.loc.2.natAbs + 1
  have e:=(f.iterate a b s h n).1
  have mid:=(o.first.transport f.outside e).1.1
  refine ⟨f.clock a b n,f.clock a b n+o.front (a+n) (b+n),?_⟩
  have growth:=span_ge p.pos (a+n)
  have growth':=span_ge p.pos (b+n)
  dsimp only
  rw [run_add,mid,e.1,o.northwest]
  simp only [NW,SE,Pose.shift,add,Corner.shift,signed,Bool.false_eq_true,
    ite_false,ite_true]
  unfold n at growth growth' ⊢
  omega
end Opposite
end Certificate

variable {σ : Type}
def translate (s : State σ) (v : Cell) : State σ :=
  ⟨s.head.shift v,fun z=>s.tape (sub z v)⟩

theorem run_translate (s : State σ) (w : Rule σ) (v : Cell) (n : Nat) :
    (run w (translate s v) n).head=(run w s n).head.shift v := by
  have t : Same (fun _=>True) v s (translate s v) := by
    refine ⟨rfl,?_⟩
    intro z _
    simp [translate,sub,add]
  exact (t.move (w:=w) (n:=n) (fun _ _ => trivial)).1

def movePath (x : Path) (v : Cell) : Path := fun i=>add (x i) v

theorem Frontiers.translate {x : Path} (p : Frontiers x) (v : Cell) : Frontiers (movePath x v) := by
  intro m
  obtain ⟨i,j,h⟩:=p (m+v.1.natAbs+v.2.natAbs)
  refine ⟨i,j,?_⟩
  unfold movePath add
  dsimp
  omega

theorem Escapes.translate {x : Path} (p : Escapes x) (v : Cell) : Escapes (movePath x v) := by
  intro m
  obtain ⟨i,h⟩:=p (m+v.1.natAbs+v.2.natAbs)
  refine ⟨i,?_⟩
  intro j hj
  have good:=h j hj
  unfold movePath add
  dsimp
  omega

theorem Similar.unshift {x y : Path} {u v : Cell}
    (e : Similar (movePath x u) (movePath y v)) : Similar x y := by
  unfold Similar sep movePath add at *
  simpa only [Int.add_sub_add_right] using e

end StripMotion
#print axioms StripMotion.Certificate.escaped
#print axioms StripMotion.Certificate.Opposite.frontiers
