/- Reachability with a budget of disjoint successor exchanges.
   A fixed point of mate is a non-switchable tail. The domain need
   not be finite. Exits can be represented by absorbing vertices. -/
namespace Route43
variable {V : Type}

inductive Hits (g : V → V) (t : V) : V → Prop where
  | done : Hits g t t
  | step (v : V) : Hits g t (g v) → Hits g t v

-- The relaxed walk may decide anew at every departure.
inductive Walk (f mate : V → V) (t : V) : V → Nat → Prop where
  | done : Walk f mate t t 0
  | normal {n : Nat} (x : V) : Walk f mate t (f x) n → Walk f mate t x n
  | other {n : Nat} (x : V) : Walk f mate t (f (mate x)) n → Walk f mate t x (n+1)

-- Repointing just two tails. If the old route is broken, use the
-- suffix after its last departure from either of those tails.
private theorem suffix {g h : V → V} {x y t w : V}
    (same : ∀ v, v ≠ x → v ≠ y → h v = g v) (p : Hits g t w) :
    Hits h t w ∨ Hits h t (g x) ∨ Hits h t (g y) := by
  induction p with
  | done => exact .inl .done
  | step v _ ih =>
    rcases ih with q|q|q
    · by_cases a : v = x
      · exact .inr (.inl (a ▸ q))
      by_cases b : v = y
      · exact .inr (.inr (b ▸ q))
      exact .inl (.step v (by rw [same v a b]; exact q))
    · exact .inr (.inl q)
    · exact .inr (.inr q)

-- When prepending x → z one can instead keep the old assignment
-- if the suffix already passes through x. The only other changed
-- tail y used to lead to z, so a break there can be bypassed.
private theorem prepend {g h : V → V} {x y t z : V}
    (same : ∀ v, v ≠ x → v ≠ y → h v = g v)
    (out : h x = z) (alt : g x = z ∨ g y = z) (p : Hits g t z) :
    Hits g t x ∨ Hits h t x := by
  rcases alt with a|b
  · exact .inl (.step x (a.symm ▸ p))
  suffices Hits g t x ∨ Hits h t z by
    rcases this with r|r
    · exact .inl r
    · exact .inr (.step x (out.symm ▸ r))
  have lift : ∀ w, Hits g t w → Hits g t x ∨ Hits h t z ∨ Hits h t w := by
    intro w hw
    induction hw with
    | done => exact .inr (.inr .done)
    | step v hv ih =>
      rcases ih with q|q|q
      · exact .inl q
      · exact .inr (.inl q)
      · by_cases a : v = x
        · exact .inl (a ▸ Hits.step v hv)
        by_cases e : v = y
        · rw [e,b] at q
          exact .inr (.inl q)
        exact .inr (.inr (.step v (by rw [same v a e]; exact q)))
  rcases lift z p with q|q|q
  · exact .inl q
  · exact .inr q
  · exact .inr q

variable [DecidableEq V] (f mate : V → V)
def onPair (S : List V) (x : V) := x ∈ S ∨ mate x ∈ S
instance (S : List V) (x : V) : Decidable (onPair mate S x) := by
  unfold onPair
  infer_instance

-- Either representative selects a pair. No distinctness of S is needed.
def fixed (S : List V) (x : V) := if onPair mate S x then f (mate x) else f x
def dropPair (S : List V) (x : V) := S.filter (fun v => decide (v ≠ x ∧ v ≠ mate x))

variable (inv : ∀ v, mate (mate v) = v)
include inv
private theorem outside (S : List V) (x v : V) (a : v ≠ x) (b : v ≠ mate x) :
    fixed f mate (dropPair mate S x) v = fixed f mate S v ∧
    fixed f mate (x::S) v = fixed f mate S v := by
  have c : mate v ≠ x := fun e => b ((inv v).symm.trans (congrArg mate e))
  have d : mate v ≠ mate x := fun e =>
    a (((inv v).symm.trans (congrArg mate e)).trans (inv x))
  simp [fixed,onPair,dropPair,a,b,c,d]

