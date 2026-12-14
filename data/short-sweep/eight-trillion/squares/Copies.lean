import Motion
/-!
Chain translated instances of one checked finite passage.
No independence of its individual visits is assumed.
-/
namespace StripMotion
open StripGeometry

def Image (p : Plan) (a b : Nat) (P : Cell → Prop) (y : Cell) : Prop :=
  ∃ z, P z ∧ p.Stretch a b z y

variable {σ : Type}

def Matches (p : Plan) (a b : Nat) (P : Cell → Prop) (reference actual : Board σ) : Prop :=
  ∀ z, P z → ∀ y, p.Stretch a b z y → actual y = reference z

/-- One shifted copy at each index 0 through last. -/
structure Copies (p : Plan) (a b : Nat) (A : Cell → Prop) where
  last : Nat
  offset : Nat → Cell
  distinct : ∀ i j, i≤last → j≤last → offset i = offset j → i=j
  cover : ∀ z, A z → ∀ y, p.Stretch a b z y ↔ ∃ i, i≤last ∧ y=add z (offset i)

namespace Copies
variable {p : Plan} {a b : Nat} {A P : Cell → Prop}
variable (c : Copies p a b A) (w : Rule σ) (s u : State σ) (n : Nat)

def done (k : Nat) (z y : Cell) : Prop :=
  A z ∧ ∃ i, i<k ∧ y=add z (c.offset i)

def Partial (P : Cell → Prop) (k : Nat) : Prop :=
  ∀ z, P z → ∀ y, p.Stretch a b z y →
  (c.done k z y → (run w u (k*n)).tape y = (run w s n).tape z) ∧
  (¬c.done k z y → (run w u (k*n)).tape y = s.tape z)

theorem start (h : Matches p a b P s.tape u.tape) : c.Partial w s u n P 0 := by
  intro z hz y hy
  simpa [done,run] using h z hz y hy

theorem aligned (sub : ∀z,A z → P z) {k : Nat} (hk : k≤c.last)
    (h : c.Partial w s u n P k)
    (head : (run w u (k*n)).head=s.head.shift (c.offset k)) :
    Same A (c.offset k) s (run w u (k*n)) := by
  refine ⟨head,?_⟩
  intro z hz
  have exp := (c.cover z hz _).mpr ⟨k,hk,rfl⟩
  apply (h z (sub z hz) _ exp).2
  rintro ⟨_,i,hi,e⟩
  have same:=c.distinct k i hk (by omega) (cancel_add.mp e)
  omega

theorem advance (out : ∀z,P z → p.Exterior 0 z) (pass : Within w A s n)
    {k : Nat} (hk : k≤c.last)
    (h : c.Partial w s u n P k)
    (sync : Same A (c.offset k) s (run w u (k*n))) :
    c.Partial w s u n P (k+1) := by
  intro z hz y hy
  rw [Nat.succ_mul,run_add]
  by_cases hit : A z ∧ y=add z (c.offset k)
  · have ok : c.done (k+1) z y := ⟨hit.1,k,by omega,hit.2⟩
    constructor
    · intro _
      rw [hit.2]
      exact (sync.move pass).2 z hit.1
    · intro no
      exact False.elim (no ok)
  · have eq : c.done (k+1) z y ↔ c.done k z y := by
      constructor
      · rintro ⟨ha,i,hi,e⟩
        have ne : i≠k := by
          intro hk'
          subst i
          exact hit ⟨ha,e⟩
        exact ⟨ha,i,by omega,e⟩
      · rintro ⟨ha,i,hi,e⟩
        exact ⟨ha,i,by omega,e⟩
    have away : ¬ (∃ x, A x ∧ y=add x (c.offset k)) := by
      rintro ⟨x,hx,e⟩
      have exp := (c.cover x hx y).mpr ⟨k,hk,e⟩
      have same := p.injective2 (out z hz) hy exp
      subst x
      exact hit ⟨hx,e⟩
    rw [(sync.passage pass).unchanged away,eq]
    exact h z hz y hy

theorem prefix_copies
    (out : ∀z,P z → p.Exterior 0 z) (sub : ∀z,A z → P z) (pass : Within w A s n)
    (h : Matches p a b P s.tape u.tape)
    (startHead : u.head = s.head.shift (c.offset 0))
    (chain : ∀ i,i<c.last → (run w s n).head.shift (c.offset i) = s.head.shift (c.offset (i+1)))
    (k : Nat) (hk : k≤c.last) :
    c.Partial w s u n P k ∧ (run w u (k*n)).head=s.head.shift (c.offset k) ∧
    Within w (Image p a b A) u (k*n) := by
  induction k with
  | zero =>
    refine ⟨c.start w s u n h,by simpa [run] using startHead,?_⟩
    intro i hi
    omega
  | succ i ih =>
    obtain ⟨t,hd,seg⟩ := ih (by omega)
    have align:=c.aligned w s u n sub (by omega) t hd
    refine ⟨c.advance w s u n out pass (by omega) t align,?_,?_⟩
    · rw [Nat.succ_mul,run_add,(align.move pass).1,chain i (by omega)]
    · rw [Nat.succ_mul]
      apply seg.concat
      refine (align.passage pass).weaken ?_
      rintro y ⟨z,hz,e⟩
      exact ⟨z,hz,(c.cover z hz y).mpr ⟨i,by omega,e⟩⟩

theorem all_copies
    (out : ∀z,P z → p.Exterior 0 z) (sub : ∀z,A z → P z) (pass : Within w A s n)
    (h : Matches p a b P s.tape u.tape)
    (startHead : u.head = s.head.shift (c.offset 0))
    (chain : ∀ i,i<c.last → (run w s n).head.shift (c.offset i) = s.head.shift (c.offset (i+1))) :
    let v:=run w u ((c.last+1)*n)
    Matches p a b P (run w s n).tape v.tape ∧
      v.head=(run w s n).head.shift (c.offset c.last) ∧
      Within w (Image p a b P) u ((c.last+1)*n) := by
  obtain ⟨t,hd,seg⟩ := c.prefix_copies w s u n out sub pass h startHead chain c.last (by omega)
  have aligned := c.aligned w s u n sub (by omega) t hd
  have all := c.advance w s u n out pass (by omega) t aligned
  refine ⟨?_,?_,?_⟩
  · intro z hz y hy
    obtain ⟨used,idle⟩:=all z hz y hy
    by_cases ha : A z
    · obtain ⟨i,hi,e⟩ := (c.cover z ha y).mp hy
      exact used ⟨ha,i,by omega,e⟩
    · rw [pass.unchanged ha]
      exact idle (fun g => ha g.1)
  · 
    rw [Nat.succ_mul,run_add,(aligned.move pass).1]
  · rw [Nat.succ_mul]
    apply Within.concat
    · refine seg.weaken ?_
      rintro y ⟨z,hz,e⟩
      exact ⟨z,sub z hz,e⟩
    · refine (aligned.passage pass).weaken ?_
      rintro y ⟨z,hz,e⟩
      exact ⟨z,sub z hz,(c.cover z hz y).mpr ⟨c.last,by omega,e⟩⟩
end Copies
end StripMotion
#print axioms StripMotion.Copies.all_copies
