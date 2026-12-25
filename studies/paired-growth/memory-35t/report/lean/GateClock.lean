import TripClock
/- Applies independently to any of the 560 boundary poses. A contained
   visit must read L, uses the same heading, and flips its label once. -/
namespace GateClock
open West Flow Paint Axis Bands TripClock
variable {a b : Board} {p z : Pose} {l : List Pose} {t : Nat}

structure Gate (z : Pose) : Prop where
  valid : legal z
  notH : z≠H
  here : inside z
  only : ∀ q, legal q → inside q → same z q → z=q
  openR : ¬inside (nextPose z 5)

def ready (a : Board) (t : Nat) (z : Pose) :=
  t%4=0 ∧ 1≤val a z ∧ val a z≤5 ∧ ∃ i, linked a i i ∧
    (i z=i H ↔ (t%8=0 ↔ val a z%2=1))

theorem count (r : Reach a H) (gate : Gate z) (tr : Trip a b p l)
    (past : ∀ q∈l, inside q) (here : inside p) (prior : val a z≤5) :
    val b z=val a z+(if z∈l then 1 else 0) ∧ val b z≤5 := by
  induction tr with
  | beginTrip => simp [prior]
  | @next b p l tr e ih =>
    have ip := past p (List.mem_cons_self ..)
    obtain ⟨eq,le⟩ := ih (fun q mem => past q (List.mem_cons_of_mem _ mem)) ip
    by_cases pair : same z p
    · obtain ⟨_,lab⟩ := atHome r
      have pos := gate.only p (track lab tr).current ip pair
      subst p
      have fresh := (List.nodup_cons.mp (simpleTrip r (Trip.next tr e))).1
      rw [ite_eq_right fresh] at eq
      have good : left (val b z) := by
        apply Classical.byContradiction
        intro no
        unfold F at here
        rw [keep _ (c:=5) (iff_of_false no (by decide))] at here
        exact gate.openR here
      rw [change]
      simp only [List.mem_cons, true_or,ite_true]
      unfold left at good
      omega
    · have diff : z≠p := by intro eq;apply pair;rw [eq];exact ⟨rfl,rfl⟩
      rw [away _ pair]
      simpa [diff] using And.intro eq le

theorem preserve (r : Reach a H) (gate : Gate z) (h : ready a t z)
    (tr : Trip a b H l) (ne : l≠[]) (past : ∀ q∈l, inside q) :
    ready b (t+l.length) z := by
  obtain ⟨ht,lo,hi,i,link,eq⟩ := h
  obtain ⟨j,hj,diff⟩ := labels r link tr
  have fix : pendingOut j H=j := by
    funext u;by_cases e : u=H <;> simp [pendingOut,Paint.flip,e]
  rw [fix] at hj
  obtain ⟨inc,le⟩ := count r gate tr past (by simp [inside,box,tile,H]) hi
  have dur := period r tr ne
  refine ⟨by omega,by omega,le,j,hj,?_⟩
  rw [diff H,ite_eq_left (firstHome tr ne),diff z]
  by_cases seen : z∈l <;> cases a0 : i z <;> cases b0 : i H <;>
    simp [seen,a0,b0] at inc eq ⊢ <;> omega

theorem firstExit (r : Reach a H) (gate : Gate z) (h : ready a t z)
    (tr : Trip a b z l) (past : ∀ q∈l, inside q) (out : ¬inside (F b z)) :
    val b z=5 ∧ t%8=0 := by
  obtain ⟨_,lo,hi,i,link,eq⟩ := h
  have state := track link tr
  have fresh := state.fresh.resolve_right gate.notH
  have inc := (count r gate tr past gate.here hi).1
  rw [ite_eq_right fresh] at inc
  have no : ¬left (val b z) := by
    intro ok;apply out;unfold F inside
    rw [leftTile _ _ gate.valid ok];exact gate.here
  unfold left at no
  have label := eq.mp state.colour
  omega
#print axioms preserve
#print axioms firstExit
end GateClock
