import SwitchCut
/- First possible changes on the 16 oriented poses at x=42..44.
   This invariant follows individual physical writes, including the
   intermediate board at (42,0,S). -/
namespace UpperLoop
open West Flow Paint Axis Passage
variable {a : Board} {p : Pose} {s : State} {n : Nat}

def circuit : List Pose :=
  [(43,2,1),(43,3,0),(42,3,3),(42,4,0),(43,4,1),(43,3,2),
   (44,3,1),(44,2,2),(43,2,3),(43,1,2),(44,1,1),(44,0,2),
   (43,0,3),(43,1,0),(42,1,3),(42,2,0)]

def ports : List Pose :=
  [(42,1,1),(42,2,2),(42,3,1),(42,4,2),(43,4,3),(44,3,3),(44,2,0),(44,1,3)]

def want (z : Pose) := if z.1=43 ∧ 0<z.2.1 ∧ z.2.1<4 then 1 else 5
def intact (a : Board) := ∀ q∈circuit, left (val a q) ↔ left (want q)

local instance (q : Pose) : Decidable (legal q) := by unfold legal; infer_instance
theorem closed : ∀ t ∈ circuit, ∃ q ∈ circuit, legal q ∧ nextPose q (want q) = t := by
  decide +kernel

def cell (p : Pose) (x y : Int) := p.1=x ∧ p.2.1=y
instance (p : Pose) (x y : Int) : Decidable (cell p x y) := by unfold cell;infer_instance

structure Guard (a : Board) (p : Pose) : Prop where
  real : Reach a p
  ok : intact a
  outside : p ∉ circuit
  shortcut : p ≠ (43,0,1)
  count : ∃ i : Nat, i≤2 ∧ a 42 0=7+i ∧ a 42 1=(8+i+if cell p 42 0 then 1 else 0)%10

theorem start (r : Reach a H) (f : intact a) (u : a 42 0=7) (v : a 42 1=8) :
    Guard a H := ⟨r,f,by decide,by decide,0,by decide,u,v⟩

theorem out (g : Guard a p) : F a p ∉ circuit := by
  intro bad
  obtain ⟨q,mem,leg,e⟩ := closed _ bad
  have eq : F a q = F a p := (keep q (g.ok q mem)).trans e
  exact g.outside ((inject a leg (colours g.real).1 eq) ▸ mem)

theorem south (r : Reach a p) (at0 : cell p 42 0) : p=(42,0,2) := by
  rcases p with ⟨x,y,d⟩
  obtain ⟨rfl,rfl⟩ := at0
  have pos := (colours r).1
  simp only [legal] at pos
  rcases (show d=0 ∨ d=2 by omega) with e|e
  · subst d
    have := northAt r rfl
    omega
  · rw [e]

theorem noShort (g : Guard a p) : F a p ≠ (43,0,1) := by
  intro h
  have eq : same p (42,0,0) := source (c:=val a p) (d:=5) h
  have pos := south g.real eq
  obtain ⟨i,le,u,_⟩ := g.count
  rw [pos] at h
  have t : ¬(1 ≤ a 42 0 ∧ a 42 0 ≤ 4) := by omega
  simp [F,nextPose,val,t] at h

theorem feed (g : Guard a p) : cell (F a p) 42 0 ↔ cell p 42 1 := by
  constructor
  · intro h
    have pos := south (.step g.real) h
    exact source (q:=(42,1,1)) (c:=val a p) (d:=5) pos
  · intro h
    have e : p=(42,1,1) := by
      have leg := (colours g.real).1
      have bad : p ≠ (42,1,3) := fun eq => g.outside (eq ▸ (by decide))
      rcases p with ⟨x,y,d⟩
      simp [cell,legal] at h leg bad ⊢
      omega
    have right := g.ok (42,1,3) (by decide)
    have t : ¬(1 ≤ a 42 1 ∧ a 42 1 ≤ 4) := by simpa [left,val,want] using right
    simp [e,cell,F,val,nextPose,t]

theorem nextGuard (g : Guard a p) (h : intact (update a p)) : Guard (update a p) (F a p) := by
  refine ⟨.step g.real,h,out g,noShort g,?_⟩
  obtain ⟨i,lim,u,v⟩ := g.count
  have right := g.ok (42,1,3) (by decide)
  have t : ¬(1 ≤ a 42 1 ∧ a 42 1 ≤ 4) := by simpa [left,val,want] using right
  have eq := feed g
  by_cases p0 : cell p 42 0
  · have no : ¬cell p 42 1 := by unfold cell at *;omega
    have ne := mt eq.mp no
    rw [ite_eq_left p0] at v
    refine ⟨i+1,by omega,?_,?_⟩
    · simp [update,put,val,p0.1,p0.2,u]; omega
    · rw [ite_eq_right ne]
      simp [update,put,p0.2,v,Nat.add_assoc]
  · rw [ite_eq_right p0] at v
    refine ⟨i,lim,?_,?_⟩
    · have ne : ¬(42=p.1 ∧ 0=p.2.1) := by unfold cell at p0; omega
      simp [update,put,ne,u]
    · by_cases p1 : cell p 42 1
      · rw [ite_eq_left (eq.mpr p1)];simp [update,put,val,p1.1,p1.2,v]
      · have ne : ¬(42=p.1 ∧ 1=p.2.1) := by unfold cell at p1;omega
        rw [ite_eq_right (mt eq.mp p1)];simp [update,put,ne,v]

theorem untilBreak (initial : Guard s.1 s.2) (prior : ∀ i≤n, intact (walk s i).1) :
    Guard (walk s n).1 (walk s n).2 := by
  induction n with
  | zero => exact initial
  | succ n ih => exact nextGuard (ih (fun i le => prior i (by omega))) (prior (n+1) (by omega))

local instance (d : Nat) : Decidable (left d) := by unfold left;infer_instance
theorem options : ∀ q ∈ circuit, ∀ d ∈ [0,1,2,3],
    legal (q.1,q.2.1,d) → (q.1,q.2.1,d)∉circuit → (q.1,q.2.1,d)≠(44,0,0) → (q.1,q.2.1,d)≠(43,0,1) →
    (q.1,q.2.1,d)∈ports ∧ ¬left (want q) := by
  simp only [legal,left]
  decide +kernel

theorem first (g : Guard a p) (cut : ¬intact (update a p)) : p∈ports ∧ val a p=0 := by
  apply Classical.byContradiction
  intro ne
  apply cut
  intro q member
  by_cases eq : same q p
  · have leg := (colours g.real).1
    have bad : p≠(44,0,0) := by intro e;have := northAt g.real e;omega
    have opts := options q member p.2.2 (by simp; unfold legal at leg; omega)
    simp only [eq.1,eq.2] at opts
    obtain ⟨mem,no⟩ := opts leg g.outside bad g.shortcut
    have t := g.ok q member
    rw [atCell eq] at t ⊢
    rw [change]
    have bound : val a p<10 := smallDigits g.real _ _
    have notzero : val a p ≠ 0 := fun h => ne ⟨mem,h⟩
    unfold left at *
    omega
  · rw [away a eq]
    exact g.ok q member

theorem firstSwitch (initial : Guard s.1 s.2) (prior : ∀ i≤n, intact (walk s i).1)
    (cut : ¬intact (walk s (n+1)).1) :
    (walk s n).2∈ports ∧ val (walk s n).1 (walk s n).2=0 :=
  first (untilBreak initial prior) cut
#print axioms untilBreak
#print axioms firstSwitch
end UpperLoop
