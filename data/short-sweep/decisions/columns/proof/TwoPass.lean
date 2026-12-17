import Amount

/-! Lower bound for the two upper excursions. The existence, positions
and lower lengths of the two passes remain the explicit hypotheses. -/
namespace Gate.Split
open StripGeometry StripMotion
def phi (t : Nat) : Int :=
  2*(location t).2 + (actual t).head.dir.2.natAbs

theorem oneStep (t : Nat) : phi t ≤ phi (t+1)+1 := by
  have axis:=orientation t
  dsimp only at axis
  unfold phi location
  rw [actual_next]
  simp only [step,rule,Word.physical,add]
  rcases axis with ⟨_,h|h⟩|⟨_,h|h⟩ <;>
    simp [h,turn] <;> split <;> simp <;> omega

theorem drop (t k : Nat) : phi t ≤ phi (t+k)+k := by
  induction k with
  | zero => simp
  | succ k ih =>
    have := oneStep (t+k)
    rw [←Nat.add_assoc]; omega

theorem margin (n : Nat) : 85+24*(n%2) ≤ offset (n%6) := by
  have cases : n%6=0 ∨ n%6=1 ∨ n%6=2 ∨ n%6=3 ∨ n%6=4 ∨ n%6=5 := by omega
  rcases cases with e|e|e|e|e|e <;> simp [e, offset] <;> omega

/-- The known climb and the two stretches below row −3 have the indicated
combined length. Both intervening stretches have vertical arrivals. The
first drops from row x−92 to −4, the second from −3 to −4. -/
theorem lower (n a b c d duration : Nat)
    (chron : duration=lead n+(b-a)+(d-c)+6*(140+n)+99+32*(n%2))
    (ab : a ≤ b) (cd : c ≤ d)
    (first : (actual a).head=high n)
    (out1 : (location b).2 = -4) (in2 : (location c).2 = -3) (out2 : (location d).2 = -4)
    (v2 : (actual c).head.dir=(0,1)) :
    8*Count.gain n + 234 ≤ duration := by
  have x:=drop a (b-a)
  have y:=drop c (d-c)
  rw [Nat.add_sub_of_le ab] at x
  rw [Nat.add_sub_of_le cd] at y
  have m:=margin n
  unfold phi at x y
  rw [out1] at x
  rw [in2,out2,v2] at y
  unfold location at x
  rw [first] at x
  simp only [high,X] at x
  unfold lead at chron
  unfold Count.gain
  have v (t : Nat) : (actual t).head.dir.2.natAbs ≤ 1 := by
    have h:=orientation t
    dsimp only at h
    rcases h with ⟨_,u|u⟩|⟨_,u|u⟩ <;> simp [u]
  have v1:=v b
  have v3:=v d
  simp at x y
  omega

#print axioms drop
#print axioms lower
end Gate.Split
