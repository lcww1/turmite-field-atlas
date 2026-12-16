import Boundary

namespace Terminal
/-- Only offers that survive cancellation on a retained record can
shift a unit of old light demand to heavy demand. -/
def moved : List Row → Nat → Nat
  | [], _ => 0
  | a::l, d => (forced a d true - forced a d false) + moved l (nxt a d)

theorem move_bound (l : List Row) (d : Nat) :
    H true l d = H false l d + moved l d ∧ moved l d ≤ conversions l d := by
  induction l generalizing d with
  | nil => simp [H,moved,conversions]
  | cons a l ih =>
    have := ih (nxt a d)
    have := a.order
    simp only [H,moved,conversions,forced,ite_true,Bool.false_eq_true,ite_false]
    split <;> omega

structure Line where
  earlier : List Row
  finalPiece : Row
  low : Nat
  high : Nat
  le : low ≤ high

def prefixV (u : Line) := V u.earlier u.low
def prefixH (u : Line) := H false u.earlier u.low
def endingV (u : Line) := gain u.finalPiece (remainder u.earlier u.high)
def endingH (u : Line) := forced u.finalPiece (remainder u.earlier u.high) true
def raised (u : Line) := moved u.earlier u.high
def finalV (u : Line) := V (u.earlier ++ [u.finalPiece]) u.high
def finalH (u : Line) := H true (u.earlier ++ [u.finalPiece]) u.high
def overrun (u : Line) :=
  allowance (u.high-u.low) (largest u.earlier u.low)

def sum (f : Line → Nat) (l : List Line) := (l.map f).sum

/-- A tolerance increase suppresses entire earlier records, so its
heavy component is bounded by its total. Promotion is counted only on
the retained earlier records. -/
theorem combine (xs : List Line) :
    sum finalV xs ≤ sum prefixV xs + sum endingV xs ∧
    sum prefixV xs + sum endingV xs ≤ sum finalV xs + sum overrun xs ∧
    sum finalH xs ≤ sum prefixH xs + sum endingH xs + sum raised xs ∧
    sum finalV xs + sum prefixH xs + sum endingH xs + sum raised xs ≤
      sum prefixV xs + sum endingV xs + sum finalH xs := by
  induction xs with
  | nil => simp [sum]
  | cons a xs ih =>
    have hv := line_budget a.earlier a.finalPiece a.low a.high a.le
    have hc := move_bound a.earlier a.high
    have hs := monotone a.earlier a.low a.high a.le
    have hg := append_one a.earlier a.finalPiece a.high true
    have hh := monotoneSame a.earlier a.low a.high a.le
    simp only [sum,List.map_cons,List.sum_cons,finalV,finalH,prefixV,prefixH,
      endingV,endingH,raised,overrun] at ih ⊢
    omega
where
  monotoneSame (l : List Row) (x y : Nat) (xy : x ≤ y) :
      H false l y ≤ H false l x ∧ V l y + H false l x ≤ V l x + H false l y := by
    induction l generalizing x y with
    | nil => simp [H,V]
    | cons a l ih =>
      have := ih _ _ (narrow a x y xy).1
      have := a.order
      have := a.subset
      simp only [H,V,gain,forced,Bool.false_eq_true,ite_false]
      by_cases z : y = 0
      · have k : x = 0 := by omega
        simp only [ite_eq_left z,ite_eq_left k]
        omega
      · simp only [ite_eq_right z]
        split <;> omega

def price (v h : Nat) := 35 * (3 * ((v-h)*(v-h)) + 4 * (h*h))

/-- Upper bound for the joint cost that does not subtract any of the
earlier records suppressed by a change of tolerance. -/
theorem envelope (xs : List Line) :
    price (sum finalV xs) (sum finalH xs) ≤
    price (sum prefixV xs + sum endingV xs)
          (sum prefixH xs + sum endingH xs + sum raised xs) := by
  obtain ⟨_,_,h,k⟩ := combine xs
  have a := Nat.mul_self_le_mul_self h
  have b : sum finalV xs - sum finalH xs ≤
      (sum prefixV xs + sum endingV xs) -
      (sum prefixH xs + sum endingH xs + sum raised xs) := by omega
  have c := Nat.mul_self_le_mul_self b
  unfold price
  omega

theorem terminal_test (xs : List Line) (s s0 added promoted : Nat)
    (area : s + promoted = s0 + added)
    (test : price (sum prefixV xs + sum endingV xs)
          (sum prefixH xs + sum endingH xs + sum raised xs) + 132*promoted ≤
          132*(s0+added)) :
    price (sum finalV xs) (sum finalH xs) ≤ 132*s := by
  have := envelope xs
  omega

#print axioms combine
#print axioms envelope
#print axioms terminal_test
end Terminal
