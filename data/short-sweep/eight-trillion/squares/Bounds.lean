import Block
/-!
A finite omission of either walk does not invalidate the expanding-box
bounds. The argument uses an opposite corner in every completed block.
-/
namespace StripMotion
open StripGeometry
variable {σ : Type} {p : Plan} {w : Rule σ}

def NW : Corner := ⟨false,true⟩
def SE : Corner := ⟨true,false⟩

theorem span_add (s : Int) (a b : Nat) : span s (a+b) = span s a + span s b := by
  simp [span,Int.add_mul]

namespace Certificate
variable (f : Certificate p w)

/-- A finite prefix of the reference block ending at a southeast join. -/
structure Opposite where
  northwest : f.corner=NW
  midway : State σ
  front : Duration
  back : Duration
  first : Checked p f.P w f.corner f.entrance SE midway front
  second : Checked p f.P w SE midway f.corner f.exit back
  total : f.duration=fun a b => front a b + back a b

noncomputable def path (a : Nat) (t : Nat) := (run w (f.seed a 0) t).head.loc

theorem clock_increases (a b : Nat) {m n : Nat} (h : m≤n) :
    f.clock a b m ≤ f.clock a b n := by
  induction n with
  | zero =>
    have : m=0 := by omega
    rw [this];omega
  | succ k ih =>
    by_cases v : m=k+1
    · rw [v];omega
    · have := ih (by omega)
      have := f.clock_grows a b k
      omega

theorem clock_above (a b n : Nat) : n ≤ f.clock a b n := by
  induction n with
  | zero => omega
  | succ n ih =>
    have := f.clock_grows a b n
    omega

theorem index (a b t : Nat) :
    ∃ n,f.clock a b n ≤ t ∧ t < f.clock a b (n+1) := by
  induction t with
  | zero => exact ⟨0,Nat.le_refl _,f.clock_grows a b 0⟩
  | succ k ih =>
    obtain ⟨n,lo,hi⟩:=ih
    by_cases endp : k+1=f.clock a b (n+1)
    · exact ⟨n+1,by omega,by rw [endp];exact f.clock_grows a b (n+1)⟩
    · exact ⟨n,by omega,by omega⟩

theorem block_inside (a n t : Nat)
    (lo : f.clock a 0 n ≤ t) (hi : t < f.clock a 0 (n+1)) :
    ¬ p.Beyond (a+n) n f.margin (f.path a t) := by
  have e:=f.from_seed a 0 n
  simp only [Nat.zero_add] at e
  have bounded:=(f.block _ _ _ e).2
  rw [clock,Nat.zero_add] at hi
  have diff : t-f.clock a 0 n < f.duration (a+n) n := by omega
  obtain ⟨z,hz,ex⟩ := bounded _ diff
  rw [←run_add,Nat.add_sub_of_le lo] at ex
  exact fun bad => f.inside z hz ((p.outward2 f.nonnegative ex).mpr bad)

theorem earlier_inside (a n t : Nat) (hi : t < f.clock a 0 (n+1)) :
    ¬ p.Beyond (a+n) n f.margin (f.path a t) := by
  obtain ⟨m,l,u⟩:=f.index a 0 t
  have hm : m≤n := by
    by_cases high : m≤n
    · exact high
    have := f.clock_increases a 0 (m:=n+1) (n:=m) (by omega)
    omega
  have inside:=f.block_inside a m t l u
  have hx:=span_le p.pos (Nat.add_le_add_left hm a)
  have hy:=span_le p.pos hm
  unfold Plan.Beyond at *
  omega

def capX := p.right-p.left+2*f.margin
def capY := p.high-p.low+2*f.margin

variable {f}
namespace Opposite
variable (o : Opposite f)
def baseX := o.midway.head.loc.1-f.entrance.head.loc.1-2*p.step
def baseY := f.entrance.head.loc.2-o.midway.head.loc.2-2*p.step

theorem pair (a n : Nat) :
    ∃ t, f.clock a 0 n ≤ t ∧ t ≤ f.clock a 0 (n+1) ∧
    (f.path a t).1 - (f.path a (f.clock a 0 n)).1 = o.baseX+2*span p.step a+2*span p.step (n+1) ∧
    (f.path a (f.clock a 0 n)).2 - (f.path a t).2 = o.baseY+2*span p.step (n+1) := by
  have e:=(f.from_seed a 0 n).1
  simp only [Nat.zero_add] at e
  have mid:=(o.first.transport f.outside e).1.1
  refine ⟨f.clock a 0 n + o.front (a+n) n,by omega,?_,?_⟩
  · rw [clock,Nat.zero_add,o.total]; dsimp
    omega
  · unfold path
    rw [run_add,mid,e.1,o.northwest]
    simp [NW,SE,Pose.shift,Corner.shift,signed,baseX,baseY,add,span_next,span_add]
    omega

/-- All pairwise differences in the window have upper bounds. Two witness
times in the same window give lower bounds for both coordinate ranges. -/
theorem bounds (a start t : Nat) (large : f.clock a 0 (start+1)≤start+t) :
    ∃ r : Int,
      (∀ i j, i≤t → j≤t →
        (f.path a (start+i)).1-(f.path a (start+j)).1 ≤ f.capX+2*span p.step a+r ∧
        (f.path a (start+i)).2-(f.path a (start+j)).2 ≤ f.capY+r) ∧
      ∃ i j, i≤t ∧ j≤t ∧
        (f.path a (start+i)).1-(f.path a (start+j)).1 = o.baseX+2*span p.step a+r ∧
        (f.path a (start+j)).2-(f.path a (start+i)).2 = o.baseY+r := by
  obtain ⟨n,l,h⟩:=f.index a 0 (start+t)
  have hn : start<n := by
    by_cases small : start<n
    · exact small
    have :=f.clock_increases a 0 (m:=n+1) (n:=start+1) (by omega)
    omega
  cases n with
  | zero => omega
  | succ k =>
    refine ⟨2*span p.step (k+1),?_,?_⟩
    · intro i j hi hj
      have u:=f.earlier_inside a (k+1) (start+i) (by omega)
      have v:=f.earlier_inside a (k+1) (start+j) (by omega)
      unfold Plan.Beyond at u v
      rw [span_add] at u v
      unfold capX capY
      omega
    · obtain ⟨time,pre,post,hx,hy⟩:=o.pair a k
      have := f.clock_above a 0 k
      refine ⟨time-start, f.clock a 0 k-start, by omega,by omega,?_⟩
      rw [Nat.add_sub_of_le (show start≤time by omega),
          Nat.add_sub_of_le (show start≤f.clock a 0 k by omega)]
      exact ⟨hx,hy⟩
end Opposite
end Certificate
end StripMotion
