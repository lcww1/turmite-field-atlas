import Std
/- A conditional local result. The finite verifier supplies the edge
   counts and the number of right turns in the cyclic rule. -/
namespace TurnCounts

/-- A and B are incoming counts in opposite headings. C counts departures
    in the direction to the right of A. The other departures are D.
    r and s count right turns in A and B respectively. -/
def fits (A B C D R r s : Nat) :=
  r ≤ A ∧ s ≤ B ∧ r+s=R ∧ C=r+(B-s) ∧ D=s+(A-r)

def possible (A B C D R : Nat) :=
  A+B=C+D ∧ B≤R+C ∧ (R+C-B)%2=0 ∧ R+C-B≤2*A ∧
    R+C-B≤2*R ∧ 2*R≤R+C-B+2*B

theorem recover {A B C D R r s : Nat} (h : fits A B C D R r s) :
    2*r+B=R+C ∧ r=(R+C-B)/2 ∧ s=R-(R+C-B)/2 := by
  unfold fits at h
  omega

theorem criterion (A B C D R : Nat) :
    (∃ r s, fits A B C D R r s) ↔ possible A B C D R := by
  unfold fits possible
  constructor
  · rintro ⟨r,s,ok⟩
    omega
  · intro h
    exact ⟨(R+C-B)/2,R-(R+C-B)/2,by omega⟩

theorem unique {A B C D R r s u v : Nat} (p : fits A B C D R r s)
    (q : fits A B C D R u v) : r=u ∧ s=v := by
  obtain ⟨_,hr,hs⟩ := recover p
  obtain ⟨_,hu,hv⟩ := recover q
  exact ⟨hr.trans hu.symm,hs.trans hv.symm⟩

theorem impossibleControl : ¬∃ r s, fits 0 20 0 20 12 r s := by
  rw [criterion];unfold possible;decide
#print axioms recover
#print axioms criterion
#print axioms impossibleControl
end TurnCounts
