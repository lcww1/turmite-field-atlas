import Earlier
import Centre
/- The centre circuit at 19 trillion moves. The guard is a condition on
   turns. Neither a particular future wait nor a return is assumed. -/
namespace CentreLoop
open West Flow Paint Axis Passage
variable {a b : Board} {p : Pose} {s : State} {n t : Nat} {l : List Pose}
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def circuit : List Pose :=
  [(44,0,2),(45,0,1),(45,-1,2),(44,-1,3),(44,-2,2),
   (43,-2,3),(43,-1,0),(42,-1,3),(42,-2,2),(43,-2,1),
   (43,-3,2),(42,-3,3),(42,-4,2),(41,-4,3),(41,-3,0),
   (40,-3,3),(40,-2,0),(41,-2,1),(41,-3,2),(42,-3,1),
   (42,-2,0),(41,-2,3),(41,-1,0),(42,-1,1),(42,0,0),
   (41,0,3),(41,1,0),(42,1,1),(42,2,0),(41,2,3),
   (41,1,2),(40,1,3),(40,2,0),(41,2,1),(41,3,0),
   (42,3,1),(42,2,2),(43,2,1),(43,1,2),(42,1,3),
   (42,0,2),(43,0,1),(43,1,0),(44,1,1)]

def ports : List Pose :=
  [(40,1,1),(40,2,2),(41,0,1),(41,3,2),
   (42,3,3),(43,2,3),(44,1,3),(45,0,3)]

def want (z : Pose) := if (z.1,z.2.1) ∈
  [(41,-3),(41,2),(42,-3),(42,-2),(42,-1),(42,0),
   (42,1),(42,2),(43,-1),(43,0),(44,-1),(44,0)] then 1 else 5
def intact (a : Board) := ∀ q∈circuit, left (val a q) ↔ left (want q)

local instance (q : Pose) : Decidable (legal q) := by unfold legal; infer_instance
theorem closed : ∀ t ∈ circuit, ∃ q ∈ circuit, legal q ∧ nextPose q (want q) = t := by
  decide +kernel

structure Guard (a : Board) (p : Pose) : Prop where
  real : Reach a p
  ok : intact a
  outside : p ∉ circuit
  shortcut : p ≠ (43,0,3)

theorem start (r : Reach a H) (f : intact a) : Guard a H :=
  ⟨r,f,by decide,by decide⟩

theorem blocked (g : Guard a p) : ¬(p.1=44 ∧ p.2.1=0) := by
  intro u
  exact g.outside ((Centre.heading g.real u.1 u.2).symm ▸ (by decide : (44,0,2)∈circuit))

theorem out (g : Guard a p) : F a p ∉ circuit := by
  intro bad
  obtain ⟨q,mem,leg,e⟩ := closed _ bad
  have eq : F a q = F a p := (keep q (g.ok q mem)).trans e
  exact g.outside ((inject a leg (colours g.real).1 eq) ▸ mem)

theorem noShort (g : Guard a p) : F a p ≠ (43,0,3) := by
  intro h
  have eq : same p (44,0,2) := source (q:=(44,0,2)) (c:=val a p) (d:=5) h
  exact blocked g eq

theorem nextGuard (g : Guard a p) (next : intact (update a p)) :
    Guard (update a p) (F a p) := ⟨.step g.real,next,out g,noShort g⟩

theorem untilBreak (initial : Guard s.1 s.2) (prior : ∀ i≤n, intact (walk s i).1) :
    Guard (walk s n).1 (walk s n).2 := by
  induction n with
  | zero => exact initial
  | succ n ih => exact nextGuard (ih (fun i le => prior i (by omega))) (prior (n+1) (by omega))

local instance (d : Nat) : Decidable (left d) := by unfold left;infer_instance
theorem options : ∀ q ∈ circuit, ∀ d ∈ [0,1,2,3],
    0 ≤ q.2.1 → legal (q.1,q.2.1,d) → (q.1,q.2.1,d)∉circuit → (q.1,q.2.1,d)≠(44,0,0) → (q.1,q.2.1,d)≠(43,0,3) →
    (q.1,q.2.1,d)∈ports ∧ ¬left (want q) := by
  simp only [legal,left]
  decide +kernel


theorem mirror : ∀ q ∈ circuit, ∃ v ∈ circuit,
    v.1=q.1 ∧ v.2.1= -1-q.2.1 ∧ want v=want q := by
  decide +kernel

theorem above (r : Reach a H) (tr : Trip a b p l)
    (prior : ∀ i≤l.length, intact (walk (a,H) i).1)
    (cut : ¬intact (update b p)) : 0 ≤ p.2.1 := by
  by_cases low : p.2.1<0
  · obtain ⟨i,le,eq⟩ := Earlier.reflectedWrite r tr low
    apply False.elim
    apply cut
    intro q mem
    by_cases atP : same q p
    · obtain ⟨v,vm,x,y,w⟩ := mirror _ mem
      have ok := prior i le v vm
      simp only [val,x,y,w,atP.1,atP.2,eq] at ok ⊢
      exact ok
    · have cur := prior _ (Nat.le_refl _) q mem
      rw [Earlier.physical tr] at cur
      rw [away b atP]
      exact cur
  · omega

theorem first (up : 0 ≤ p.2.1) (g : Guard a p) (cut : ¬intact (update a p)) : p∈ports ∧ val a p=0 := by
  apply Classical.byContradiction
  intro ne
  apply cut
  intro q member
  by_cases eq : same q p
  · have leg := (colours g.real).1
    have bad : p≠(44,0,0) := by intro e;have := northAt g.real e;omega
    have opts := options q member p.2.2 (by simp; unfold legal at leg; omega)
    simp only [eq.1,eq.2] at opts
    obtain ⟨mem,no⟩ := opts up leg g.outside bad g.shortcut
    have t := g.ok q member
    rw [atCell eq] at t ⊢
    rw [change]
    have bound : val a p<10 := smallDigits g.real _ _
    have notzero : val a p ≠ 0 := fun h => ne ⟨mem,h⟩
    unfold left at *
    omega
  · rw [away a eq]
    exact g.ok q member


theorem guarded (r : Reach a H) (tr : Trip a b p l)
    (prior : ∀ i≤l.length, intact (walk (a,H) i).1) : Guard b p := by
  have g := untilBreak (s:=(a,H)) (start r (prior 0 (by omega))) prior
  rw [Earlier.physical tr] at g
  exact g

theorem firstSwitch (r : Reach a H) (tr : Trip a b p l)
    (prior : ∀ i≤l.length, intact (walk (a,H) i).1)
    (cut : ¬intact (update b p)) : p∈ports ∧ val b p=0 :=
  first (above r tr prior cut) (guarded r tr prior) cut
#print axioms blocked
#print axioms firstSwitch
end CentreLoop
