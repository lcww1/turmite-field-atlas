import FirstRead

/-!
# A 52-site interval for two rotations of the gap-three family

Write n = m + k with m = p + 12.  A compressed trace stores ordinary
left/right steps and a stretch symbol. Each stretch contributes k trips
around the central four cells, returning to the origin facing north.

At the j-th block the four central cells have accumulated j*n extra
departures and the surrounding twelve have accumulated 3*j. A finite
trace check below tests bounds on the uncompressed read indices for
all admissible k and j. It uses no native evaluators or external oracle.
-/
namespace GapThree.Plateau
open Heading

set_option maxHeartbeats 2000000
set_option maxRecDepth 10000

abbrev scale (p : Nat) := p + 12

def centre : List Cell := [O,A,B,C]
def rim : List Cell :=
  [(-2,-2), (-2,-1), (-2,0), (-2,1), (-1,-2), (-1,1),
   (0,-2), (0,1), (1,-2), (1,-1), (1,0), (1,1)]

/-- Counts never require a claim about unvisited cells outside this list. -/
structure Model where
  pos : Cell := O
  dir : Heading := north
  trace : List Cell := []
  stretches : Nat := 0

def augmented (p k j c : Nat) (z : Cell) : Nat :=
  if z ∈ centre then c*k + j*(scale p+k)
  else if z ∈ rim then 3*j else 0

def Fits (p k j : Nat) (s : State) (a : Model) : Prop :=
  s.pos = a.pos ∧ s.dir = a.dir ∧
  ∀ z, s.visits.count z = a.trace.count z + augmented p k j a.stretches z

inductive Action
  | left
  | right
  | stretch
open Action

def push (a : Model) (d : Bool) : Model :=
  let h := turn a.dir d
  ⟨move a.pos h, h, a.pos :: a.trace, a.stretches⟩

def update (a : Model) : Action → Model
  | left => push a false
  | right => push a true
  | stretch => { a with stretches := a.stretches + 1 }

def execute (a : Model) (xs : List Action) := xs.foldl update a

/-- The initial entryList uses j = 0. For later runs, slack s asserts 3*j+s ≤ k. -/
def Budget (k j : Nat) : Option Nat → Prop
  | none => j = 0
  | some s => 3*j + s ≤ k

def allowed (p : Nat) (mode : Option Nat) (a : Model) (d : Bool) : Prop :=
  let b := a.trace.count a.pos
  let t := a.stretches * scale p
  if a.pos ∈ centre then
    if t ≤ b then b-t < scale p-3+p ∧ d = (b-t == p)
    else t-b < scale p-p ∧ d = (t-b == 3-p)
  else match mode with
  | none => b < scale p-3+p ∧ d = (b == p)
  | some e => a.pos ∈ rim ∧ p < b ∧ b < scale p-3+p+e ∧ d = false

instance (p : Nat) (mode : Option Nat) (a : Model) (d : Bool) :
    Decidable (allowed p mode a d) := by
  cases mode <;> unfold allowed <;> simp only <;> infer_instance

theorem pos_mod {p k b c j : Nat}
    (lo : c * scale p ≤ b) (hi : b - c*scale p < scale p+k) :
    (b + (c*k + j*(scale p+k))) % (scale p+k) = b - c*scale p := by
  have e : b + (c*k + j*(scale p+k)) = b-c*scale p + (c+j)*(scale p+k) := by
    rw [Nat.add_mul, Nat.mul_add c (scale p) k]
    omega
  rw [e, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hi]

theorem neg_mod {p k b c j : Nat}
    (lt : b < c * scale p) (hi : c*scale p - b < scale p) :
    (b + (c*k + j*(scale p+k))) % (scale p+k) = (scale p+k) - (c*scale p-b) := by
  have hc : c > 0 := by
    cases c <;> simp_all
  have e : b + (c*k + j*(scale p+k)) =
      ((scale p+k)-(c*scale p-b)) + (c+j-1)*(scale p+k) := by
    rw [Nat.sub_mul,Nat.add_mul,Nat.mul_add c (scale p) k,Nat.one_mul]
    have : c*(scale p+k) ≥ 1*(scale p+k) :=
      Nat.mul_le_mul_right _ hc
    rw [Nat.mul_add c (scale p) k,Nat.one_mul] at this
    omega
  rw [e, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt (by omega)]

