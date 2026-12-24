import TripClock
namespace SquareLead
open West Flow Paint Axis Passage UpperLoop TripClock
variable {a b : Board} {p : Pose} {s : State} {n t : Nat} {l : List Pose}
def low : Pose := (42,2,2)
def side : Pose := (41,2,3)
def high : Pose := (41,3,0)
def back : Pose := (42,3,1)
def square : List Pose := [low,side,high,back]
def entries : List Pose := [(41,2,1),(41,3,2)]
def intact4 (a : Board) := ∀ q∈square, ¬left (val a q)
structure Guard4 (a : Board) (p : Pose) : Prop where
  upper : Guard a p
  turns : intact4 a
  outside : p∉square
  set0 : a 42 2 = 0

theorem keep4 (g : Guard4 a p) (shape : intact (update a p))
    (h : intact4 (update a p)) : Guard4 (update a p) (F a p) := by
  refine ⟨nextGuard g.upper shape,h,?_,?_⟩
  · intro bad
    have tab : ∀ w∈square, ∃ z∈square, legal z ∧ nextPose z 5=w := by
      simp only [legal];decide +kernel
    obtain ⟨q,mem,leg,dest⟩ := tab _ bad
    have eq : F a q = F a p := (keep q (c:=5) (iff_of_false (g.turns q mem) (by decide))).trans dest
    exact g.outside ((inject a leg (colours g.upper.real).1 eq) ▸ mem)
  · have absent : ¬(42=p.1 ∧ 2=p.2.1) := by
      intro coords
      have leg := (colours g.upper.real).1
      have h1 : p≠(42,2,0) := fun e => g.upper.outside (e ▸ (by decide))
      have h2 : p≠(42,2,2) := fun e => g.outside (e ▸ (by decide))
      rcases p with ⟨x,y,d⟩
      simp [legal] at coords leg h1 h2
      omega
    simp [update,put,absent,g.set0]

theorem through (initial : Guard4 s.1 s.2)
    (prior : ∀ i≤n, intact (walk s i).1 ∧ intact4 (walk s i).1) :
    Guard4 (walk s n).1 (walk s n).2 := by
  induction n with
  | zero => exact initial
  | succ n ih =>
    exact keep4 (ih (fun i le => prior i (by omega))) (prior (n+1) (by omega)).1
      (prior (n+1) (by omega)).2

theorem first4 (g : Guard4 a p) (cut : ¬intact4 (update a p)) :
    p∈entries ∧ val a p=0 := by
  apply Classical.byContradiction
  intro ne
  apply cut
  intro q mem
  by_cases pair : same q p
  · have tab : ∀ u∈square, ∀ d∈[0,1,2,3],
        legal (u.1,u.2.1,d) → (u.1,u.2.1,d)∉square →
        (u.1,u.2.1,d)∉circuit → (u.1,u.2.1,d)∈entries := by
      simp only [legal];decide +kernel
    have leg := (colours g.upper.real).1
    have ok := tab q mem p.2.2 (by simp;unfold legal at leg;omega)
    simp only [pair.1,pair.2] at ok
    have nz : val a p ≠ 0 := fun v => ne ⟨ok leg g.outside g.upper.outside,v⟩
    have d : val a p<10 := smallDigits g.upper.real _ _
    have before := g.turns q mem
    rw [atCell pair] at before ⊢
    rw [change]
    unfold left at *
    omega
  · rw [away _ pair];exact g.turns q mem
#print axioms through
#print axioms first4

theorem clock4 (r : Reach a H) (h : aligned a t) (path : Trip a b p l)
    (avoid : avoided l) (g : Guard4 b p) (cut : ¬intact4 (update b p)) :
    t%8=4 := by
  obtain ⟨ht,i,link,eq⟩ := h
  obtain ⟨j,hj,diff⟩ := labels r link path
  obtain ⟨mem,digit⟩ := first4 g cut
  have tab : ∀ u∈entries, u≠H ∧ ∃ z∈[side,high], same u z ∧ u≠z ∧ legal z := by
    simp only [same,legal];decide
  obtain ⟨ne,q,atq,pair,opp,leg⟩ := tab p mem
  have tr := track link path
  have mismatch := hj.2.1 p q tr.current leg pair opp
  rw [diff p,ite_eq_right (tr.fresh.resolve_right ne),tr.colour,digit] at mismatch
  have local0 {x y : Pose} (in0 : x∈square) (hx : legal x)
      (e : nextPose x 5=y) (in1 : y∈square) : j x = j y := by
    have away : y≠p := fun u => g.outside (u ▸ in1)
    have far : y≠H := by intro u;rw [u] at in1;exact (by decide : H∉square) in1
    have z := hj.1 x hx
    rw [F,keep _ (c:=5) (iff_of_false (g.turns x in0) (by decide)),e] at z
    simpa [pendingOut,Paint.flip,far,away] using z
  have side0 : j low=j side := local0 (by decide) (by unfold legal;decide) rfl (by decide)
  have high0 : j side=j high := local0 (by decide) (by unfold legal;decide) rfl (by decide)
  have same0 : j low = j q := by
    simp at atq
    rcases atq with e|e
    · exact e.symm ▸ side0
    · rw [e];exact side0.trans high0
  have key := hj.2.1 low (42,2,0) (by unfold legal;decide) (by unfold legal;decide) (by unfold same;decide) (by decide)
  have u : (42,2,0)∈circuit := by decide
  rw [diff (42,2,0),ite_eq_right (avoid _ u),show val b low = 0 from g.set0,same0] at key
  apply (eq _ u).mp
  cases e : i H <;> cases f : j q <;> cases v : i (42,2,0) <;> simp_all
#print axioms clock4
end SquareLead
