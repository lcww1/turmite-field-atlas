import Plateau
namespace GapThree.Plateau
open Heading Action
set_option maxHeartbeats 8000000
set_option maxRecDepth 20000

def support (p : Nat) := (start p).trace.eraseDups
def after (p : Nat) := execute (start p) (repeatBlock p)
def beforeBreak (p r : Nat) := execute (start p) (lastPart p r)
def extra (xs : List Action) := (xs.map fun a => match a with
  | stretch => 4
  | _ => 0).sum

theorem duration_linear (k : Nat) (xs : List Action) :
    duration k xs = duration 0 xs + extra xs * k := by
  induction xs with
  | nil => simp [duration,extra]
  | cons x xs ih =>
    change cost k x + duration k xs = cost 0 x + duration 0 xs + extra (x::xs)*k
    rw [ih]
    cases x <;> simp only [extra, cost, List.map_cons, List.sum_cons, Nat.add_mul] <;> omega

theorem counts (p : Nat) (hp : p=1 ∨ p=2) :
    duration 0 (entryList p) = 8*scale p+80+72*p ∧ extra (entryList p) = 8 ∧
    duration 0 (repeatBlock p) = 4*scale p+36 ∧ extra (repeatBlock p) = 4 := by
  rcases hp with rfl|rfl <;> decide +kernel

theorem initial_set (p : Nat) (hp : p=1 ∨ p=2) :
    (start p).pos = O ∧ (start p).dir = north ∧ (start p).stretches = 2 ∧
    (support p).Nodup ∧ (support p).length = 52 ∧
    (∀ z ∈ centre ++ rim, z ∈ support p) := by
  rcases hp with rfl|rfl <;> decide +kernel

def delta (p : Nat) (z : Cell) :=
  if z ∈ centre then scale p else if z ∈ rim then 3 else 0

theorem change_checked (p : Nat) (hp : p=1 ∨ p=2) :
    (after p).pos = (start p).pos ∧ (after p).dir = (start p).dir ∧
    (after p).stretches = (start p).stretches+1 ∧
    (∀ z ∈ ((after p).trace ++ (start p).trace ++ centre ++ rim).eraseDups,
       (after p).trace.count z = (start p).trace.count z + delta p z) := by
  rcases hp with rfl|rfl <;> decide +kernel

theorem last_checked (p r : Nat) (hp : p=1 ∨ p=2) (hr : r<3) :
    valid p (some r) (start p) (lastPart p r) = true ∧
    duration 0 (lastPart p r) = 4*scale p+9+4*r ∧ extra (lastPart p r) = 4 ∧
    (beforeBreak p r).pos = (1,0) ∧ (beforeBreak p r).dir = east ∧
    (beforeBreak p r).trace.count (1,0) = scale p-3+p+r ∧
    (∀ z ∈ (beforeBreak p r).trace.eraseDups, z ∈ support p) := by
  have : r=0 ∨ r=1 ∨ r=2 := by omega
  rcases hp with rfl|rfl <;> rcases this with rfl|rfl|rfl <;> decide +kernel

end GapThree.Plateau
