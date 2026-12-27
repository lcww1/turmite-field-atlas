import LowGate
/- At a paired west switch, either side of the unit square can give
   the same four-step rise. The two inner turns decide the short diversion. -/
namespace Bypass
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment
variable {a b start : Board} {s : State} {k n : Nat} {l : List Pose} {p : Pose}

def joint (k : Nat) : Pose := (-55,2*(k:Int)+1,0)
def safe (p : Pose) : Prop :=
  0 ≤ p.2.1 ∧ p.2.1 ≤ 75 ∧ -56 ≤ p.1 ∧ p.1 ≤ 77

def bridge (a : Board) (m : Nat) :=
    left (a (-54) (2*(m:Int)-1)) ∧ left (a (-54) (2*(m:Int)))

def ready (a : Board) (k : Nat) :=
  ∀ m, k<m → m<38 → ¬left (a (-55) (2*(m:Int))) → bridge a m

theorem add (s : State) (i j : Nat) : walk (walk s i) j = walk s (i+j) := by
  induction j with
  | zero => rfl
  | succ j ih => rw [walk,ih];rfl

theorem step (r : Reach a H) (v : along a s) (here : s.2=p) (ne : p ≠ H) :
    along a (tick s) ∧ (tick s).2=F a p := by
  obtain ⟨t,h⟩ := advance r v (by rwa [here])
  exact ⟨t,by rw [h,here]⟩

def lowStrip (p : Pose) := safe p ∧ p.2.1<75 ∧ p.1<76

theorem four {u v w : Pose} (r : Reach a H) (t : along a s) (loc : s.2=joint k)
    (start0 : F a (joint k) = u) (b1 : F a u = v) (b2 : F a v = w)
    (end0 : F a w = joint (k+1))
    (ordinary : u ≠ H ∧ v ≠ H ∧ w ≠ H)
    (bounds : lowStrip (joint k) ∧ lowStrip u ∧ lowStrip v ∧ lowStrip w) :
    along a (walk s 4) ∧ (walk s 4).2=joint (k+1) ∧
      ∀ i<4, lowStrip (walk s i).2 := by
  obtain ⟨t1,p1⟩ := step r t loc (by simp [joint,H])
  rw [start0] at p1
  obtain ⟨t2,p2⟩ := step r t1 p1 ordinary.1
  rw [b1] at p2
  obtain ⟨t3,p3⟩ := step r t2 p2 ordinary.2.1
  rw [b2] at p3
  obtain ⟨t4,p4⟩ := step r t3 p3 ordinary.2.2
  rw [end0] at p4
  refine ⟨t4,p4,?_⟩
  intro i hi
  rcases (show i=0 ∨ i=1 ∨ i=2 ∨ i=3 by omega) with e|e|e|e
  · subst i; exact loc.symm ▸ bounds.1
  · subst i; change lowStrip (tick s).2;rw [p1];exact bounds.2.1
  · subst i; change lowStrip (tick (tick s)).2;rw [p2];exact bounds.2.2.1
  · subst i; change lowStrip (tick (tick (tick s))).2;rw [p3];exact bounds.2.2.2

theorem rise (r : Reach a H) (t : along a s) (loc : s.2=joint k) (bound : k<37)
    (blank : untouched a) (pairs : paired a)
    (inner : ¬left (a (-55) (2*((k+1:Nat):Int))) → bridge a (k+1)) :
    along a (walk s 4) ∧ (walk s 4).2=joint (k+1) ∧
      ∀ i<4, lowStrip (walk s i).2 := by
  have pair := pairs (2*((k+1:Nat):Int)) (by omega) (by omega) (by omega)
  rw [show 2*((k+1:Nat):Int)-1=2*(k:Int)+1 by omega] at pair
  by_cases act : left (a (-55) (2*((k+1:Nat):Int)))
  · have first : left (a (-55) (2*(k:Int)+1)) := by rwa [← pair]
    apply four (u:=(-56,2*(k:Int)+1,3)) (v:=(-56,2*((k+1:Nat):Int),0))
      (w:=(-55,2*((k+1:Nat):Int),1)) r t loc
    · simp only [F,val,joint];rw [keep _ (c:=1) (iff_of_true first (by decide))];simp [nextPose]
    · simp only [F,val];rw [blank];simp [nextPose];omega
    · simp only [F,val];rw [blank];simp [nextPose]
    · simp only [F,val,joint];rw [keep _ (c:=1) (iff_of_true act (by decide))];simp [nextPose]
    all_goals simp [lowStrip,safe,joint,H] <;> omega
  · obtain ⟨low,high⟩ := inner act
    rw [show 2*((k+1:Nat):Int)-1=2*(k:Int)+1 by omega] at low
    have first : ¬left (a (-55) (2*(k:Int)+1)) := by rwa [← pair]
    apply four (u:=(-54,2*(k:Int)+1,1)) (v:=(-54,2*((k+1:Nat):Int),0))
      (w:=(-55,2*((k+1:Nat):Int),3)) r t loc
    · simp only [F,val,joint];rw [keep _ (c:=5) (iff_of_false first (by decide))];simp [nextPose]
    · simp only [F,val];rw [keep _ (c:=1) (iff_of_true low (by decide))];simp [nextPose];omega
    · simp only [F,val];rw [keep _ (c:=1) (iff_of_true high (by decide))];simp [nextPose]
    · simp only [F,val,joint];rw [keep _ (c:=5) (iff_of_false act (by decide))];simp [nextPose]
    all_goals simp [lowStrip,safe,joint,H] <;> omega

