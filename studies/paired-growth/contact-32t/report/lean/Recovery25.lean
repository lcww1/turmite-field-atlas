import TwoCells

/- At the end of twelve consecutive long trips, the two current digits
   determine the exact length of the forced run of four-move squares. -/
namespace Recovery
open West Flow Paint Axis PairBounds

inductive Squares (a : Board) : Nat → Board → Prop where
  | base : Squares a 0 a
  | next {b c n} : Squares a n b → ¬live b →
      Trip b c H [D,C,E,H] → Squares a (n+1) c

theorem advance {a : Board} (r : Reach a H) (lo : 5 ≤ val a H ∧ 5 ≤ val a E)
    (n : Nat) (lim : n + max (val a H) (val a E) ≤ 11) :
    ∃ b, Squares a n b ∧ Reach b H ∧ val b H = (val a H + n)%10 ∧
      val b E = (val a E + n)%10 := by
  induction n with
  | zero =>
    have h : val a H < 10 := smallDigits r _ _
    have e : val a E < 10 := smallDigits r _ _
    exact ⟨a,.base,r,Nat.mod_eq_of_lt h |>.symm,Nat.mod_eq_of_lt e |>.symm⟩
  | succ n ih =>
    obtain ⟨b,done,rb,x,y⟩ := ih (by omega)
    have no : ¬live b := by
      unfold live active PairBounds.left
      rw [x,y]
      omega
    obtain ⟨c,step,p,q⟩ := short rb no
    refine ⟨c,.next done no step,Earlier.realAt rb step,?_,?_⟩
    · rw [p,x,Nat.mod_add_mod,Nat.add_assoc]
    · rw [q,y,Nat.mod_add_mod,Nat.add_assoc]

def delay (a : Board) := 11 - max (val a H) (val a E)

theorem exactDelay {a : Board} (run : Run 12 a) :
    2 ≤ delay a ∧ delay a ≤ 6 ∧ (delay a = 6 ↔ val a H = 5 ∧ val a E = 5) ∧
    ∃ b, Squares a (delay a) b ∧ Reach b H ∧ live b := by
  have r := (accumulated run).1
  have v := (afterTwelve run).1
  have h : val a H < 10 := smallDigits r _ _
  have e : val a E < 10 := smallDigits r _ _
  unfold high at v
  unfold delay
  refine ⟨by omega,by omega,by omega,?_⟩
  obtain ⟨b,done,ok,x,y⟩ := advance r (by omega)
    (11 - max (val a H) (val a E)) (by omega)
  refine ⟨b,done,ok,?_⟩
  unfold live active PairBounds.left
  rw [x,y]
  omega

/-- The visits need not be consecutive in physical time. Number them at
    one site, counting all headings. If arrival five is from the south, it goes east. -/
theorem fifth {c : Nat} (digit : c < 10)
    (one : PairBounds.left c) (two : PairBounds.left ((c+1)%10)) (three : PairBounds.left ((c+2)%10))
    (fourth : PairBounds.left ((c+3)%10)) :
    c = 1 ∧ (c+4)%10 = 5 ∧ nextPose (0,4,0) ((c+4)%10) = (1,4,1) := by
  unfold PairBounds.left at *
  have r : c=1 := by omega
  subst c
  decide

#print axioms exactDelay
#print axioms fifth
end Recovery
