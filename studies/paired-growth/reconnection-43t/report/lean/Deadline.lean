import Reopen
/- Make the reconnection explicit at a physical time. -/
namespace Reopen
open West Flow Paint Axis Memory PairBounds SwitchCut Passage
variable {a b c : Board} {z p : Pose} {n i m : Nat} {l xs : List Pose}

theorem disconnected (r : Reach a H) (tr : Trip a b p l) (tail : Tail b p xs)
    (off : ∀ j ≤ l.length, ¬linkedHome (walk (a,H) j).1 z) : Apart z a b := by
  induction tr generalizing xs with
  | beginTrip => exact .start (off 0 (Nat.zero_le _))
  | @next b p l tr more ih =>
    have cut := off (p::l).length (Nat.le_refl _)
    rw [Earlier.physical (.next tr more)] at cut
    have step : Move b p (update b p) := .physical r tr more tail
    rcases more with hp|hp
    · exact .next (ih (.more hp tail) (fun j v => off j (Nat.le.step v))) step cut
    · subst l
      cases tr
      exact .next (.start (off 0 (Nat.zero_le _))) step cut

inductive Returns (a : Board) : Nat → Board → Nat → Prop where
  | start : Returns a 0 a 0
  | more {n m : Nat} {b c : Board} {l : List Pose} (prev : Returns a n b m)
      (tr : Trip b c H l) (ne : l ≠ []) : Returns a (n+1) c (m+l.length)

theorem describe (r : Reach a H) (run : Returns a n b m)
    (off : ∀ j ≤ m, ¬linkedHome (walk (a,H) j).1 z) :
    Reach b H ∧ walk (a,H) m = (b,H) ∧ Quiet z a n b := by
  induction run with
  | start => exact ⟨r,rfl,.start⟩
  | @more n m b c l run tr ne ih =>
    obtain ⟨rb,eq,pr⟩ := ih (fun j hj => off j (by omega))
    have shift (j : Nat) : walk (a,H) (m+j) = walk (b,H) j := by
      induction j with
      | zero => exact eq
      | succ j step => rw [←Nat.add_assoc,walk,step];rfl
    refine ⟨Earlier.realAt rb tr,(shift _).trans (Earlier.physical tr),
      .more pr tr ne (disconnected rb tr (.done _) ?_)⟩
    intro j hj
    rw [← shift]
    exact off _ (by omega)

/-- At some actual board through the stated deadline the target has a
    frozen path to H. A projection is not a physical visit. -/
theorem reconnect (r : Reach a H) (ok : legal z) (path : follow a z i = W)
    (right : ¬PairBounds.left (val a E)) (run : Returns a n b m)
    (enough : pending a ≤ n ∨ 10 ≤ n) :
    ∃ j ≤ m, linkedHome (walk (a,H) j).1 z := by
  apply Classical.byContradiction
  intro no
  have q := (describe r run (z:=z) fun j hj hit => no ⟨j,hj,hit⟩).2.2
  obtain ⟨early,limit⟩ := deadline r ok path right q
  omega

#print axioms reconnect
end Reopen
