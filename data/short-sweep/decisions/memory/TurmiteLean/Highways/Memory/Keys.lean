import TurmiteLean.Highways.Memory.Criterion

/-!
# Full-vector translation classes

The direction is fixed. Use the complete vector v, even if its two
coordinates share a divisor. In a single class with z(i) = c + q(i) v,
the temporal key is i - q(i) p. Before asks whether the key of j is
exactly d earlier than the key of i. It eliminates the choice of origin c.
-/

namespace TurmiteLean.Highways.Memory.Keys

variable {w : Word} {s : State} {A p : Nat} {v : Cell}

def slots (w : Word) (s : State) (A p : Nat) (i : Fin p) : Cell := pos w s (A+i.val)

def phase (hp : 0 < p) (t : Nat) : Fin p := ⟨t%p,Nat.mod_lt _ hp⟩

def Before (z : Fin p → Cell) (v : Cell) (i j : Fin p) (d : Nat) : Prop :=
  0 < d ∧ ∃ k : Int, (z j).1 = (z i).1 + k*v.1 ∧ (z j).2 = (z i).2 + k*v.2 ∧
    (i.val : Int) + k*p = (j.val : Int) + d

theorem phase_of (hp : 0 < p) (i : Fin p) (m : Nat) : phase hp (i.val+m*p) = i := by
  apply Fin.ext
  exact (Nat.add_mul_mod_self_right _ _ _).trans (Nat.mod_eq_of_lt i.isLt)

theorem decompose (hp : 0 < p) (t : Nat) : (phase hp t).val + t/p*p = t := by
  rw [Nat.mul_comm]
  exact Nat.mod_add_div _ _

private theorem along (h : Translates w s A p v) (u m : Nat) :
    pos w s (A+(u+m*p)) = PrefixCertificate.shift v m (pos w s (A+u)) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Nat.succ_mul,← Nat.add_assoc,← Nat.add_assoc,h _ (by omega), Nat.add_assoc A u,ih]
    apply Prod.ext <;> simp [shift, PrefixCertificate.shift,Int.add_mul,Int.add_assoc]

private theorem locate (h : Translates w s A p v) (hp : 0 < p) (t : Nat) :
    pos w s (A+t) =
      PrefixCertificate.shift v (t/p) (slots w s A p (phase hp t)) := by
  have he := along h (phase hp t).val (t/p)
  rw [decompose] at he
  exact he

private theorem eq_mult {k l : Int} (hv : v ≠ (0,0)) (h1 : k*v.1 = l*v.1)
    (h2 : k*v.2 = l*v.2) : k = l := by
  have e1 : (k-l)*v.1 = 0 := by rw [Int.sub_mul];omega
  have e2 : (k-l)*v.2 = 0 := by rw [Int.sub_mul];omega
  rw [Int.mul_eq_zero] at e1 e2
  by_cases h : k-l = 0
  · omega
  exact False.elim (hv (Prod.ext (e1.resolve_left h) (e2.resolve_left h)))

theorem key_iff {z : Fin p → Cell} (hv : v ≠ (0,0)) (i j : Fin p)
    (d : Nat) (q r : Int) (c : Cell)
    (hi : z i = (c.1 + q*v.1,c.2 + q*v.2))
    (hj : z j = (c.1 + r*v.1,c.2 + r*v.2)) :
    Before z v i j d ↔ 0 < d ∧ (i.val : Int)-q*p = ((j.val : Int)-r*p) + d := by
  unfold Before
  rw [hi,hj]
  simp only
  constructor
  · rintro ⟨hd,k,h1,h2,he⟩
    have h : k = r-q := eq_mult hv (by rw [Int.sub_mul];omega) (by rw [Int.sub_mul];omega)
    rw [h,Int.sub_mul] at he
    exact ⟨hd,by omega⟩
  · rintro ⟨hd,he⟩
    exact ⟨hd,r-q,by rw [Int.sub_mul];omega,by rw [Int.sub_mul];omega,
      by rw [Int.sub_mul];omega⟩

