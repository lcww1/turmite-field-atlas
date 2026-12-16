import Family

/-!
One fixed board works for every eligible palette. If the initial raw
count of a site is seven or more, the only turns that can remain there
are L or LL. Starting its colour at zero gives precisely those turns.
-/
namespace StripMotion.Triangle.Prepared
open StripGeometry

private theorem distinct {v : Word} (pre : Eligible v) (a b : Nat)
    (ha : a<9) (hb : b<9) (diff : literal.cyclic a≠literal.cyclic b) :
    a%v.length≠b%v.length := by
  intro e
  apply diff
  rw [←pre _ ha,←pre _ hb]
  unfold Word.cyclic
  rw [e]

theorem minLength {v : Word} (pre : Eligible v) : 7≤v.length := by
  have p:=v.pos
  by_cases a : 7≤v.length
  · exact a
  have x:=distinct pre 0 2 (by decide) (by decide) (by decide)
  have y:=distinct pre 1 4 (by decide) (by decide) (by decide)
  have z:=distinct pre 0 4 (by decide) (by decide) (by decide)
  have u:=distinct pre 0 5 (by decide) (by decide) (by decide)
  have w:=distinct pre 2 8 (by decide) (by decide) (by decide)
  rcases show v.length=1 ∨ v.length=2 ∨ v.length=3 ∨ v.length=4 ∨
    v.length=5 ∨ v.length=6 by omega with h|h|h|h|h|h <;> simp [h] at *

def clip (s : State Nat) : State Nat :=
  ⟨s.head,fun z=>if s.tape z<7 then s.tape z else 0⟩

def common : State Nat := clip (initial reference)

def loss (s : State Nat) (z : Cell) := if s.tape z<7 then 0 else s.tape z

def Agrees (start a b : State Nat) :=
  b.head=a.head ∧ ∀ z,b.tape z + loss start z=a.tape z

theorem letter {v : Word} (pre : Eligible v) {a b d : Nat}
    (sum : b+d=a) (late : d=0 ∨ 7≤d) (low : a<9) :
    v.cyclic b=v.cyclic a := by
  rcases late with rfl|h
  · simp at sum;rw [sum]
  rw [pre _ (by omega),pre _ low]
  rcases show b=0 ∨ b=1 by omega with rfl|rfl <;>
    rcases show a=7 ∨ a=8 by omega with rfl|rfl <;> decide

theorem same {v : Word} (pre : Eligible v) {r a b : State Nat} (pair : Agrees r a b)
    (read : lowRead a) :
    Agrees r (step (raw v.cyclic) a) (step (raw v.cyclic) b) := by
  have turn:=letter pre (pair.2 a.head.loc) (by unfold loss;split <;> omega) read
  constructor
  · simp only [step,raw,pair.1,turn]
  · intro z
    simp only [step,raw,pair.1,write]
    split
    · rename_i e
      subst z
      have:=pair.2 a.head.loc
      omega
    · exact pair.2 z

theorem allAgree (v : Word) (pre : Eligible v) (i : Nat) :
    Agrees (initial reference) (run (raw v.cyclic) (initial reference) i)
      (run (raw v.cyclic) common i) := by
  induction i with
  | zero =>
    refine ⟨rfl,?_⟩
    intro z
    simp only [run,common,clip,loss]
    split <;> omega
  | succ i ih =>
    have q:=follows evidence pre oldAtMostEight i
    have low:=oldAtMostEight _ (Nat.le_add_right (clock 0) i)
    obtain ⟨k,l,h⟩:=clock_index (Nat.le_add_right (clock 0) i)
    have inner:=blockFrame evidence l h
    rw [←physical] at inner
    have east : zone (run w blankWalk (clock 0+i)).head.loc := by
      unfold zone
      unfold frame at inner
      omega
    rw [run_add,run_add]
    apply same pre ih
    change lowRead (run (raw v.cyclic) (initial (inflate b0)) i)
    unfold lowRead
    rw [q.1]
    simp only [place,q.2 _ east]
    exact low

theorem sharedFinite (v : Word) (pre : Eligible v) :
    finite v common ∧ (∀ z,common.tape z≤6) := by
  have six (z : Cell) : common.tape z≤6 := by
    unfold common clip
    simp only
    split <;> omega
  refine ⟨⟨rfl,fun z=>Nat.lt_of_succ_le (Nat.le_trans (Nat.succ_le_succ (six z)) (minLength pre)),?_⟩,six⟩
  intro z nz
  apply (finiteGrid v).2.2
  change (initial reference).tape z % v.length ≠ 0
  change (if (initial reference).tape z<7 then (initial reference).tape z else 0)≠0 at nz
  split at nz
  · have less:=minLength pre
    rw [Nat.mod_eq_of_lt (by omega)]
    exact nz
  · exact False.elim (nz rfl)

theorem sharedPose (v : Word) (pre : Eligible v) (i : Nat) :
    (run v.physical common i).head =
      place (run literal.physical blankWalk (clock 0+i)).head := by
  have projected : v.project common=common := by
    unfold Word.project
    congr 1
    funext z
    exact Nat.mod_eq_of_lt ((sharedFinite v pre).1.2.1 z)
  have r:=v.run_project common i
  rw [projected] at r
  rw [←r,←identical v pre i]
  unfold paletteGrid seed
  rw [←v.run_project]
  exact (allAgree v pre i).1

theorem sharedPath (v : Word) (pre : Eligible v) (j : Nat) :
    (run v.physical common j).head.loc=journey reference v j := by
  rw [sharedPose v pre,←identical v pre]
  rfl

theorem simultaneous (v u : Word) (vp : Eligible v) (up : Eligible u) (i : Nat) :
    (run v.physical common i).head=(run u.physical common i).head := by
  rw [sharedPose _ vp,sharedPose _ up]

end StripMotion.Triangle.Prepared
#print axioms StripMotion.Triangle.Prepared.sharedFinite
#print axioms StripMotion.Triangle.Prepared.sharedPose
#print axioms StripMotion.Triangle.Prepared.sharedPath
#print axioms StripMotion.Triangle.Prepared.simultaneous
