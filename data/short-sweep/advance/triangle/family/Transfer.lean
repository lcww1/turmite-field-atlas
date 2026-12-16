import Cap

/-!
A prepared triangle for an entire class of palettes. Rotate the proved
entrance through a positive quarter-turn, discard the unused half-plane
and recenter at the entrance. The comparison tracks literal headings
and old site counts. Cycle length and palette are left arbitrary.
-/
namespace StripMotion.Triangle
open StripGeometry

namespace Prepared

def Eligible (v : Word) : Prop := ∀ j, j<9 → v.cyclic j=literal.cyclic j

def rot (z : Cell) : Cell := (-z.2,z.1)
def image (z : Cell) : Cell := (-z.2-239,z.1-238)
def back (z : Cell) : Cell := (z.2+238,-z.1-239)
def place (p : Pose) : Pose := ⟨image p.loc,rot p.dir⟩

theorem undo (z : Cell) : back (image z)=z := by
  apply Prod.ext <;> simp only [back,image] <;> omega
theorem redo (z : Cell) : image (back z)=z := by
  apply Prod.ext <;> simp only [back,image] <;> omega
theorem noConflict {z p : Cell} : image z=image p ↔ z=p := by
  constructor
  · intro e
    rw [←undo z,←undo p,e]
  · exact congrArg image

def initial (s : State Nat) : State Nat :=
  ⟨⟨(0,0),(0,1)⟩,fun z=>if 142≤(back z).1 then s.tape (back z) else 0⟩
def seed (s : State Nat) (v : Word) := v.project (initial s)

def finite (v : Word) (r : State Nat) : Prop :=
  r.head=⟨(0,0),(0,1)⟩ ∧ (∀ z, r.tape z<v.length) ∧
  (∀ z,r.tape z≠0 → -470≤z.1 ∧ z.1≤9 ∧ -96≤z.2 ∧ z.2≤13)

theorem bounded (s t : State Nat) (ev : Evidence s t) (v : Word) :
    finite v (seed s v) := by
  refine ⟨rfl,fun z=>Nat.mod_lt _ v.pos,?_⟩
  intro z no
  unfold seed Word.project initial at no
  simp only at no
  have old : 142≤(back z).1 ∧ s.tape (back z)≠0 := by
    split at no <;> rename_i b
    · exact ⟨b,fun e=>no (by rw [e,Nat.zero_mod])⟩
    · exact False.elim (no (Nat.zero_mod _))
  have bound:=ev.early _ old.2
  simp only [back] at old bound
  omega

def equalOnEast (s u : State Nat) : Prop :=
  u.head=place s.head ∧ ∀ z, zone z → u.tape (image z)=s.tape z

theorem turns (b : Bool) (z : Cell) :
    turn b (rot z)=rot (turn b z) := by cases b <;> simp [turn,rot]

theorem translated (x v : Cell) : add (image x) (rot v) = image (add x v) := by
  apply Prod.ext <;> simp only [rot,add,image] <;> omega

theorem advance {v : Word} {s u : State Nat} (e : equalOnEast s u) (pre : Eligible v)
    (east : zone s.head.loc) (low : lowRead s) :
    equalOnEast (step w s) (step (raw v.cyclic) u) := by
  have loc:=congrArg Pose.loc e.1
  have hd:=congrArg Pose.dir e.1
  simp only [place] at loc hd
  have old:=e.2 _ east
  constructor
  · simp only [step,raw,w,loc,hd,old,pre _ low,turns,translated,place]
  · intro z hz
    simp only [step,raw,w,loc,hd,old,pre _ low,write,noConflict,e.2 z hz]

variable {s t : State Nat} {v : Word}

theorem follows (ev : Evidence s t) (pre : Eligible v)
    (low : ∀ i,clock 0≤i → lowRead (run w blankWalk i)) (j : Nat) :
    equalOnEast (run w blankWalk (clock 0+j)) (run (raw v.cyclic) (initial s) j) := by
  induction j with
  | zero =>
    rw [Nat.add_zero,ev.approach,run]
    refine ⟨?_,?_⟩
    · rw [ev.frames.1]
      rfl
    · intro z hz
      simp only [initial,undo,ite_eq_left (show 142≤z.1 from hz)]
  | succ j ih =>
    have hi : clock 0≤clock 0+j := by omega
    obtain ⟨k,a,b⟩:=clock_index hi
    have fr:=blockFrame ev a b
    rw [←physical] at fr
    have east : zone (run w blankWalk (clock 0+j)).head.loc := by
      unfold frame at fr
      unfold zone
      omega
    have inc (r : Rule Nat) (u : State Nat) (i : Nat) :
        run r u (i+1)=step r (run r u i) := by rw [run_add];rfl
    rw [←Nat.add_assoc,inc,inc]
    exact advance ih pre east (low _ hi)

theorem physicalPose (ev : Evidence s t) (pre : Eligible v)
    (low : ∀ i,clock 0≤i → lowRead (run w blankWalk i)) (j : Nat) :
    (run v.physical (seed s v) j).head =
      place (run literal.physical blankWalk (clock 0+j)).head := by
  have a:= follows ev pre low j
  have r:=literal.run_project blankWalk (clock 0+j)
  rw [project_blankWalk] at r
  unfold seed
  rw [←v.run_project,←r]
  exact a.1

def journey (s : State Nat) (v : Word) (j : Nat) :=
  (run v.physical (seed s v) j).head.loc

def shadow (s : State Nat) (v : Word) : Prop := ∀ j,
    journey s v j=image (pathOf literal (clock 0+j))

theorem exactPath (ev : Evidence s t) (pre : Eligible v)
    (low : ∀ i,clock 0≤i → lowRead (run w blankWalk i)) : shadow s v :=
  fun j => congrArg Pose.loc (physicalPose ev pre low j)

theorem periodImpossible (ev : Evidence s t) (sh : shadow s v)
    (p N : Nat) (hp : 0<p) (d : Cell) :
    ¬∀ j, N≤j → journey s v (j+p)=add (journey s v j) d := by
  intro rep
  apply highwayImpossible ev.toCertificate p (clock 0+N) hp (d.2,-d.1)
  intro i hi
  let j:=i-clock 0
  have hj : N≤j := by unfold j;omega
  have eq : clock 0+j=i := by unfold j;omega
  have q:=rep j hj
  rw [sh,sh,←Nat.add_assoc,eq] at q
  have a:=congrArg Prod.fst q
  have b:=congrArg Prod.snd q
  simp only [image,add] at a b
  apply Prod.ext <;> simp only [add] <;> omega

end Prepared
end StripMotion.Triangle
