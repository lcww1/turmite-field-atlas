import FiniteExit

/-! A logarithmic correction at doubling columns excludes every eventually
affine duration on residue classes. This is conditional on an open clock law. -/
namespace Gate.Reset

def b (k : Nat) := 90 + 3*2^k

def affine (d : Nat → Int) (q N : Nat) :=
  ∀ n, N ≤ n → d (n+q+q)+d n = 2*d (n+q)

theorem slope {d : Nat → Int} {q N : Nat} (aff : affine d q N)
    (n : Nat) (late : N ≤ n) (k : Nat) :
    d (n+q*k+q)-d (n+q*k) = d (n+q)-d n := by
  induction k with
  | zero => simp
  | succ r ih =>
    have h:=aff (n+q*r) (by omega)
    rw [Nat.mul_succ,←Nat.add_assoc]
    omega

theorem multiple {d : Nat → Int} {q N : Nat} (aff : affine d q N)
    (n : Nat) (late : N ≤ n) (k : Nat) :
    d (n+q*k)-d n = k*(d (n+q)-d n) := by
  induction k with
  | zero => simp
  | succ r ih =>
    have h:=slope aff n late r
    rw [Nat.mul_succ,←Nat.add_assoc]
    push_cast
    rw [Int.add_mul,Int.one_mul]
    omega

theorem grows (k : Nat) : k+1 ≤ 2^k := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [Nat.pow_succ]
    omega

/-- Two equally spaced indices with the same residue give a third one,
and the ratio of the two successive column gaps is exactly 2^p. -/
theorem spacing (k p : Nat) :
    (b (k+p+p) : Int)-b (k+p) = ((2^p:Nat):Int)*(b (k+p)- (b k:Int)) := by
  unfold b
  rw [Nat.pow_add 2 (k+p) p,Nat.pow_add 2 k p]
  push_cast
  grind

theorem repeatResidue (q L : Nat) (hq : 0<q) :
    ∃ k p r, L ≤ k ∧ 0<p ∧ b (k+p)=b k + q*r := by
  have often : Often (fun _ => True) := fun t=>⟨t,by omega,trivial⟩
  obtain ⟨z,rep,_⟩:=maximal (f:=fun t=>((b t%q:Nat):Int)) (l:=0) (u:=q) often
    (by intros;omega)
    (by intro t _;have :=Nat.mod_lt (b t) hq; omega) q (by omega)
  obtain ⟨k,hk,_,ek⟩:=rep L
  obtain ⟨m,hm,_,em⟩:=rep (k+1)
  have le : b k ≤ b m := by
    unfold b
    have :=Nat.pow_le_pow_right (n:=2) (by decide) (show k≤m by omega)
    omega
  have sub:=Nat.div_le_div_right (c:=q) le
  refine ⟨k,m-k,b m/q-b k/q,hk,by omega,?_⟩
  rw [show k+(m-k)=m by omega,Nat.mul_sub]
  have a:=Nat.mod_add_div (b k) q
  have c:=Nat.mod_add_div (b m) q
  omega

theorem obstruction (d : Nat → Int) (K : Nat)
    (law : ∀ k, K ≤ k → d (b k)=20*(b k:Int)+16*(k:Int)-370)
    (q N : Nat) (hq : 0<q) : ¬ affine d q N := by
  intro aff
  obtain ⟨k,p,r,hk,hp,h1⟩:=repeatResidue q (K+N) hq
  have gp := grows p
  have late : N ≤ b k := by have := grows k;unfold b;omega
  have late2 : N ≤ b (k+p) := by omega
  let R:=2^p
  have spaced : (b (k+p+p):Int)-b (k+p)= (R:Int)*(b (k+p)-(b k:Int)) := spacing k p
  have h2 : b (k+p+p)=b (k+p)+q*(r*R) := by
    rw [h1] at spaced ⊢
    have e : (b (k+p+p):Int)=↑(b k+q*r+q*(r*R)) := by
      push_cast at *
      grind
    exact Int.ofNat_inj.mp e
  have s:=slope aff _ late r
  rw [←h1] at s
  have k1:=multiple aff _ late r
  have k2:=multiple aff _ late2 (r*R)
  rw [←h1] at k1
  rw [←h2,s] at k2
  have diff : d (b (k+p+p)) - d (b (k+p)) = (R:Int)*(d (b (k+p)) - d (b k)) := by
    rw [k1,k2]
    push_cast
    grind
  rw [law _ (by omega),law _ (by omega),law _ (by omega)] at diff
  have id : (p:Int)=(R:Int)*p := by
    push_cast at spaced diff ⊢
    grind
  have lower : 2 ≤ R := by unfold R;omega
  have le := Int.mul_le_mul_of_nonneg_right (show (2:Int)≤R by omega) (show (0:Int)≤p by omega)
  omega

#print axioms obstruction
end Gate.Reset

