import FirstCentreCut
/- The intermediate eight-pose circuit. No assumption that the 24-pose
   partner will ever be connected to a physical return from home. -/
namespace Approach
open West Flow Paint Axis Passage
variable {a b : Board} {p : Pose} {l : List Pose} {n : Nat}
def loop8 : List Pose := [(44,4,2),(43,4,3),(43,5,0),(44,5,1),
                         (44,6,0),(45,6,1),(45,5,2),(44,5,3)]
def want (q : Pose) := if q.1=44 ∧ q.2.1=5 then 3 else 5
def intact (a : Board) := ∀ q∈loop8, left (val a q) ↔ left (want q)
local instance (q : Pose) : Decidable (legal q) := by unfold legal; infer_instance
theorem closed : ∀ t∈loop8, ∃ q∈loop8, legal q ∧ nextPose q (want q)=t := by
  decide +kernel

theorem outside (r : Reach a H) (tr : Trip a b p l)
    (prior : ∀ i<l.length, intact (walk (a,H) i).1) : p∉loop8 := by
  induction tr with
  | beginTrip => decide
  | @next c v k tr _ ih =>
    intro enter
    obtain ⟨q,mem,leg,e⟩ := closed _ enter
    have ok := prior k.length (by simp)
    rw [Earlier.physical tr] at ok
    have eq : F c q = F c v := (keep q (ok q mem)).trans e
    have before := ih (fun i h => prior i (by simp;omega))
    exact before ((inject c leg (colours (Earlier.realAt r tr)).1 eq) ▸ mem)

def ports : List Pose := [(43,4,1),(43,5,2),(44,6,2),(45,6,3)]
-- The two exclusions come from the centre loop and the upper search
-- with all five circuits removed. They are separate hypotheses here.
theorem options : ∀ q∈loop8, ∀ d ∈ [0,1,2,3],
    legal (q.1,q.2.1,d) → (q.1,q.2.1,d)∉loop8 →
    (q.1,q.2.1,d)≠(44,4,0) → (q.1,q.2.1,d)≠(45,5,0) →
    (q.1,q.2.1,d)∈ports ∧ ¬left (want q) := by
  simp only [legal,left]
  decide +kernel

theorem first (r : Reach a H) (tr : Trip a b p l)
    (prior : ∀ i≤l.length, intact (walk (a,H) i).1)
    (s : p≠(44,4,0)) (t : p≠(45,5,0))
    (cut : ¬intact (update b p)) : p∈ports ∧ val b p=0 := by
  have out := outside r tr (fun i h => prior i (by omega))
  have ok := prior _ (Nat.le_refl _)
  rw [Earlier.physical tr] at ok
  change intact b at ok
  have real := Earlier.realAt r tr
  apply Classical.byContradiction
  intro ne
  apply cut
  intro q member
  by_cases eq : same q p
  · have leg := (colours real).1
    have opts := options q member p.2.2 (by simp;unfold legal at leg;omega)
    simp only [eq.1,eq.2] at opts
    obtain ⟨mem,no⟩ := opts leg out s t
    have h := ok q member
    rw [atCell eq] at h ⊢
    rw [change]
    have bound : val b p<10 := smallDigits real _ _
    have notzero : val b p ≠ 0 := fun h => ne ⟨mem,h⟩
    unfold left at *
    omega
  · rw [away b eq]
    exact ok q member

theorem after (b : Board) (u : b 44 6=1) (v : b 45 6=6) (w : b 45 5=6)
    (x : b 44 5=3) (y : b 44 4=0) :
    play b (44,6,2) 5 = ([((44,6,2),1),((45,6,1),6),((45,5,2),6),
                           ((44,5,3),3),((44,4,2),0)],(43,4,3)) := by
  simp [play,put,nextPose,u,v,w,x,y]
#print axioms outside
#print axioms first
#print axioms after

-- The four interior poses form a region whose only other possible
-- predecessors are on the three specified supporting circuits.
def pocket : List Pose := [(45,5,0),(45,4,3),(46,4,2),(46,5,1)]
def rim : List Pose := [(45,4,1),(46,4,0),(46,5,3),(45,5,2)]
theorem entrance (q : Pose) (u : legal q) (d : Nat) (step : nextPose q d ∈ pocket) :
    q∈rim ∨ q∈pocket := by
  rcases q with ⟨x,y,h⟩
  simp [legal] at u
  simp [pocket,nextPose] at step
  simp [rim,pocket]
  split at step <;> simp at step <;> omega

theorem excluded (r : Reach a H) (tr : Trip a b p l)
    (stop : ∀ v∈l, v∉rim) : p∉pocket := by
  induction tr with
  | beginTrip => decide
  | @next c v k tr _ ih =>
    intro mem
    have old := ih (fun q e => stop q (List.mem_cons_of_mem v e))
    exact (entrance v (colours (Earlier.realAt r tr)).1 (val c v) mem).elim
      (stop v (by simp)) old

theorem four (r : Reach a H) (tr : Trip a b p l)
    (prior : ∀ i≤l.length, intact (walk (a,H) i).1)
    (s : p≠(44,4,0)) (stop : ∀ v∈l, v∉rim)
    (cut : ¬intact (update b p)) : p∈ports ∧ val b p=0 :=
  first r tr prior s (fun e => excluded r tr stop (e.symm ▸ (by decide : (45,5,0)∈pocket))) cut
#print axioms four
end Approach