theorem read_sound {p k j : Nat} {mode : Option Nat} {a : Model} {d : Bool}
    (hp : p=1 ∨ p=2) (hm : Budget k j mode) (ok : allowed p mode a d) :
    cyclic p (scale p+k) (a.trace.count a.pos + augmented p k j a.stretches a.pos) = d := by
  unfold allowed at ok
  dsimp only at ok
  unfold augmented cyclic
  have hscale : scale p = p+12 := rfl
  by_cases hz : a.pos ∈ centre
  · rw [ite_eq_left hz] at ok ⊢
    split at ok
    · next ht =>
      rw [pos_mod ht (by omega), ok.2]
      have he : a.trace.count a.pos - a.stretches * scale p ≠ scale p+k-3+p := by omega
      simp [he]
    · next ht =>
      rw [neg_mod (Nat.lt_of_not_le ht) (by omega), ok.2]
      apply Bool.eq_iff_iff.mpr
      simp only [Bool.or_eq_true, beq_iff_eq]
      omega
  · rw [ite_eq_right hz] at ok ⊢
    cases mode with
    | none =>
      change j = 0 at hm
      dsimp only at ok
      have he : a.trace.count a.pos ≠ scale p+k-3+p := by omega
      simp [hm, Nat.mod_eq_of_lt (show a.trace.count a.pos < scale p+k by omega), he,ok.2]
    | some e =>
      change 3*j+e ≤ k at hm
      dsimp only at ok
      rw [ite_eq_left ok.1, ok.2.2.2,
          Nat.mod_eq_of_lt (show a.trace.count a.pos+3*j < scale p+k by omega)]
      simp only [Bool.or_eq_false_iff, beq_eq_false_iff_ne]
      omega

theorem ordinary {p k j : Nat} {mode : Option Nat} {a : Model} {d : Bool} {s : State}
    (hp : p=1 ∨ p=2) (hm : Budget k j mode)
    (fit : Fits p k j s a) (ok : allowed p mode a d) :
    Fits p k j (step (cyclic p (scale p+k)) s) (push a d) := by
  have hh : cyclic p (scale p+k) (s.visits.count s.pos) = d := by
    rw [fit.1,fit.2.2]; exact read_sound hp hm ok
  refine ⟨?_,?_,?_⟩
  · rw [fit.1] at hh
    simp only [step, push, hh, fit.1, fit.2.1]
  · simp only [step, push, hh, fit.2.1]
  · intro z
    simp only [step,push,fit.1,List.count_cons,fit.2.2]
    omega

theorem circuit (f : Decisions) (s : State)
    (h : s.pos=O) (d : s.dir=north)
    (ok : ∀ z ∈ centre, f (s.visits.count z) = false) :
    let v := step f (step f (step f (step f s)))
    v.pos = O ∧ v.dir = north ∧ v.visits = C::B::A::O::s.visits := by
  have e₁ : move O west = A := rfl
  have e₂ : move A south = B := rfl
  have e₃ : move B east = C := rfl
  have e₄ : move C north = O := rfl
  have a₁ : A ≠ O := by decide
  have a₂ : B ≠ O := by decide
  have a₃ : C ≠ O := by decide
  have a₄ : B ≠ A := by decide
  have a₅ : C ≠ A := by decide
  have a₆ : C ≠ B := by decide
  simp [step,h,d,ok O (by decide),ok A (by decide),ok B (by decide),ok C (by decide),
        turn,e₁,e₂,e₃,e₄,Ne.symm a₁,Ne.symm a₂,Ne.symm a₃,
        Ne.symm a₄,Ne.symm a₅,Ne.symm a₆]

theorem circuit_count (h : List Cell) (z : Cell) :
    (C::B::A::O::h).count z = h.count z + if z ∈ centre then 1 else 0 := by
  by_cases hz : z ∈ centre
  · rw [ite_eq_left hz]
    simp [centre] at hz
    rcases hz with rfl|rfl|rfl|rfl <;> simp [O,A,B,C]
  · rw [ite_eq_right hz]
    simp [centre] at hz
    simp [Ne.symm hz.1,Ne.symm hz.2.1,
      Ne.symm hz.2.2.1,Ne.symm hz.2.2.2]

def ready (p : Nat) (a : Model) : Prop :=
  a.pos = O ∧ a.dir = north ∧
  ∀ z ∈ centre, a.stretches*scale p + p < a.trace.count z ∧
    a.trace.count z ≤ a.stretches*scale p + (scale p-3+p)

instance (p : Nat) (a : Model) : Decidable (ready p a) := by
  unfold ready
  infer_instance

