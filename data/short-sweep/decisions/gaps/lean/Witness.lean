import TerminalLoad

/-!
Use the finite physical evaluator from TurmiteLean/Parity/PairedDepartureExample.lean
at 23949e62679c38ddfd8125df6734f2d72def29d6. Check the two early opening areas.
-/

namespace TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance.Example

private structure Cursor where
  cell : Cell
  heading : Side
  board : List (Cell × Symbol)

private def read (s : Cursor) (c : Cell) : Symbol := (s.board.lookup c).getD 0
private def exitDir (s : Cursor) := turn (rotorOf (read s s.cell)) s.heading
private def advance (s : Cursor) : Cursor :=
  ⟨neighbour s.cell (exitDir s), exitDir s, (s.cell, read s s.cell + 1) :: s.board⟩
private def start : Cursor := ⟨(0,0), .north, []⟩

private def after : Nat → Cursor → Cursor
  | 0, s => s
  | n+1, s => after n (advance s)

private def events : Nat → Cursor → List Event
  | 0, _ => []
  | n+1, s => (s.cell,exitDir s) :: events n (advance s)

private def Represents (s : Cursor) (w : WalkerState) : Prop :=
  s.cell = w.cell ∧ s.heading = w.heading ∧ ∀ c, read s c = w.symbols c

private theorem move_rep {s : Cursor} {w : WalkerState} (h : Represents s w) :
    Represents (advance s) (step w) := by
  obtain ⟨pos,dir,board⟩ := h
  have e : exitDir s = exitSide w := by simp [exitDir,exitSide,board,pos,dir]
  refine ⟨by simp [advance,step,pos,e], by simp [advance,step,e], ?_⟩
  intro c
  by_cases eq : c = w.cell
  · simp [advance,step,read,pos,eq,← board w.cell]
  · have ne : (c == w.cell) = false := beq_eq_false_iff_ne.mpr eq
    simp [advance,step,read,List.lookup_cons,pos,eq,ne,← board c]

private theorem after_rep {s : Cursor} (a n : Nat) (h : Represents s (W blank a)) :
    Represents (after n s) (W blank (a+n)) := by
  induction n generalizing a s with
  | zero => simpa [after] using h
  | succ n ih =>
    simpa [after,Nat.add_assoc,Nat.add_comm 1 n] using ih (a+1) (move_rep h)

private theorem events_eq {s : Cursor} (a n : Nat) (h : Represents s (W blank a)) :
    events n s = trace blank a n := by
  induction n generalizing a s with
  | zero => simp [events,trace]
  | succ n ih =>
    simp only [events,trace]
    rw [ih (a+1) (move_rep h)]
    simp [exitDir,exitSide,h.1,h.2.1,h.2.2]

private theorem initial_rep : Represents start (W blank 0) :=
  ⟨rfl,rfl,fun _ => rfl⟩

private def audit (pre : List Event) (first : Cell) (opening block : List Event)
    (next : Cell) (area width x v y variationSum twice : Nat) : Bool :=
  let sites := (opening.map Prod.fst).eraseDups
  !((pre.map Prod.fst).contains first) && sites.length == area &&
    span sites == width && block.all (fun e => sites.contains e.1) &&
    !(sites.contains next) && eastZero block == x && rowReads block == v &&
    terminalOut (otherLines (footprintLines sites)) block == y &&
    variation block == variationSum && twiceLoad sites block == twice

set_option maxRecDepth 100000 in
set_option maxHeartbeats 18000000 in
private theorem numeric64 :
    audit (events 311 start) (after 311 start).cell
      (events 312 start) (events 799 (after 312 start)) (after 1111 start).cell
      64 8 59 102 1 243 248 = true := by decide +kernel

theorem witness64 :
    let L := ((trace blank 0 312).map Prod.fst).eraseDups
    let t := trace blank 312 799
    (W blank 311).cell ∉ (trace blank 0 311).map Prod.fst ∧
    L.length = 64 ∧ span L = 8 ∧ (∀ e ∈ t, e.1 ∈ L) ∧
    (W blank 1111).cell ∉ L ∧ eastZero t = 59 ∧ rowReads t = 102 ∧
    terminalOut (otherLines (footprintLines L)) t = 1 ∧
    variation t = 243 ∧ twiceLoad L t = 248 := by
  have h := numeric64
  have pre := after_rep 0 311 initial_rep
  have opened := after_rep 0 312 initial_rep
  have stop := after_rep 0 1111 initial_rep
  simp only [Nat.zero_add] at pre opened stop
  rw [events_eq 0 311 initial_rep,events_eq 0 312 initial_rep,events_eq 312 799 opened] at h
  simp [audit,pre.1,stop.1,and_assoc] at h ⊢
  exact h

set_option maxRecDepth 100000 in
set_option maxHeartbeats 18000000 in
private theorem numeric94 :
    audit (events 1164 start) (after 1164 start).cell
      (events 1165 start) (events 574 (after 1165 start)) (after 1739 start).cell
      94 10 40 72 0 164 168 = true := by decide +kernel

theorem witness94 :
    let L := ((trace blank 0 1165).map Prod.fst).eraseDups
    let t := trace blank 1165 574
    (W blank 1164).cell ∉ (trace blank 0 1164).map Prod.fst ∧
    L.length = 94 ∧ span L = 10 ∧ (∀ e ∈ t, e.1 ∈ L) ∧
    (W blank 1739).cell ∉ L ∧ eastZero t = 40 ∧ rowReads t = 72 ∧
    terminalOut (otherLines (footprintLines L)) t = 0 ∧
    variation t = 164 ∧ twiceLoad L t = 168 := by
  have h := numeric94
  have pre := after_rep 0 1164 initial_rep
  have opened := after_rep 0 1165 initial_rep
  have stop := after_rep 0 1739 initial_rep
  simp only [Nat.zero_add] at pre opened stop
  rw [events_eq 0 1164 initial_rep,events_eq 0 1165 initial_rep,events_eq 1165 574 opened] at h
  simp [audit,pre.1,stop.1,and_assoc] at h ⊢
  exact h

end TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance.Example
