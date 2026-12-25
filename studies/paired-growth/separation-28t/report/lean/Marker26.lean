import TwoCells
/- A downward passage from the upper cell is forced to visit its lower
   neighbour. Only unmatched upward passages can separate their counts. -/
namespace MarkerPair
open West Flow Paint Axis PairBounds
def A : Pose := (47,10,1)
def B : Pose := (47,9,0)
def S9 : Pose := (47,9,2)
def up (a : Board) : Pose := if Paint.left (val a A) then A else (47,10,3)
def down (a : Board) : Pose := if Paint.left (val a A) then (47,10,3) else A
variable {a b : Board} {l : List Pose}

theorem faces (a : Board) : legal (down a) ∧ legal (up a) ∧
    same (down a) (up a) ∧ down a ≠ up a ∧ same (down a) A ∧
    F a (down a) = S9 ∧ F a (up a) = (47,11,0) := by
  by_cases h : Paint.left (val a A)
  · simp only [up,down,ite_eq_left h]
    unfold Paint.left val A at h
    simp [F,nextPose,val,A,h,S9,legal,same]
  · simp only [up,down,ite_eq_right h]
    unfold Paint.left val A at h
    simp [F,nextPose,val,A,h,S9,legal,same]

theorem sameTrip {p q : Pose} (r : Reach a H) (tr : Trip a b H l)
    (ok : legal p) (e : F a p = q) (away : q ≠ H) : p ∈ l ↔ q ∈ l := by
  constructor
  · intro m
    rcases successor r tr m with h | h
    · exact False.elim (away (e.symm.trans h))
    · exact e ▸ h
  · intro m
    obtain ⟨i,links⟩ := atHome r
    have g := track links tr
    obtain ⟨u,hu,f⟩ := g.previous q (List.mem_cons_of_mem _ m) away
    exact (Paint.inject a ok (g.earlier u hu).1 (e.trans f.symm)).symm ▸ hu

def hit (p : Pose) (l : List Pose) : Nat := if p ∈ l then 1 else 0

/-- No gate, time, path length, initial digit or one-visit assumption. -/
theorem ledger (r : Reach a H) (tr : Trip a b H l) :
    val b A = (val a A + hit S9 l + hit (up a) l)%10 ∧
    val b B = (val a B + hit S9 l + hit B l)%10 := by
  obtain ⟨p,q,s,n,u,e,_⟩ := faces a
  have ax := counting r tr p q s n
  have by9 := counting (p:=S9) (q:=B) r tr (by unfold legal S9;decide)
    (by unfold legal B;decide) ⟨rfl,rfl⟩ (by decide)
  rw [atCell (b:=b) u,atCell (b:=a) u] at ax
  rw [atCell (b:=b) (p:=S9) (q:=B) ⟨rfl,rfl⟩,
      atCell (b:=a) (p:=S9) (q:=B) ⟨rfl,rfl⟩] at by9
  have pair := sameTrip r tr p e (by decide)
  simpa only [visits,hit,pair,Nat.add_assoc] using And.intro ax by9

def Paired (a : Board) (l : List Pose) := up a ∈ l ↔ B ∈ l

theorem exact (r : Reach a H) (tr : Trip a b H l)
    (eq : val a A = val a B) : val b A = val b B ↔ Paired a l := by
  obtain ⟨t,u⟩ := ledger r tr
  rw [t,u,eq]
  unfold hit Paired
  by_cases p : up a ∈ l <;> by_cases q : B ∈ l <;> simp [p,q] <;> omega

/-- A three-edge path on the frozen board pairs the two upward passages. -/
theorem detour (r : Reach a H) (tr : Trip a b H l)
    (s : F a B ≠ H) (t : F a (F a B) ≠ H)
    (u : F a (F a (F a B)) = up a) : Paired a l := by
  have v : legal B := by unfold legal B;decide
  have w : up a ≠ H := by unfold up;split <;> decide
  exact ((sameTrip r tr v rfl s).trans ((sameTrip r tr (valid a B v) rfl t).trans
    (sameTrip r tr (valid a _ (valid a B v)) u w))).symm

inductive Matched : Board → Prop where
  | start : Matched (fun _ _ => 0)
  | step {u v : Board} {xs : List Pose} : Matched u → Trip u v H xs → Paired u xs → Matched v

theorem locked (m : Matched b) : Reach b H ∧ val b A = val b B := by
  induction m with
  | start => exact ⟨.origin,rfl⟩
  | step _ tr pair ih => exact ⟨Earlier.realAt ih.1 tr,(exact ih.1 tr ih.2).mpr pair⟩

/-- The edited eight-pose loop would turn left from the westbound arrival
    and right from the northbound arrival. -/
theorem noLoop (m : Matched b) :
    ¬ (F b (47,10,3) = S9 ∧ F b B = (48,9,1)) := by
  have eq := (locked m).2
  simp only [val,A,B] at eq
  by_cases h : 1 ≤ b 47 9 ∧ b 47 9 ≤ 4 <;> simp [B,S9,F,val,nextPose,eq,h] <;> omega

#print axioms ledger
#print axioms exact
#print axioms noLoop
end MarkerPair
