import VisitReduction

namespace VisitReduction
open StripMotion StripGeometry

/-- Eventual periodicity of physical *positions*, allowing zero drift. -/
def Eventually (x : Nat → Int) (p N : Nat) (D : Int) : Prop :=
  ∀ t : Nat, N ≤ t → x (t+p) = x t + D

theorem multiple {x : Nat → Int} {p N : Nat} {D : Int}
    (h : Eventually x p N D) {t : Nat} (ht : N ≤ t) (k : Nat) :
    x (t+p*k) = x t + k*D := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Nat.mul_succ, ← Nat.add_assoc, h _ (by omega), ih]
    simp [Int.add_mul, Int.add_assoc]

/-- A block takes F+J*n moves. Advancing by two periods in block count
therefore takes a whole number of periods in physical time. -/
theorem block_multiple {s : Nat → Nat} {F J : Nat}
    (span : ∀ n, s (n+1) = s n + (F+J*n)) (n p : Nat) :
    s (n+2*(p+1)) = s n + (p+1)*(2*F+J*(2*n+2*p+1)) := by
  induction p with
  | zero =>
    rw [show n+2*(0+1) = n+1+1 by omega,span,span]
    grind
  | succ p ih =>
    rw [show n+2*(p+1+1) = n+2*(p+1)+1+1 by omega,span,span,ih]
    grind

theorem no_period {x : Nat → Int} {s : Nat → Nat} {F J : Nat} {b R : Int}
    (base : F > 0) (growth : J > 0) (nonzero : R ≠ 0)
    (span : ∀ n, s (n+1) = s n + (F+J*n))
    (pos : ∀ n, x (s n) = b + n*R)
    (p N : Nat) (D : Int) :
    ¬ Eventually x (p+1) N D := by
  have large (n : Nat) : n ≤ s n := by
    induction n with
    | zero => omega
    | succ n ih => rw [span]; omega
  intro rep
  have diff (n : Nat) (hn : N ≤ n) :
      (2*(p+1) : Int)*R = (2*F+J*(2*n+2*p+1) : Nat)*D := by
    have h := multiple rep (Nat.le_trans hn (large n)) (2*F+J*(2*n+2*p+1))
    rw [← block_multiple span n p, pos, pos] at h
    push_cast at h
    grind
  have a := diff N (by omega)
  have c := diff (N+1) (by omega)
  push_cast at a c
  have q : (J:Int)*D=0 := by grind
  have d : D=0 := (Int.mul_eq_zero.mp q).resolve_left (by omega)
  rw [d,Int.mul_zero] at a
  exact nonzero ((Int.mul_eq_zero.mp a).resolve_left (by omega))

#print axioms no_period

/-- Combine ledger reduction with the clock argument. Project onto either
coordinate whose value changes by a nonzero R from block to block. -/
theorem physical_no_translation
    {p : Path} {r : Reads} {last T : Nat}
    (w : Palette) (turns : Follows p r w)
    (finite : ∀ z, radius z ≤ T → ∀ t, t < last → (p t).loc = z →
      r t = (history p r z t).length % w.size)
    (bound : ∀ z, radius z ≤ T → ClosedAt p z last)
    (outside : ∀ z, T < radius z → ∃ y k j, Smaller y z ∧
      ClosedAt p z k ∧ history p r z k = history p r y j)
    (axis : Cell → Int) (linear : ∀ u v, axis (add u v) = axis u + axis v)
    {s : Nat → Nat} {F J : Nat} {b R : Int}
    (base : F > 0) (growth : J > 0) (nonzero : R ≠ 0)
    (span : ∀ n, s (n+1) = s n + (F+J*n))
    (pos : ∀ n, axis (p (s n)).loc = b + n*R)
    (period N : Nat) (positive : 0 < period) (drift : Cell) :
    ¬ ∀ t, N ≤ t → (run w.rule (onBlank p) (t+period)).head.loc =
         add (run w.rule (onBlank p) t).head.loc drift := by
  obtain _ | k := period
  · omega
  intro rep
  apply no_period (x := fun t => axis (p t).loc) base growth nonzero span pos k N (axis drift)
  intro t ht
  have q := rep t ht
  have eq := from_complete_ledgers w turns finite bound outside
  rw [eq,eq] at q
  change (p (t + (k+1))).loc = add (p t).loc drift at q
  exact (congrArg axis q).trans (linear _ _)

#print axioms physical_no_translation
end VisitReduction
