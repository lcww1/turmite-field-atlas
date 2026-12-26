import TripClock
/- Incoming labels at the axis, including the phase at the origin. -/
namespace North35
open West Flow Paint Axis

variable {a b : Board} {p q : Pose} {i : Label} {t : Nat} {l : List Pose}

inductive Homes : Board → Nat → Prop where
  | blank : Homes (fun _ _ => 0) 0
  | more {a b : Board} {t : Nat} {l : List Pose} : Homes a t → Trip a b H l → l ≠ [] → Homes b (t+l.length)

def fixed (i : Label) := ∀ x : Int, x ≠ 0 → legal (x,0,0) → i (x,0,0) = true

theorem axisFree (r : Reach a H) (u : Trip a b p l) :
    Reach b p ∧ ∀ x : Int, x ≠ 0 → (x,0,0) ∉ l := by
  induction u with
  | beginTrip => exact ⟨r,by simp⟩
  | @next b p l tr _ ih =>
    refine ⟨.step ih.1,?_⟩
    intro x ne mem
    rcases List.mem_cons.mp mem with e|mem
    · exact ne (northAt ih.1 e.symm)
    · exact ih.2 x ne mem

theorem parity (h : Homes a t) :
    Reach a H ∧ t%4=0 ∧ ∃ i, linked a i i ∧ fixed i ∧ (i H = true ↔ t%8=0) := by
  induction h with
  | blank =>
    have fix : pendingOut paint H=paint := by
      funext z;by_cases e : z=H <;> simp [pendingOut,Paint.flip,e]
    refine ⟨.origin,rfl,paint,by simpa only [fix] using start,?_,by decide⟩
    intro x _ v
    simp [paint]
    simp [legal] at v
    omega
  | @more a b t l _ tr ne ih =>
    obtain ⟨r,m,i,h,f,rh⟩ := ih
    obtain ⟨j,hj,diff⟩ := TripClock.labels r h tr
    have fix : pendingOut j H=j := by
      funext z;by_cases e : z=H <;> simp [pendingOut,Paint.flip,e]
    rw [fix] at hj
    have n := TripClock.period r tr ne
    obtain ⟨reach,away⟩ := axisFree r tr
    refine ⟨reach,by omega,j,hj,?_,?_⟩
    · intro x e v
      rw [diff,ite_eq_right (away _ e),f x e v]
    · rw [diff H,ite_eq_left (TripClock.firstHome tr ne)]
      cases c : i H <;> simp [c] at rh ⊢ <;> omega

/-- Non-home frozen path, including endpoints. -/
inductive Arc (a : Board) : Pose → Pose → Prop where
  | stop {p : Pose} : p ≠ H → Arc a p p
  | go {p q : Pose} : p ≠ H → Arc a (F a p) q → Arc a p q

theorem cross (h : linked a i i) (f : fixed i) (u : Arc a p q) (v : legal p) :
    i p = i q ∧ (p.2.1 < 0 → 0 ≤ q.2.1 → i p = true) := by
  induction u with
  | stop => exact ⟨rfl,by omega⟩
  | @go p q _ tail ih =>
    have w := valid a p v
    have e := h.1 _ v
    obtain ⟨eq,up⟩ := ih w
    refine ⟨e.trans eq,?_⟩
    intro neg pos
    rw [e]
    by_cases low : (F a p).2.1 < 0
    · exact up low pos
    have neq : F a p ≠ H := by cases tail <;> assumption
    have mid : rev (F a p) = F a p := ascent v (val a p) neg (Int.not_lt.mp low)
    generalize F a p = z at w neq mid low ⊢
    rcases z with ⟨x,y,d⟩
    have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by simp [legal] at w;omega
    rcases hd with rfl|rfl|rfl|rfl <;> simp [rev] at mid low
    · have : y=0 := by omega
      subst y;exact f x (by simpa [H] using neq) w
    · omega

theorem centre (h : linked a i i) (f : fixed i) :
    i (44,0,2) = true ↔ a 44 0 % 2 = 1 := by
  have e := h.2.1 (44,0,2) (44,0,0) (by simp [legal]) (by simp [legal])
    (by exact ⟨rfl,rfl⟩) (by decide)
  rwa [f 44 (by decide) (by simp [legal])] at e

theorem opposite (h : linked a i i) (phase : i H = true ↔ t%8=0) (m : t%4=0)
    (v : legal p) (w : legal q) (s : same p q) (ne : p ≠ q) (eq : i p=i H) :
    i q = true ↔ (val a p + t/4)%2=1 := by
  have e := h.2.1 _ _ v w s ne
  rw [eq] at e
  cases c : i H <;> cases d : i q <;> simp [c,d] at phase e ⊢ <;> omega

#print axioms parity
#print axioms cross
#print axioms centre
#print axioms opposite
end North35
