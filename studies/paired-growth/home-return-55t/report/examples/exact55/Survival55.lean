import Natural50

/- Liam Welsh (lcww1). Exactly which arrival changes a route from home?
   The predictor scans two frozen intervals of the current board. It never
   updates a digit. The comparison walk writes at every physical step. -/
namespace Survival55
open Classical
open West Flow Paint Survival
variable {a b : Board} {p q x Z : Pose} {l L S : List Pose}

private theorem digits (r : Reach a H) (t : Trip a b p l) (z : Pose) : val b z < 10 := by
  induction t with
  | beginTrip =>
    obtain ⟨_,k⟩ := atHome r
    exact k.2.2 z
  | @next c u _ _ _ ih =>
    by_cases e : same z u
    · rw [atCell e, change]; omega
    · rw [away c e]; exact ih

private theorem members (ok : legal x) (path : Path (F b) x L Z) :
    ∀ y ∈ L, legal y := by
  induction path with
  | nil => simp
  | @step u _ _ _ ih =>
    exact List.forall_mem_cons.mpr ⟨ok,ih (valid b u ok)⟩

private theorem uniqueExit {f g : Pose → Pose}
    (one : Path f x L Z) (two : Path g x L Z) : SameOn f g L := by
  induction one with
  | nil => simp [SameOn]
  | @step u v ys w ih =>
    cases two with
    | step t =>
      have head : ∀ {m y : Pose} {k : List Pose} {h : Pose → Pose},
          Path h m k y → m = k.headD y := by
        intro m y k h a;cases a <;> rfl
      have equal := (head t).trans (head w).symm
      rw [equal] at t
      exact List.forall_mem_cons.mpr ⟨equal,ih t⟩

def danger (b : Board) (L : List Pose) (p : Pose) : Prop :=
  (val b p = 0 ∨ val b p = 4) ∧ ∃ q ∈ L, same q p

/-- The first shared site with starting digit zero or four. One-based
delay counts the first departure from the current head as one. -/
noncomputable def firstDue (b : Board) (L : List Pose) : List Pose → Option Nat
  | [] => none
  | u :: us => if danger b L u then some 1 else (firstDue b L us).map Nat.succ

/-- The literal first disconnection measured on successive writing boards. -/
noncomputable def loss (Lgoal : Pose) : Nat → Board → Pose → Option Nat
  | 0, _, _ => none
  | n+1, b, p =>
    let g := update b p
    if Reaches (F g) H Lgoal then (loss Lgoal n g (F b p)).map Nat.succ
    else some 1

private theorem changeIff (r : Reach a H) (tr : Trip a b p l) (q : Pose)
    (legalQ : legal q) :
    F (update b p) q ≠ F b q ↔
    (val b p = 0 ∨ val b p = 4) ∧ same q p := by
  by_cases e : same q p
  · have sm := digits r tr p
    unfold F
    rw [atCell (b:=update b p) e, change, atCell (b:=b) e]
    rcases q with ⟨x,y,h⟩
    simp only [legal] at legalQ
    have split : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
    by_cases was : 1 ≤ val b p ∧ val b p ≤ 4 <;>
      by_cases now : 1 ≤ (val b p+1)%10 ∧ (val b p+1)%10 ≤ 4 <;>
      rcases split with rfl|rfl|rfl|rfl <;>
      simp [e,nextPose,was,now] <;> omega
  · simp [F,away b e,e]

theorem stepIff (r : Reach a H) (t : Trip a b p l) (ok : p ≠ H ∨ l = [])
    (route : Path (F b) H L Z) (early : Z ∉ L) (dis : p ∉ L)
    (rest : Path (F b) (F b p) S H) (nh : H ∉ S) (miss : Z ∉ S) :
    Reaches (F (update b p)) H Z ↔ ¬ danger b L p := by
  have leg := members (by simp [H,legal]) route
  constructor
  · intro live bad
    obtain ⟨digit,q,mq,s⟩ := bad
    have after := (Natural50.cutOrSame r t ok route dis early rest nh miss).resolve_right
      (fun e => e live)
    exact (changeIff r t q (leg q mq)).mpr ⟨digit,s⟩ (uniqueExit route after q mq)
  · intro safe
    refine ⟨L,Survival.keep route ?_⟩
    intro q mq
    exact Classical.byContradiction (fun e =>
      let k := (changeIff r t q (leg q mq)).mp e
      safe ⟨k.1,q,mq,k.2⟩)

private theorem unchangedDue {c : Board}
    (agree : ∀ u ∈ S, danger b L u ↔ danger c L u) :
    firstDue b L S = firstDue c L S := by
  induction S with
  | nil => rfl
  | cons u us ih =>
    obtain ⟨head,tail⟩ := List.forall_mem_cons.mp agree
    simp only [firstDue,head,ih tail]

/-- Given the two disjoint intervals now, the exact first-loss delay is
a scan of their shared sites, with no simulation of intervening writes.
The remaining suffix ends at the first return and has no repeated pose. -/
theorem exactDelay (r : Reach a H) (t : Trip a b p l)
    (route : Path (F b) H L Z) (early : Z ∉ L)
    (future : Path (F b) p S H) (nh : H ∉ S) (miss : Z ∉ S)
    (split : ∀ u ∈ S, u ∉ L) (simple : S.Nodup) :
    loss Z S.length b p = firstDue b L S := by
  induction S generalizing p b l with
  | nil => rfl
  | cons u us ih =>
    cases future with
    | step rest =>
      obtain ⟨absent,fresh⟩ := List.nodup_cons.mp simple
      obtain ⟨out,dis⟩ := List.forall_mem_cons.mp split
      have ok : u ≠ H ∨ l = [] :=
        .inl (fun e => nh (List.mem_cons.mpr (.inl e.symm)))
      have noH : H ∉ us := fun h => nh (List.mem_cons_of_mem _ h)
      have noZ : Z ∉ us := fun h => miss (List.mem_cons_of_mem _ h)
      have iff := stepIff r t ok route early out rest noH noZ
      rw [List.length_cons,loss,firstDue]
      by_cases dangerNow : danger b L u
      · simp [iff,dangerNow]
      have live := iff.mpr dangerNow
      have after := (Natural50.cutOrSame r t ok route out early rest noH noZ).resolve_right
        (fun e => e live)
      have stable : firstDue (update b u) L us = firstDue b L us := by
        apply unchangedDue
        intro v mv
        by_cases shared : ∃ q ∈ L, same q v
        · obtain ⟨q,mq,qv⟩ := shared
          have safe : ¬ same v u := by
            intro vu
            have lv := members (valid b u (track (Classical.choose_spec (atHome r)) t).current) rest v mv
            have lq := members (by simp [legal,H]) route q mq
            have lu := (track (Classical.choose_spec (atHome r)) t).current
            have eq := triple lv lu lq vu ⟨qv.1.symm,qv.2.symm⟩
              (fun e => absent (e ▸ mv)) (fun e => dis v mv (e.symm ▸ mq))
            exact out (eq.symm ▸ mq)
          simp only [danger,away b safe]
        · simp [danger,shared]
      have recStep := ih (.next t ok) after (Natural50.tailStable r t ok rest noH) noH noZ dis fresh
      simp only [live, ite_true, dangerNow, ite_false, recStep,stable]

#print axioms stepIff
#print axioms exactDelay
end Survival55
