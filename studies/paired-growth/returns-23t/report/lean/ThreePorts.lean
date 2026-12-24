import CentrePrefix
/- Three ways into the 16-pose circuit seen at 22.43 trillion.
   The hypotheses are on turns at home. A read at the centre itself is
   not required to have any particular digit for this distance result. -/
namespace ThreePorts
open West Paint Passage
def loop16 : List Pose := [(44,0,2),(43,0,3),(43,1,0),(42,1,3),
  (42,2,0),(41,2,3),(41,3,0),(42,3,1),(42,2,2),(43,2,1),
  (43,3,0),(44,3,1),(44,2,2),(43,2,3),(43,1,2),(44,1,1)]
def entries : List (Pose × Nat) := [((41,2,1),11),((41,3,2),10),((42,1,1),13)]
def atIndex (e : Pose × Nat) (j : Nat) :=
  if j=0 then e.1 else loop16.getD ((16-e.2+j)%16) H
def rule (e : Pose × Nat) (p : Pose) : Nat :=
  if (p.1,p.2.1)=(e.1.1,e.1.2.1) ∨ (p.1,p.2.1) ∈ [(42,2),(43,2),(43,1)] then 1 else 5
def ready (a : Board) (e : Pose × Nat) :=
  ∀ q∈loop16, left (val a q) ↔ left (rule e q)
set_option maxRecDepth 6000
set_option maxHeartbeats 3000000

theorem geometry : ∀ e∈entries, atIndex e e.2=(44,0,2) ∧ ∀ j∈List.range e.2,
    atIndex e j≠H ∧ nextPose (atIndex e j) (rule e (atIndex e j))=atIndex e (j+1) ∧
    ∃ q∈loop16, same (atIndex e j) q ∧ rule e q=rule e (atIndex e j) := by
  unfold same;decide +kernel

theorem arrival {a : Board} {e : Pose × Nat} {s : State}
    (r : Reach a H) (u : e∈entries) (intact : ready a e)
    (t : along a s) (pos : s.2=e.1) :
    along a (walk s e.2) ∧ (walk s e.2).2=(44,0,2) := by
  obtain ⟨hit,arcs⟩ := geometry e u
  have claim (n : Nat) (h : n≤e.2) :
      along a (walk s n) ∧ (walk s n).2=atIndex e n := by
    induction n with
    | zero => exact ⟨t,pos⟩
    | succ n ih =>
      obtain ⟨prev,w⟩ := ih (by omega)
      obtain ⟨ne,turn,q,mem,c,eq⟩ := arcs n (List.mem_range.mpr (by omega))
      obtain ⟨v,z⟩ := advance r prev (by rw [w];exact ne)
      rw [walk]
      refine ⟨v,z.trans ?_⟩
      have x := intact q mem
      rw [eq,← atCell (b:=a) c] at x
      rw [w]
      exact (keep _ x).trans turn
  rw [←hit];exact claim e.2 (by omega)
#print axioms arrival
end ThreePorts
