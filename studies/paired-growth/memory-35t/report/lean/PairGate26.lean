import Marker26
import TripClock

/- The two upward poses start on distinct, small frozen circuits.
   The trip containing the first switch still avoids both. -/
namespace PairGate
open West Flow Paint Axis MarkerPair Passage
variable {a b : Board} {p : Pose} {s : State} {l : List Pose} {n t : Nat}

def circuit : List Pose :=
  [(47,10,3),(47,11,0),(48,11,1),(48,10,2),
   (47,9,0),(48,9,1),(48,8,2),(47,8,3),(47,7,2),(48,7,1),
   (48,6,2),(47,6,3),(47,7,0),(46,7,3),(46,8,0),(47,8,1)]

def ports : List Pose :=
  [(47,10,1),(47,11,2),(48,11,3),(48,10,0),
   (47,9,2),(48,9,3),(48,8,0),(48,7,3),(48,6,0),(47,6,1),(46,7,1),(46,8,2)]

def want (p : Pose) := if p.1=47 ∧ (p.2.1=7 ∨ p.2.1=8) then 1 else 5
def intact (a : Board) := ∀ q∈circuit, left (val a q) ↔ left (want q)
def avoids (l : List Pose) := ∀ q∈circuit, q∉l

theorem closed : ∀ t∈circuit, ∃ q∈circuit, legal q ∧ nextPose q (want q) = t := by
  simp only [legal]; decide +kernel

theorem out (f : intact a) (v : legal p) (outside : p∉circuit) : F a p ∉ circuit := by
  intro bad
  obtain ⟨q,mem,leg,e⟩ := closed _ bad
  have eq : F a q = F a p := (keep q (f q mem)).trans e
  exact outside ((inject a leg v eq) ▸ mem)

/-- Stronger than avoidance up to a switch. Even if a trip changes the
    turns en route its actual path still follows the initial frozen map. -/
theorem entire (r : Reach a H) (f : intact a) (tr : Trip a b p l) :
    p∉circuit ∧ avoids l := by
  induction tr with
  | beginTrip => exact ⟨by decide, by simp [avoids]⟩
  | @next b p l tr more ih =>
    obtain ⟨_,h⟩ := atHome r
    rw [frozenStep r tr more]
    refine ⟨out f (track h tr).current ih.1,?_⟩
    intro q hq mem
    rcases List.mem_cons.mp mem with e|u
    · exact ih.1 (e ▸ hq)
    · exact ih.2 q hq u

theorem throughFirst (r : Reach a H) (f : intact a) (tr : Trip a b H l)
    (equal : val a A = val a B) : val b A = val b B := by
  have avoid := (entire r f tr).2
  have t : ¬left (val a A) :=
    fun h => (show ¬left (want A) by decide) ((f (47,10,3) (by decide)).mp h)
  apply (MarkerPair.exact r tr equal).mpr
  rw [Paired,up,ite_eq_right t]
  exact iff_of_false (avoid _ (by decide)) (avoid _ (by decide))

theorem options : ∀ q ∈ circuit, ∀ d ∈ [0,1,2,3],
    legal (q.1,q.2.1,d) → (q.1,q.2.1,d)∉circuit →
    (q.1,q.2.1,d)∈ports ∧ ¬left (want q) := by
  simp only [legal,left]; decide +kernel

theorem first (r : Reach a p) (f : intact a) (outside : p ∉ circuit)
    (cut : ¬intact (update a p)) : p∈ports ∧ val a p=0 := by
  apply Classical.byContradiction
  intro ne
  apply cut
  intro q member
  by_cases eq : same q p
  · have leg := (colours r).1
    have opts := options q member p.2.2 (by simp; unfold legal at leg; omega)
    simp only [eq.1,eq.2] at opts
    obtain ⟨mem,no⟩ := opts leg outside
    have h := f q member
    rw [atCell eq] at h ⊢
    rw [change]
    have bound : val a p<10 := smallDigits r _ _
    have notzero : val a p ≠ 0 := fun e => ne ⟨mem,e⟩
    unfold left at *
    omega
  · rw [away a eq]
    exact f q member

theorem untilBreak (r : Reach a H) (prior : ∀ i≤n, intact (walk (a,H) i).1) :
    Reach (walk (a,H) n).1 (walk (a,H) n).2 ∧ (walk (a,H) n).2∉circuit := by
  induction n with
  | zero => exact ⟨r,show H∉circuit by decide⟩
  | succ n ih =>
    obtain ⟨real,off⟩ := ih (fun i h => prior i (by omega))
    exact ⟨.step real,out (prior n (by omega)) (colours real).1 off⟩