private theorem alternatives (S : List V) (x : V) :
    (fixed f mate S x = f x ∨ fixed f mate S (mate x) = f x) ∧
    (fixed f mate S x = f (mate x) ∨ fixed f mate S (mate x) = f (mate x)) := by
  have e : onPair mate S (mate x) ↔ onPair mate S x := by
    simp [onPair,inv,or_comm]
  by_cases q : onPair mate S x <;> simp [fixed,inv,e,q]

theorem realize {x t : V} {n : Nat} (w : Walk f mate t x n) :
    ∃ S : List V, S.length ≤ n ∧ Hits (fixed f mate S) t x := by
  induction w with
  | done => exact ⟨[],Nat.le_refl _,.done⟩
  | @normal n x _ ih =>
    obtain ⟨S,c,p⟩ := ih
    have z : fixed f mate (dropPair mate S x) x = f x := by
      simp [fixed,onPair,dropPair]
    have change := prepend (fun v a b => (outside f mate inv S x v a b).1)
      z (alternatives f mate inv S x).1 p
    rcases change with q|q
    · exact ⟨S,c,q⟩
    · exact ⟨_,Nat.le_trans (List.length_filter_le _ _) c,q⟩
  | @other n x _ ih =>
    obtain ⟨S,c,p⟩ := ih
    have z : fixed f mate (x::S) x = f (mate x) := by simp [fixed,onPair]
    have change := prepend (fun v a b => (outside f mate inv S x v a b).2)
      z (alternatives f mate inv S x).2 p
    rcases change with q|q
    · exact ⟨S,Nat.le_succ_of_le c,q⟩
    · exact ⟨x::S,Nat.succ_le_succ c,q⟩

theorem relax (S : List V) {x t : V} (p : Hits (fixed f mate S) t x) :
    ∃ n, n ≤ S.length ∧ Walk f mate t x n := by
  suffices ∀ k, ∀ U : List V, U.length = k → ∀ v, Hits (fixed f mate U) t v →
      ∃ n, n ≤ k ∧ Walk f mate t v n from this S.length S rfl x p
  intro k
  induction k using Nat.strongRecOn with
  | ind k smaller =>
    intro U size v path
    induction path with
    | done => exact ⟨0,Nat.zero_le _,.done⟩
    | step u tail ih =>
      by_cases q : onPair mate U u
      · let T := dropPair mate U u
        have less : T.length < k := by
          rw [← size]
          apply List.length_filter_lt_length_iff_exists.mpr
          rcases q with m|m
          · exact ⟨u,m,by simp⟩
          · exact ⟨mate u,m,by simp⟩
        have e : fixed f mate U u = f (mate u) := by simp [fixed,q]
        have j : fixed f mate U (mate u) = f u := by
          have q' : onPair mate U (mate u) := by
            unfold onPair at *
            rw [inv]
            exact Or.symm q
          simp [fixed,q',inv]
        have path' : Hits (fixed f mate T) t (f (mate u)) ∨ Hits (fixed f mate T) t (f u) := by
          have h := suffix (fun v a b => (outside f mate inv U u v a b).1) tail
          rw [e,j] at h
          exact h.elim Or.inl id
        rcases path' with r|r
        · obtain ⟨n,b,w⟩ := smaller T.length less T rfl _ r
          exact ⟨n+1,by omega,.other u w⟩
        · obtain ⟨n,b,w⟩ := smaller T.length less T rfl _ r
          exact ⟨n,by omega,.normal u w⟩
      · obtain ⟨n,c,w⟩ := ih
        rw [show fixed f mate U u = f u by simp [fixed,q]] at w
        exact ⟨n,c,.normal u w⟩

theorem budget (x t : V) (b : Nat) :
    (∃ S : List V, S.length ≤ b ∧ Hits (fixed f mate S) t x) ↔
    (∃ n, n ≤ b ∧ Walk f mate t x n) := by
  constructor
  · rintro ⟨S,c,p⟩
    obtain ⟨n,k,w⟩ := relax f mate inv S p
    exact ⟨n,Nat.le_trans k c,w⟩
  · rintro ⟨n,c,p⟩
    obtain ⟨S,k,w⟩ := realize f mate inv p
    exact ⟨S,Nat.le_trans k c,w⟩

#print axioms budget
end Route43
