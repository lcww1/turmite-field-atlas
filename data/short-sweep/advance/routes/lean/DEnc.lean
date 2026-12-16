import DDistinguish

/-!
# Mixed-radix choice codes

Read a prefix digit of radix four, one bit per outward block, a middle
digit and one bit per inward block. Every digit is recoverable from the
corresponding group of row turn lists. All indexing is zero-based.
-/
namespace Diagonal.Choice

structure Middle where
  radix : Nat
  positive : 0<radix
  bill : Nat
  rows : Nat
  body : Fin 2 → Fin radix → List Layer
  check : ∀ a i, OK (body a i) 0 (entrance a)
    (Frame.adjustPorts ⟨rows,1,1⟩ (exitPort (bit i))) bill rows
  distinct : ∀ a i j, code (body a i) = code (body a j) → i=j

def small : Middle := ⟨4,by decide,40,3,middle40,mid40_ok,mid40_inj⟩
def large : Middle := ⟨16,by decide,104,7,middle104,mid104_ok,mid104_inj⟩

def digit (r : Nat) (positive : 0<r) (k : Nat) : Fin r := ⟨k%r,Nat.mod_lt _ positive⟩
def binary := digit 2 (by decide)
def four := digit 4 (by decide)
def Middle.pick (m : Middle) := digit m.radix m.positive

theorem recover {r i j : Nat} {positive : 0<r} (a : digit r positive i=digit r positive j)
    (b : i/r=j/r) : i=j := by
  have he : i%r=j%r := congrArg Fin.val a
  calc
    i = i%r+r*(i/r) := (Nat.mod_add_div i r).symm
    _ = j%r+r*(j/r) := by rw [he,b]
    _ = j := Nat.mod_add_div j r

theorem peel {r n i : Nat} (positive : 0<r) (h : i<r*n) : i/r<n := by
  rw [Nat.div_lt_iff_lt_mul positive,Nat.mul_comm]
  exact h

theorem size_code {ls : List Layer} {h a b c d} (e : OK ls h a b c d) :
    (code ls).length=d := by simp [code,e.2.2]

def restore : Nat → Fin 2 → Nat → Code
  | 0,a,_ => code (top a)
  | j+1,a,r => code (inward a (binary r)) ++ restore j (binary r) (r/2)

theorem restore_size (j : Nat) (a : Fin 2) (r : Nat) : (restore j a r).length=12+2*j := by
  induction j generalizing a r with
  | zero => exact size_code (top_ok a)
  | succ j ih =>
    rw [restore,List.length_append,size_code (back_ok _ _),ih]
    omega

theorem restore_injective (j : Nat) (a : Fin 2) (i l : Nat)
    (hi : i<2^j) (hl : l<2^j) (eq : restore j a i = restore j a l) : i=l := by
  induction j generalizing a i l with
  | zero => simp only [Nat.pow_zero] at hi hl; omega
  | succ j ih =>
    rw [restore,restore] at eq
    obtain ⟨d,t⟩ := List.append_inj eq ((size_code (back_ok _ _)).trans (size_code (back_ok _ _)).symm)
    have bitEq := back_inj _ _ _ d
    rw [bitEq] at t
    rw [Nat.pow_succ,Nat.mul_comm] at hi hl
    exact recover bitEq (ih _ _ _ (peel (by decide) hi) (peel (by decide) hl) t)

def Middle.ahead (m : Middle) : Nat → Nat → Fin 2 → Nat → Code
  | 0,d,a,r => code (m.body a (m.pick r)) ++ restore d (bit (m.pick r)) (r/m.radix)
  | j+1,d,a,r => code (outward a (binary r)) ++ m.ahead j (d+3) (binary r) (r/2)

def Middle.options (m : Middle) : Nat → Nat → Nat
  | 0,d => m.radix*2^d
  | j+1,d => 2*m.options j (d+3)

theorem Middle.options_formula (m : Middle) (j d : Nat) :
    m.options j d = m.radix * (2^d * 16^j) := by
  induction j generalizing d with
  | zero => simp [options]
  | succ j ih =>
    rw [options,ih,Nat.pow_add,Nat.pow_succ 16,show 16=2*(2:Nat)^3 by decide]
    ac_rfl

theorem Middle.ahead_size (m : Middle) (j d : Nat) (a : Fin 2) (r : Nat) :
    (m.ahead j d a r).length = m.rows+12+2*d+8*j := by
  induction j generalizing d a r with
  | zero =>
    rw [ahead,List.length_append,size_code (m.check _ _),restore_size]
    omega
  | succ j ih =>
    rw [ahead,List.length_append,size_code (out_ok _ _),ih]
    omega

theorem Middle.ahead_injective (m : Middle) (j d : Nat) (a : Fin 2) (i l : Nat)
    (hi : i<m.options j d) (hl : l<m.options j d)
    (eq : m.ahead j d a i = m.ahead j d a l) : i=l := by
  induction j generalizing d a i l with
  | zero =>
    rw [ahead,ahead] at eq
    obtain ⟨e,t⟩ := List.append_inj eq ((size_code (m.check _ _)).trans (size_code (m.check _ _)).symm)
    have v := m.distinct _ _ _ e
    rw [v] at t
    rw [options] at hi hl
    exact recover v (restore_injective _ _ _ _ (peel m.positive hi) (peel m.positive hl) t)
  | succ j ih =>
    rw [ahead,ahead] at eq
    obtain ⟨e,t⟩ := List.append_inj eq ((size_code (out_ok _ _)).trans (size_code (out_ok _ _)).symm)
    have v := out_inj _ _ _ e
    rw [v] at t
    rw [options] at hi hl
    exact recover v (ih _ _ _ _ (peel (by decide) hi) (peel (by decide) hl) t)

def Middle.full (m : Middle) (p : Bool) (k r : Nat) : Code :=
  symbol row0 :: (code (first p (four r)) ++ m.ahead k 0 (bit (four r)) (r/4))

theorem Middle.full_size (m : Middle) (p : Bool) (k r : Nat) :
    (m.full p k r).length = prefixDepth p-1 + (m.rows+12+8*k) + 1 := by
  rw [full,List.length_cons,List.length_append,size_code (first_ok _ _),ahead_size]

theorem Middle.full_injective (m : Middle) (p : Bool) (k i l : Nat)
    (hi : i<4*m.options k 0) (hl : l<4*m.options k 0)
    (eq : m.full p k i = m.full p k l) : i=l := by
  have h := (List.cons.inj eq).2
  obtain ⟨e,t⟩ := List.append_inj h ((size_code (first_ok _ _)).trans (size_code (first_ok _ _)).symm)
  have v := first_inj _ _ _ e
  rw [v] at t
  exact recover v (m.ahead_injective _ _ _ _ _ (peel (by decide) hi) (peel (by decide) hl) t)

end Diagonal.Choice
