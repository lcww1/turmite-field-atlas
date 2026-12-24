import CentreTime
namespace FirstCentreCut
open West Flow Paint Axis Passage CentreLoop CentreTime
variable {a b : Board} {p : Pose} {l : List Pose} {n t : Nat}
set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

def point : Nat → Pose
  | 0 => south
  | n+1 => nextPose (point n) (want (point n))
def indices := List.range 44

theorem enumeration : (∀ z∈circuit, ∃ i∈indices, point i = z) ∧
    ∀ i∈indices, point i ∈ circuit ∧ legal (point i) ∧ point i ≠ H := by
  simp only [legal]
  decide +kernel

theorem rootDigit (r : Reach a H) (d : a 44 0=1)
    (prior : ∀ i≤n, intact (walk (a,H) i).1) : (walk (a,H) n).1 44 0=1 := by
  induction n with
  | zero => exact d
  | succ n ih =>
    have h := fun i (le : i≤n) => prior i (by omega)
    have g := untilBreak (s:=(a,H)) (CentreLoop.start r (prior 0 (by omega))) h
    have ne := blocked g
    have active : ¬(44=(walk (a,H) n).2.1 ∧ 0=(walk (a,H) n).2.2.1) := by omega
    simp only [walk,tick,update,put,ite_eq_right active]
    exact ih h

theorem lit (g : Guard b p) {j : Label} (hj : linked b j (pendingOut j p))
    (u : j north=true) (odd : b 44 0=1) : ∀ q∈circuit, j q=true := by
  have initial : j south=true := by
    have e := hj.2.1 south north (by simp [south,legal]) (by simp [north,legal])
      (by simp [same,south,north]) (by decide)
    exact (e.mpr (by simp [val,south,odd])).trans u
  intro q mem
  obtain ⟨k,atK,rfl⟩ := enumeration.1 q mem
  clear mem
  induction k with
  | zero => exact initial
  | succ k ih =>
    have prev : k∈indices := by simp [indices] at atK ⊢;omega
    obtain ⟨v,leg,_⟩ := enumeration.2 k prev
    obtain ⟨next,_,ne⟩ := enumeration.2 _ atK
    have other : point (k+1)≠p := fun e => g.outside (e ▸ next)
    have step := hj.1 (point k) leg
    rw [F,keep _ (g.ok _ v),← point] at step
    simp only [pendingOut,Paint.flip,ite_eq_right ne,ite_eq_right other] at step
    exact step.symm.trans (ih prev)

theorem atCut (h : timed a t) (d : a 44 0=1) (tr : Trip a b p l)
    (prior : ∀ i≤l.length, intact (walk (a,H) i).1)
    (cut : ¬intact (update b p)) : p∈ports ∧ val b p=0 ∧ t%8=4 := by
  have g := guarded h.1 tr prior
  obtain ⟨mem,digit⟩ := firstSwitch h.1 tr prior cut
  have other : ∀ u∈ports, u≠H ∧ ∃ v∈circuit, same u v ∧ u≠v ∧ legal v := by
    simp only [same,legal];decide +kernel
  obtain ⟨ne,q,atq,pair,opp,leg⟩ := other p mem
  obtain ⟨j,hj,u,eq⟩ := arrive h tr ne
  have one := rootDigit h.1 d prior
  rw [Earlier.physical tr] at one
  have qTrue := lit g hj u one _ atq
  have rel := hj.2.1 p q (colours g.real).1 leg pair opp
  rw [digit,qTrue,eq] at rel
  exact ⟨mem,digit,by have := h.2.1;omega⟩

theorem shift (s : State) (m i : Nat) : walk s (m+i) = walk (walk s m) i := by
  induction i with
  | zero => rfl
  | succ i ih => rw [← Nat.add_assoc,walk,ih,walk]

theorem restart (a : Board) (n : Nat) :
    ∃ m b l, walk (a,H) m=(b,H) ∧ m+List.length l=n ∧
      Trip b (walk (a,H) n).1 (walk (a,H) n).2 l := by
  induction n with
  | zero => exact ⟨0,a,[],rfl,rfl,.beginTrip⟩
  | succ n ih =>
    obtain ⟨m,b,l,pos,e,tr⟩ := ih
    rw [walk]
    generalize eq : walk (a,H) n = z at tr ⊢
    rcases z with ⟨c,p⟩
    change Trip b c p l at tr
    by_cases here : p=H
    · subst p
      exact ⟨n,c,[H],eq,rfl,.next .beginTrip (.inr rfl)⟩
    · exact ⟨m,b,p::l,pos,by simp;omega,.next tr (.inl here)⟩

/-- From a single home on the blank trajectory, for an arbitrary
    number of physical steps up to the first change of any loop turn. -/
theorem firstChange (atHome : walk blank t=(a,H)) (d : a 44 0=1)
    (prior : ∀ i≤n, intact (walk (a,H) i).1)
    (cut : ¬ intact (walk (a,H) (n+1)).1) :
    let state := walk (a,H) n
    state.2∈ports ∧ val state.1 state.2=0 ∧
    ∃ m b l, walk (a,H) m=(b,H) ∧ m+List.length l=n ∧
      Trip b state.1 state.2 l ∧ (t+m)%8=4 := by
  obtain ⟨m,b,l,pos,e,tr⟩ := restart a n
  have h := CentreTime.home (a:=b) (t:=t+m) (by rw [shift,atHome,pos])
  have one := rootDigit (CentreTime.home atHome).1 d (n:=m)
    (fun i le => prior i (by omega))
  rw [pos] at one
  have prev (i : Nat) (le : i≤l.length) : intact (walk (b,H) i).1 := by
    rw [← pos,← shift]
    exact prior _ (by omega)
  obtain ⟨mem,digit,phase⟩ := atCut h one tr prev cut
  exact ⟨mem,digit,m,b,l,pos,e,tr,phase⟩
#print axioms firstChange
end FirstCentreCut
