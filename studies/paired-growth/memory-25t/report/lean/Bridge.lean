import Deadline
/- A finite prediction for the entire trip following a reconnection.
   The old interior need only keep its turns, even when a digit changes. -/
namespace Bridge
open West Flow Paint Axis PairBounds Passage
open Survival (Path SameOn)
variable {a b c : Board} {p q : Pose} {xs l : List Pose}
def N : Pose := (1,-1,0)
def T : Pose := (0,-1,1)

/-- Actual physical departure poses, in time order. -/
def trace (s : State) : Nat → List Pose
  | 0 => []
  | n+1 => s.2 :: trace (tick s) n

theorem shift (s : State) (i : Nat) : walk s (i+1) = walk (tick s) i := by
  induction i with
  | zero => rfl
  | succ i ih => rw [walk,ih]; rfl

theorem run (r : Reach a H) (t : Trip a b p l) (path : Path (F a) p xs q)
    (clear : H ∉ xs) :
    trace (b,p) xs.length = xs ∧ (walk (b,p) xs.length).2 = q := by
  induction path generalizing b l with
  | nil => exact ⟨rfl,rfl⟩
  | @step x y xs go ih =>
    have different : x ≠ H := fun e => clear (by simp [e])
    have h := frozenStep r t (.inl different)
    have next := Trip.next t (.inl different)
    rw [h] at next
    have after := ih next (fun m => clear (List.mem_cons_of_mem _ m))
    have agree : tick (b,x) = (update b x,F a x) := Prod.ext rfl h
    rw [List.length_cons,trace,shift,agree,after.1]
    exact ⟨rfl,after.2⟩

def Exact (a : Board) (xs : List Pose) :=
  trace (a,H) xs.length = xs ∧ (walk (a,H) xs.length).2 = H ∧ H ∉ xs.tail

theorem first (r : Reach a H) (path : Path (F a) (F a H) xs H) (clear : H ∉ xs) :
    Exact a (H :: xs) := by
  have v := run r (Trip.next .beginTrip (.inr rfl)) path clear
  unfold Exact
  rw [List.length_cons,trace,shift]
  exact ⟨congrArg (List.cons H) v.1,v.2,clear⟩

def right (d : Nat) := ¬PairBounds.left d

/-- H exits east. Insert the part after W and before N between two
    fixed pairs. A target at index i of xs is reached at offset i+2. -/
theorem east (r : Reach b H) (was : right (val a E))
    (now : right (val b H)) (turn : PairBounds.left (val b E))
    (path : Path (F a) (F a W) xs N)
    (keep : SameOn (F a) (F b) xs) (clear : H ∉ xs) :
    Exact b (H :: E :: (xs ++ [N,D])) := by
  have u : b 0 (-1) = b 0 0 := atHomeSymmetric r 0 0
  have v : b 1 (-1) = b 1 0 := atHomeSymmetric r 1 0
  unfold right PairBounds.left val H E at *
  have h : F b H = E := by simp [F,H,E,val,nextPose,now]
  have e : F b E = F a W := by simp [F,E,W,val,nextPose,was,turn]
  have n : F b N = D := by simp [F,N,D,val,nextPose,v,turn]
  have d : F b D = H := by simp [F,D,H,val,nextPose,u,now]
  apply first r
  · rw [h]
    apply Path.step
    rw [e]
    apply Survival.concat (Survival.keep path keep)
    apply Path.step
    rw [n];apply Path.step;rw [d];exact .nil _
  · simp [H,N,D,clear]

/-- H exits west. The selected segment is now after S and before T. -/
theorem west (r : Reach b H) (was : right (val a H))
    (now : PairBounds.left (val b H))
    (path : Path (F a) (F a S) xs T)
    (keep : SameOn (F a) (F b) xs) (clear : H ∉ xs) :
    Exact b (H :: (xs ++ [T])) := by
  have u : b 0 (-1) = b 0 0 := atHomeSymmetric r 0 0
  unfold right PairBounds.left val H at *
  have h : F b H = F a S := by simp [F,H,S,val,nextPose,now,was]
  have d : F b T = H := by simp [F,T,H,val,nextPose,u,now]
  apply first r
  · rw [h]
    apply Survival.concat (Survival.keep path keep)
    apply Path.step;rw [d];exact .nil _
  · simp [H,T,clear]

#print axioms east
#print axioms west
end Bridge
