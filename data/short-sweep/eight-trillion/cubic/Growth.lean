import Gains
/-!
The two successive first northern arrivals are proved using the two
checked halves of the east block. Departures up to but excluding the
terminal head have been counted by the meter.
-/
namespace Cubic
open StripGeometry StripMotion Measurement

def evenTime (j : Nat) := 96*j*j+884*j
def oddTime (j : Nat) := 96*j*j+980*j+454
def evenSize (j : Nat) := 16*j*j+160*j+402
def oddSize (j : Nat) := 16*j*j+176*j+484
def tip (x h : Int) : Pose := ⟨(x,h),(0,1)⟩

structure Rise (n t : Nat) (x h : Int) (d : Nat) : Prop where
  before : Within (raw (turns n)) (ceiling h) blank t
  pose : (actual n t).head=tip x h
  count : departed n t=d

variable {n r t c j : Nat} {x y : Int} {d : Nat}

theorem Rise.fresh (e : Rise n t x y d) : (actual n t).tape (actual n t).head.loc=0 := by
  by_cases h:0<(actual n t).tape (actual n t).head.loc
  · obtain ⟨i,lt,eq⟩:=(positive_iff _ _ _).mp h
    have below : (actual n i).head.loc.2<y:=e.before i lt
    rw [eq,e.pose] at below
    exact False.elim (Int.lt_irrefl _ below)
  · omega

theorem Rise.total (e : Rise n t x y d) : area n t=d+1 := by
  simp [area,e.count,newAt,e.fresh]

theorem Rise.more {x' y' : Int} {d' : Nat}
    (e : Rise n t x y d) (higher : y<y')
    (pass : Within (raw (turns n)) (ceiling y') (actual n t) r)
    (pose : (walk n (actual n t) r).head=tip x' y')
    (gain : discoveries (turns n) (actual n t) r=d') :
    Rise n (t+r) x' y' (d+d') := by
  refine ⟨?_,by rw [later_walk];exact pose,?_⟩
  · exact (e.before.weaken (B:=ceiling y') (fun _ a=>Int.lt_trans a higher)).concat pass
  · rw [←e.count,←gain]
    exact discoveries_add _ _ _ _

abbrev even (n t j : Nat) :=
  Rise n (t+evenTime j) (-6-2*(j:Int)) (10+2*(j:Int)) (evenSize j)
abbrev odd (n t j : Nat) :=
  Rise n (t+oddTime j) (-9-2*(j:Int)) (11+2*(j:Int)) (oddSize j)

theorem initial (g : done n t c) : even n t 0 := by
  simp only [even,evenTime,evenSize,Nat.mul_zero,Nat.add_zero,
    Nat.zero_add,Int.natCast_zero,Int.mul_zero,Int.sub_zero,Int.add_zero]
  exact ⟨g.choose_spec.1.bound,(history g).head,old_count g⟩

theorem even_clock (hn : 10≤n) (j : Nat) :
    (East.witness (compatible n hn)).clock 0 0 j=evenTime j := by
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [Certificate.clock,ih]
    change evenTime j+(East.early (0+j) (0+j)+East.late (0+j) (0+j))=evenTime (j+1)
    rw [East.duration]
    unfold evenTime
    grind

theorem aligned (hn : 10≤n) (g : done n t c) (j : Nat) :
    Aligned East.layout East.band.P j j NW (East.s0.inflate panel)
      (actual n (t+evenTime j)) := by
  have ok:=compatible n hn
  have a:=((East.witness ok).iterate 0 0 _ ((history g).ready ok) j).1
  rw [even_clock hn,Nat.zero_add] at a
  rw [later_walk]
  unfold walk
  rw [←cyclic n hn]
  exact a

theorem climb (hn : 10≤n) (g : done n t c) (e : even n t j) :
    odd n t j ∧ even n t (j+1) := by
  have f:=first (compatible n hn)
  have b:=second (compatible n hn)
  rw [cyclic] at f b
  obtain ⟨halfway,h1,g1⟩:=f j _ (aligned hn g j)
  have eq : evenTime j+firstTime j=oddTime j := by
    unfold evenTime firstTime oddTime
    omega
  have dt : t+evenTime j+firstTime j=t+oddTime j := by omega
  have da : evenSize j+firstGain j=oddSize j := by
    unfold evenSize firstGain oddSize
    omega
  have eh : 11+span East.layout.step j=11+2*(j:Int) := by
    change 11+(j:Int)*2=_
    omega
  rw [eh] at h1
  have step : odd n t j := by
    unfold odd
    rw [←dt,←da]
    exact e.more (by omega) h1 (by
      change (run (raw (turns n)) _ _).head=_
      rw [halfway.1]
      simp [half,Packed.inflate,tip,Pose.shift,Corner.shift,NW,signed,East.layout,span,add]
      all_goals omega) g1
  change Aligned _ _ _ _ _ _ (walk n _ _) at halfway
  rw [←later_walk,dt] at halfway
  obtain ⟨last,h2,g2⟩:=b j _ halfway
  have dt' : t+oddTime j+secondTime j=t+evenTime (j+1) := by
    unfold evenTime secondTime oddTime
    grind
  have da' : oddSize j+secondGain j=evenSize (j+1) := by
    unfold evenSize secondGain oddSize
    grind
  have eh' : 12+span East.layout.step j=10+2*((j+1:Nat):Int) := by
    change 12+(j:Int)*2=_
    omega
  rw [eh'] at h2
  refine ⟨step,?_⟩
  unfold even
  rw [←dt',←da']
  exact step.more (by omega) h2 (by
    change (run (raw (turns n)) _ _).head=_
    rw [last.1]
    simp [East.s17,Packed.inflate,tip,Pose.shift,Corner.shift,NW,signed,East.layout,span,add]
    all_goals omega) g2

theorem both (hn : 10≤n) (g : done n t c) (j : Nat) :
    even n t j ∧ odd n t j := by
  have e : even n t j := by
    induction j with
    | zero => exact initial g
    | succ j ih => exact (climb hn g ih).2
  exact ⟨e,(climb hn g e).1⟩

end Cubic
#print axioms Cubic.both