theorem climb (r : Reach a H) (blank : untouched a) (rim : clear a) (pairs : paired a)
    (len : n+k=37) (t : along a s) (loc : s.2=joint k) (ok : ready a k) :
    along a (walk s (4*n+2)) ∧ (walk s (4*n+2)).2=(-56,76,0) ∧
      ∀ i<4*n+2, safe (walk s i).2 := by
  induction n generalizing k s with
  | zero =>
    have eq : k = 37 := by omega
    subst k
    have one : a (-55) 75 = 1 := rim _ _ (by decide) (by unfold frontier;decide)
    obtain ⟨t1,p1⟩ := step r t loc (by decide)
    have u : F a (joint 37) = (-56,75,3) := by
      change nextPose (-55,75,0) (a (-55) 75) = _
      rw [one];rfl
    rw [u] at p1
    obtain ⟨t2,p2⟩ := step r t1 p1 (by decide)
    have v : F a (-56,75,3) = (-56,76,0) := by
      change nextPose (-56,75,3) (a (-56) 75) = _
      rw [blank];rfl
    rw [v] at p2
    refine ⟨t2,p2,?_⟩
    intro i hi
    rcases (show i=0 ∨ i=1 by omega) with e|e
    · subst i;change safe s.2;rw [loc];unfold safe;decide
    · subst i;change safe (tick s).2;rw [p1];unfold safe;decide
  | succ n ih =>
    obtain ⟨t1,p1,safe0⟩ := rise r t loc (by omega) blank pairs (ok _ (by omega) (by omega))
    obtain ⟨u,v,safe1⟩ := ih (k:=k+1) (by omega) t1 p1
      (fun j lo hi => ok j (by omega) hi)
    rw [add] at u v
    rw [show 4*(n+1)+2=4+(4*n+2) by omega]
    refine ⟨u,v,?_⟩
    intro i hi
    by_cases h : i<4
    · exact (safe0 i h).1
    have e := safe1 (i-4) (by omega)
    rwa [add,show 4+(i-4)=i by omega] at e

theorem crossed (bound : k<38) (blank : untouched a) (rim : clear a)
    (pairs : paired a) (ok : ready a k)
    (r : Reach a H) (t : along a s) (loc : s.2=joint k) :
    success s (150-4*k) := by
  obtain ⟨t1,p1,prior⟩ := climb (n:=37-k) r blank rim pairs (by omega) t loc ok
  rw [show 4*(37-k)+2=150-4*k by omega] at t1 p1 prior
  have c := crossing r rim t1 p1
  simp only [add] at c
  exact ⟨prior,p1,c⟩

theorem timing (pair0 : paired start) (clear0 : clear start) (blank0 : untouched start)
    (w : Waiting start a) (bar : barred a) (r : Reach a H) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    ∃ k < 38, orbit a n = west k ∧ (ready a k → success (b,p) (150-4*k)) := by
  obtain ⟨k,hk,gate,turn⟩ := firstWest pair0 w bar r trip len prior out
  have location := (geometry r trip).1
  rw [len,orbit,gate,enter hk (gate ▸ turn)] at location
  have same : slot (4*k+2) = joint k := by
    have sm : 4*k+2 ≤ 570 := by omega
    have lim : 4*k+2 < 152 := by omega
    have m : (4*k+2)%2=0 := by omega
    have j : (4*k+2)%4=2 := by omega
    simp [slot,upperSlot,joint,sm,lim,m,j] <;> omega
  exact ⟨k,hk,gate,fun ok => crossed hk (preserveWest w blank0) (protectedRim w clear0)
    (after w pair0) ok r ⟨_,trip⟩ (location.symm.trans same)⟩

#print axioms rise
#print axioms timing
end Bypass
