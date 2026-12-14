import Frontiers
import Sixteen
import Small
import East
/-!
Two infinite families of finite physical seeds. All heads begin at the
origin facing north. Each trajectory reaches the northwest and southeast
quadrants arbitrarily far out and eventually leaves every bounded box.
-/
namespace StripMotion
open StripGeometry Certificate.Opposite

def physicalPath (w : Word) (s : State Nat) : Path := fun t => (run w.physical s t).head.loc

def Many (w : Word) : Prop :=
  ∃ seeds : Nat → State Nat,
    (∀ i, (seeds i).head=⟨(0,0),(0,1)⟩ ∧ FiniteSeed 0 (seeds i).tape ∧
      (∀ z,(seeds i).tape z<w.length) ∧
      Frontiers (physicalPath w (seeds i)) ∧ Escapes (physicalPath w (seeds i))) ∧
    ∀ i j,i<j → ¬Similar (physicalPath w (seeds i)) (physicalPath w (seeds j))

theorem Many.from_corner (w : Word) {p : Plan} (f : Certificate p (raw w.cyclic))
    (blank : f.blank=0) (north : f.entrance.head.dir=(0,1)) (o : f.Opposite) : Many w := by
  let size:=fun i=>i*o.spacing
  let start:=fun i=>f.seed (size i) 0
  let offset:=fun i=>sub (0,0) (start i).head.loc
  let seeds:=fun i=>translate (w.project (start i)) (offset i)
  have eq (i : Nat) : physicalPath w (seeds i) = movePath (f.path (size i)) (offset i) := by
    funext t
    unfold physicalPath seeds movePath
    rw [run_translate,←Word.run_project]
    rfl
  refine ⟨seeds,?_,?_⟩
  · intro i
    rw [eq]
    refine ⟨?_,?_,?_,?_,?_⟩
    · have h : (start i).head.dir=(0,1) := north
      simp [seeds,translate,Word.project,Pose.shift,offset,sub,add,h];omega
    · let a:=size i
      let v:=offset i
      refine ⟨p.left-f.margin-span p.step a+v.1, p.right+f.margin+span p.step a+v.1,
         p.low-f.margin-span p.step 0+v.2,p.high+f.margin+span p.step 0+v.2,?_⟩
      intro z outside
      change (f.seed a 0).tape (sub z v)%w.length=0
      have off : p.Beyond a 0 f.margin (sub z v) := by
        unfold Plan.Beyond sub
        dsimp
        omega
      rw [(f.prepared a 0).2 _ off,blank,Nat.zero_mod]
    · intro z
      exact Nat.mod_lt _ w.pos
    · exact (o.frontiers (f.prepared (size i) 0)).translate _
    · exact (f.escaped (f.prepared (size i) 0)).translate _
  · intro i j earlier
    rw [eq,eq]
    exact fun e=>o.far earlier e.unshift

/-- If the cyclic word starts LRLLL, the 2,012-move reference supplies
infinitely many inequivalent seeds. This statement is independent of its
computational discovery in a sixteen-letter blank run. -/
theorem clockwise (w : Word) (prefix5 : ∀ i,i≤4 → w.cyclic i=decide (i=1)) : Many w :=
  Many.from_corner w (Sixteen.witness prefix5) rfl rfl (Sixteen.opposite prefix5)

/-- A separate 556-move template suffices for the same conclusion. -/
theorem clockwise_small (w : Word) (prefix5 : ∀ i,i≤4 → w.cyclic i=decide (i=1)) : Many w :=
  Many.from_corner w (Small.witness prefix5) rfl rfl (Small.opposite prefix5)

/-- The 980-move east template reads LLRLLLL. -/
theorem east (w : Word) (prefix7 : ∀ i,i≤6 → w.cyclic i=decide (i=2)) : Many w :=
  Many.from_corner w (East.witness prefix7) rfl rfl (East.opposite prefix7)

def LRLL : Word := ⟨4,by decide,fun i=>decide (i=1)⟩
def LRLLL : Word := ⟨5,by decide,fun i=>decide (i=1)⟩
def LLRLLL : Word := ⟨6,by decide,fun i=>decide (i=2)⟩
theorem four : Many LRLL := by
  apply clockwise
  intro i hi
  simp [Word.cyclic,LRLL]
  omega

theorem five : Many LRLLL := by
  apply clockwise
  intro i hi
  simp [Word.cyclic,LRLLL]
  omega

theorem six : Many LLRLLL := by
  apply east
  intro i hi
  simp [Word.cyclic,LLRLLL]
  omega

def phase (n p : Nat) (pos : 0<n) : Word :=
  ⟨n,pos,fun i=>decide (i=p ∨ i=n+p-3)⟩

theorem all_clockwise (n : Nat) (len : 10≤n) : Many (phase n 1 (by omega)) := by
  apply clockwise
  intro i hi
  simp [Word.cyclic,phase,Nat.mod_eq_of_lt (show i<n by omega)]
  omega

theorem all_east (n : Nat) (len : 10≤n) : Many (phase n 2 (by omega)) := by
  apply east
  intro i hi
  simp [Word.cyclic,phase,Nat.mod_eq_of_lt (show i<n by omega)]
  omega

end StripMotion

#print axioms StripMotion.clockwise
#print axioms StripMotion.clockwise_small
#print axioms StripMotion.east
#print axioms StripMotion.four
#print axioms StripMotion.five
#print axioms StripMotion.six
#print axioms StripMotion.all_clockwise
#print axioms StripMotion.all_east