/-- Every earlier physical visit gives one predecessor key. -/
theorem before_of_visit (h : Translates w s A p v) (hp : 0 < p) {t u : Nat}
    (lt : u < t) (he : pos w s (A+u) = pos w s (A+t)) :
    Before (slots w s A p) v (phase hp t) (phase hp u) (t-u) := by
  rw [locate h hp u,locate h hp t] at he
  simp only [PrefixCertificate.shift,Prod.mk.injEq] at he
  have ta := decompose hp t
  have ua := decompose hp u
  refine ⟨by omega,((t/p:Nat):Int)-((u/p:Nat):Int),?_,?_,?_⟩
  · rw [Int.sub_mul];omega
  · rw [Int.sub_mul];omega
  · rw [Int.sub_mul,← Int.natCast_mul,← Int.natCast_mul];omega

/-- Once the indicated amount of prehistory is available, every earlier
key is realised by a genuine departure from the same physical site. -/
theorem visit_of_before (h : Translates w s A p v) (hp : 0 < p) {t d : Nat} {j : Fin p}
    (key : Before (slots w s A p) v (phase hp t) j d) (ht : d ≤ t) :
    ∃ u, u < t ∧ d = t-u ∧ phase hp u = j ∧ pos w s (A+u) = pos w s (A+t) := by
  obtain ⟨hd,k,h1,h2,he⟩ := key
  let n : Int := ((t/p : Nat) : Int) - k
  have hn : (j.val:Int) + n*p + d = (t:Int) := by
    unfold n
    rw [Int.sub_mul,← Int.natCast_mul]
    have := decompose hp t
    omega
  have nn : 0 ≤ n := by
    apply Int.le_of_not_gt
    intro neg
    have bad : (n+1)*p ≤ 0 := Int.mul_nonpos_of_nonpos_of_nonneg (by omega) (by omega)
    rw [Int.add_mul,Int.one_mul] at bad
    have := j.isLt
    omega
  have hu : (j.val+n.toNat*p:Nat) + d = t := by
    rw [← Int.toNat_of_nonneg nn,← Int.natCast_mul] at hn
    omega
  refine ⟨j.val+n.toNat*p,by omega,by omega,phase_of hp j _,?_⟩
  rw [along h,locate h hp t]
  change PrefixCertificate.shift v n.toNat (slots w s A p j) = _
  simp only [PrefixCertificate.shift,Int.toNat_of_nonneg nn,h1,h2,Prod.mk.injEq]
  unfold n
  rw [Int.sub_mul,Int.sub_mul]
  constructor <;> omega

theorem key_bound (h : Translates w s A p v) (hp : 0 < p) (hv : v ≠ (0,0))
    {i j : Fin p} {d : Nat} (key : Before (slots w s A p) v i j d) :
    d ≤ horizon p v := by
  have he : d ≤ d*p := by simpa only [Nat.mul_one] using Nat.mul_le_mul_left d hp
  have hd : d ≤ i.val+d*p := by omega
  have k : Before (slots w s A p) v (phase hp (i.val+d*p)) j d := by
    rw [phase_of];exact key
  obtain ⟨u,hu,hd',_,eq⟩ := visit_of_before h hp k hd
  have := return_lag h hp hv (a := A+u) (b := A+(i.val+d*p)) (by omega) (by omega) eq.symm
  omega

/-- A phase cannot occur twice at one site along a translating tail. -/
theorem phase_injective_at_site (h : Translates w s A p v) (hp : 0 < p)
    (hv : v ≠ (0,0)) {u t : Nat}
    (eq : pos w s (A+u) = pos w s (A+t)) (he : phase hp u = phase hp t) : u = t := by
  rw [locate h hp u,locate h hp t,he] at eq
  simp only [PrefixCertificate.shift,Prod.mk.injEq] at eq
  have hl : ((u/p : Nat):Int) = ((t/p : Nat):Int) := eq_mult hv (by omega) (by omega)
  have hq : u/p = t/p := by omega
  have ea := decompose hp u
  rw [he,hq,decompose] at ea
  exact ea.symm

end TurmiteLean.Highways.Memory.Keys