theorem stretch_read {p k j c b i : Nat} (hp : p=1 ∨ p=2)
    (lo : c*scale p+p < b) (hi : b ≤ c*scale p+(scale p-3+p))
    (hi' : i < k) :
    cyclic p (scale p+k) (b+(c*k+j*(scale p+k))+i) = false := by
  have : scale p = p+12 := rfl
  rw [Nat.add_right_comm b _ i,cyclic,pos_mod (show c*scale p ≤ b+i by omega) (by omega)]
  simp only [Bool.or_eq_false_iff, beq_eq_false_iff_ne]
  omega

theorem stretch_sound {p k j t : Nat} {a : Model} (hp : p=1 ∨ p=2)
    (fit : Fits p k j (walk (cyclic p (scale p+k)) t) a) (ok : ready p a) :
    Fits p k j (walk (cyclic p (scale p+k)) (t+4*k)) (update a stretch) := by
  let f := cyclic p (scale p+k)
  have part (i : Nat) (hi : i ≤ k) :
      let v := walk f (t+4*i)
      v.pos = O ∧ v.dir = north ∧ ∀ z, v.visits.count z =
        (walk f t).visits.count z + if z ∈ centre then i else 0 := by
    induction i with
    | zero =>
      refine ⟨fit.1.trans ok.1, fit.2.1.trans ok.2.1, ?_⟩
      simp
    | succ i ih =>
      have hs := ih (by omega)
      have hh (z : Cell) (hz : z ∈ centre) :
          f ((walk f (t+4*i)).visits.count z) = false := by
        have h := ok.2.2 z hz
        rw [hs.2.2 z,ite_eq_left hz,fit.2.2 z,augmented,ite_eq_left hz]
        exact stretch_read hp h.1 h.2 hi
      have prev := circuit f _ hs.1 hs.2.1 hh
      rw [show t+4*(i+1) = t+4*i+4 by omega]
      refine ⟨prev.1,prev.2.1,?_⟩
      intro z
      simp only [walk,prev.2.2,circuit_count,hs.2.2]
      split <;> omega
  have h := part k (by omega)
  refine ⟨h.1.trans ok.1.symm,h.2.1.trans ok.2.1.symm,?_⟩
  intro z
  rw [h.2.2,fit.2.2]
  simp only [update, augmented,Nat.add_mul,Nat.one_mul]
  split <;> omega

def checks (p : Nat) (mode : Option Nat) (a : Model) : Action → Bool
  | left => decide (allowed p mode a false)
  | right => decide (allowed p mode a true)
  | stretch => decide (ready p a)

def valid (p : Nat) (mode : Option Nat) (a : Model) : List Action → Bool
  | [] => true
  | x::xs => checks p mode a x && valid p mode (update a x) xs

def cost (k : Nat) : Action → Nat
  | stretch => 4*k
  | _ => 1

def duration (k : Nat) (xs : List Action) : Nat := (xs.map (cost k)).sum

theorem sound {p k j : Nat} {mode : Option Nat}
    (hp : p=1 ∨ p=2) (hm : Budget k j mode) (xs : List Action) (t : Nat) (a : Model)
    (fit : Fits p k j (walk (cyclic p (scale p+k)) t) a) (ok : valid p mode a xs = true) :
    Fits p k j (walk (cyclic p (scale p+k)) (t+duration k xs)) (execute a xs) := by
  induction xs generalizing t a with
  | nil => exact fit
  | cons x xs ih =>
    simp only [valid, Bool.and_eq_true] at ok
    rw [show t + duration k (x::xs) = t + cost k x + duration k xs by
      simp [duration,Nat.add_assoc]]
    apply ih (t+cost k x) (update a x) _ ok.2
    have h := ok.1
    cases x <;> simp only [checks,decide_eq_true_eq] at h
    · exact ordinary hp hm fit h
    · exact ordinary hp hm fit h
    · exact stretch_sound hp fit h

/-- Each natural number denotes that many left turns followed by one right turn.
The two variable waits of the entry occur just before the 17th and 45th rights.
The variable wait in the repeat precedes the fifth right. -/
def shortRun (n : Nat) : List Action := List.replicate n left ++ [right]
def longRun (p : Nat) : List Action := List.replicate (4*scale p-35) left ++ [stretch,right]

def entryList (p : Nat) : List Action :=
  let fst := if p=1 then [4,4,4,0,1,4,0,2,4,0,2,4,4,6,4,0]
             else [8,8,8,0,1,8,0,2,8,0,2,8,8,10,8,0]
  let mid := if p=1 then [11,2,11,5,1,4,4,6,0,2,4,4,6,0,2,4,0,2,0,2,4,4,5,10,2,2,2]
             else [11,2,11,5,1,8,8,10,0,2,8,8,10,0,2,8,0,2,0,2,8,8,9,10,2,2,2]
  fst.flatMap shortRun ++ List.replicate (4*scale p-23-4*p) left ++ [stretch,right] ++
    mid.flatMap shortRun ++ longRun p ++ [11,2,11].flatMap shortRun

def firstFive (p : Nat) := [17,11,0,11].flatMap shortRun ++ longRun p
def repeatBlock (p : Nat) := firstFive p ++ [11,2,11].flatMap shortRun
def lastPart (p r : Nat) := firstFive p ++ List.replicate (4*r) left
def start (p : Nat) := execute {} (entryList p)

theorem entry_checked (p : Nat) (hp : p=1 ∨ p=2) :
    valid p none {} (entryList p) = true := by
  rcases hp with rfl|rfl <;> decide +kernel

theorem repeat_checked (p : Nat) (hp : p=1 ∨ p=2) :
    valid p (some 3) (start p) (repeatBlock p) = true := by
  rcases hp with rfl|rfl <;> decide +kernel

end GapThree.Plateau