theorem gate (r : Reach a H) (prior : ∀ i≤n, intact (walk (a,H) i).1)
    (cut : ¬intact (walk (a,H) (n+1)).1) :
    (walk (a,H) n).2∈ports ∧ val (walk (a,H) n).1 (walk (a,H) n).2=0 := by
  obtain ⟨real,off⟩ := untilBreak r prior
  exact first real (prior n (by omega)) off cut

def aligned (a : Board) (t : Nat) := t%4=0 ∧
  ∃ i, linked a i i ∧ ∀ q∈circuit, (i H = i q ↔ t%8=4)

theorem preserve (r : Reach a H) (f : intact a) (h : aligned a t)
    (tr : Trip a b H l) (ne : l≠[]) : aligned b (t+l.length) := by
  obtain ⟨ht,i,link,eq⟩ := h
  obtain ⟨j,hj,diff⟩ := TripClock.labels r link tr
  have fix : pendingOut j H=j := by
    funext u;by_cases e : u=H <;> simp [pendingOut,Paint.flip,e]
  rw [fix] at hj
  have u := TripClock.period r tr ne
  refine ⟨by omega,j,hj,?_⟩
  intro q mem
  rw [diff H,ite_eq_left (TripClock.firstHome tr ne),diff q,ite_eq_right ((entire r f tr).2 _ mem)]
  have e := eq q mem
  cases h0 : i H <;> cases hq : i q <;> simp [h0,hq] at e ⊢ <;> omega

theorem firstPhase (r : Reach a H) (f : intact a) (h : aligned a t)
    (tr : Trip a b p l) (mem : p∈ports) (digit : val b p=0) : t%8=0 := by
  obtain ⟨ht,i,link,eq⟩ := h
  obtain ⟨j,hj,diff⟩ := TripClock.labels r link tr
  have other : ∀ u∈ports, u≠H ∧ ∃ v∈circuit, same u v ∧ u≠v ∧ legal v := by
    simp only [same,legal];decide +kernel
  obtain ⟨ne,q,atq,pair,opp,leg⟩ := other p mem
  have g := track link tr
  have neq := hj.2.1 p q g.current leg pair opp
  rw [diff p,ite_eq_right (g.fresh.resolve_right ne),diff q,
    ite_eq_right ((entire r f tr).2 q atq),g.colour,eq q atq,digit] at neq
  omega

/-- A southbound read at B cannot be the first switch. In a trip
    starting with equal digits, the immediately preceding A read was
    the very same digit. This excludes one of the twelve possible ports. -/
theorem secondOnly (r : Reach a H) (f : intact a) (eq : val a A = val a B)
    (tr : Trip a b S9 l) (ok : intact b) : val b S9 ≠ 0 := by
  obtain ⟨_,h⟩ := atHome r
  have current := track h tr
  have before : val b S9 = val a S9 := by
    apply current.untouched
    intro q mem bad
    have pos := (current.earlier q mem).1
    have e : q=S9 ∨ q=B := by
      rcases q with ⟨x,y,z⟩
      simp [legal,same,S9,B] at pos bad ⊢
      omega
    rcases e with e|e
    · exact (current.fresh.resolve_right (by decide)) (e ▸ mem)
    · exact (entire r f tr).2 B (by decide) (e ▸ mem)
  intro zero
  have az : val a A = 0 := eq.trans (before.symm.trans zero)
  have arrow : F a A = S9 := by rw [F,az]; rfl
  generalize ep : S9 = v at tr
  cases tr with
  | beginTrip => contradiction
  | @next b p l tr more =>
    have turn := ep.symm
    rw [frozenStep r tr more] at turn
    have e := inject a (track h tr).current (show legal A by unfold legal A; decide)
      (turn.trans arrow.symm)
    subst p
    have clean : val b A = val a A := by
      apply (track h tr).untouched
      intro q mem bad
      have pos := ((track h tr).earlier q mem).1
      have choice : q=A ∨ q=(47,10,3) := by
        rcases q with ⟨x,y,z⟩
        simp [legal,same,A] at pos bad ⊢
        omega
      rcases choice with u|u
      · exact ((track h tr).fresh.resolve_right (by decide)) (u ▸ mem)
      · exact (entire r f tr).2 _ (by decide : (47,10,3)∈circuit) (u ▸ mem)
    have k : ¬left (val (update b A) A) :=
      fun v => (show ¬left (want A) by decide) ((ok (47,10,3) (by decide)).mp v)
    rw [change,clean,az] at k
    exact k (by decide)

#print axioms secondOnly
#print axioms throughFirst
#print axioms gate
#print axioms preserve
#print axioms firstPhase
end PairGate
