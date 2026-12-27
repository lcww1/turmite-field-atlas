import HomeAccess
import Forward
/- Turn a physical continuation into a redirection certificate on the
   field immediately after a single write, even partway through a trip. -/
namespace SwitchCut
open West Flow Paint Axis
open Survival (Path Reaches)

inductive Tail : Board → Pose → List Pose → Prop where
  | done (b) : Tail b H []
  | more {b p xs} : p≠H → Tail (update b p) (F b p) xs → Tail b p (p::xs)

variable {a b : Board} {p q z : Pose} {l xs ys : List Pose}

theorem finish (r : Reach a H) (trip : Trip a b p l) (tail : Tail b p xs) :
    Path (F a) p xs H ∧ ∃ c, Trip a c H (xs.reverse ++ l) := by
  induction tail generalizing l with
  | done => exact ⟨.nil _,_,trip⟩
  | @more b p xs ne _ ih =>
    obtain ⟨steps,c,t⟩ := ih (.next trip (.inl ne))
    rw [frozenStep r trip (.inl ne)] at steps
    exact ⟨.step steps,c,by simpa using t⟩

theorem remaining (r : Reach a H) (trip : Trip a b p l) (tail : Tail b p xs) :
    Path (F b) p xs H := by
  obtain ⟨path,c,closed⟩ := finish r trip tail
  obtain ⟨i,labels⟩ := atHome r
  have start := track labels trip
  have complete := track labels closed
  apply Survival.keep path
  intro u mem
  have prior : u ∈ xs.reverse ++ l := List.mem_append.mpr (.inl (by simpa))
  obtain ⟨legal0,col⟩ := complete.earlier _ prior
  apply start.frozen _ legal0 col
  have nd := List.nodup_append.mp complete.simple
  exact fun v => nd.2.2 u (by simpa using mem) u v rfl

theorem sever (r : Reach a H) (trip : Trip a b p l) (step0 : p ≠ H ∨ l=[])
    (tail : Tail (update b p) (F b p) ys) (absent : z ∉ ys)
    (lead : Path (F b) H xs q) (outside : z ∉ xs) (diff : z≠q)
    (clean : ∀ u∈xs, ¬same u p) (pair : same q p) (opp : q≠p) (hq : legal q)
    (change0 : val b p=0 ∨ val b p=4) :
    ¬Reaches (F (update b p)) H z := by
  obtain ⟨i,labels⟩ := atHome r
  have hp := (track labels trip).current
  have next : F (update b p) q = F b p := by
    apply swap hq hp pair opp
    rw [atCell pair,change]
    rcases change0 with e|e <;> rw [e] <;> decide
  have intro0 : Path (F (update b p)) H xs q := by
    apply Survival.keep lead
    intro u mem
    unfold F
    rw [away b (clean u mem)]
  have rest : Path (F (update b p)) q (q::ys) H := by
    apply Path.step
    rw [next]
    exact remaining r (.next trip step0) tail
  exact Survival.misses (Survival.concat intro0 rest) (by simp) (by simp [outside,diff,absent])

/-- The two observed three-read preparations. Only the stated reads
    are needed for the outgoing positions. -/
theorem upperRoute (a : Board) (u : a 43 3=0) (v : a 42 3=5) (w : a 42 4=4) :
    play a (43,3,2) 3 =
    ([((43,3,2),0),((42,3,3),5),((42,4,0),4)],(41,4,3)) := by
  simp [play,put,nextPose,u,v,w]
theorem lowerRoute (a : Board) (u : a 43 (-4)=0) (v : a 43 (-5)=7) (w : a 42 (-5)=4) :
    play a (43,-4,1) 3 =
    ([((43,-4,1),0),((43,-5,2),7),((42,-5,3),4)],(42,-6,2)) := by
  simp [play,put,nextPose,u,v,w]
#print axioms remaining
#print axioms sever
#print axioms upperRoute
#print axioms lowerRoute
end SwitchCut
