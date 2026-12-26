import GateData43
/- Frozen intervention on the 212-move trip preceding the northern
   passage. Each row represents one switch tail and both continuations.
   The suffix of a node number is a 32-bit certificate. -/
namespace Gate43
set_option maxRecDepth 12000
set_option maxHeartbeats 8000000

abbrev label (e : Row) := e.2.1
def dest (e : Row) (b : Bool) := if b then e.2.2.2 else e.2.2.1
def out (s : Nat → Bool) (e : Row) := dest e (s (label e))
inductive Reach (s : Nat → Bool) : Nat → Prop where
  | beginAtHome : Reach s home
  | step (e : Row) : e ∈ graph → Reach s e.1 → Reach s (out s e)

def sources := graph.map Prod.fst
abbrev legal (v : Nat) := v ≠ home ∧ (v ∈ sources ∨ v = goal ∨ v = stop)
theorem wellFormed : home ∈ sources ∧
    ∀ e ∈ graph, ∀ b, legal (dest e b) := by decide +kernel

abbrev separate (e f : Row) := ∀ b c : Bool, (label e = label f → b = c) →
    dest e b ≠ stop → dest e b ≠ dest f c
theorem disjoint : graph.Pairwise separate := by decide +kernel

-- A fixed assignment must lead from home to a terminal. Otherwise,
-- reachable tails map injectively into themselves, missing home.
theorem finishes (s : Nat → Bool) : Reach s goal ∨ Reach s stop := by
  classical
  apply Classical.byContradiction
  intro bad
  let used := fun e : Row => decide (Reach s e.1)
  let L := graph.filter used
  have each : ∀ e ∈ L, Reach s (out s e) ∧ legal (out s e) := by
    intro e he
    obtain ⟨edge,atTail⟩ := List.mem_filter.mp he
    exact ⟨.step e edge (of_decide_eq_true atTail),wellFormed.2 e edge _⟩
  have noStop (e : Row) (he : e ∈ L) : out s e ≠ stop := by
    intro eq
    exact bad (.inr (eq ▸ (each e he).1))
  have nd : (L.map (out s)).Nodup := by
    apply List.pairwise_map.mpr
    apply (disjoint.filter used).imp_of_mem
    intro e f he _ eq
    exact eq _ _ (fun h => congrArg s h) (noStop e he)
  have noHome : home ∉ L.map (out s) := by
    intro hit
    obtain ⟨e,he,q⟩ := List.mem_map.mp hit
    exact (each e he).2.1 q
  have incl : home :: L.map (out s) ⊆ L.map Prod.fst := by
    intro x hx
    have put (hx : x ∈ sources) (r : Reach s x) : x ∈ L.map Prod.fst := by
      obtain ⟨e,he,rfl⟩ := List.mem_map.mp hx
      exact List.mem_map.mpr ⟨e,List.mem_filter.mpr ⟨he,decide_eq_true r⟩,rfl⟩
    rcases List.mem_cons.mp hx with eq | hx
    · subst x
      exact put wellFormed.1 .beginAtHome
    obtain ⟨e,he,rfl⟩ := List.mem_map.mp hx
    obtain ⟨r,_,w⟩ := each e he
    rcases w with q|q|q
    · exact put q r
    · exact False.elim (bad (.inl (q ▸ r)))
    · exact False.elim (noStop e he q)
  have count := (List.nodup_cons.mpr ⟨noHome,nd⟩).length_le_of_subset incl
  simp only [List.length_cons,List.length_map] at count
  omega

def formula (a b c d e : Bool) := c && (!d || e || (b && !a))
def index (a b c d e : Bool) := a.toNat+2*b.toNat+4*c.toNat+8*d.toNat+16*e.toNat
def agrees (a b c d e : Bool) (j : Nat) (x : Bool) :=
  (j = 16 → x = a) ∧ (j = 19 → x = b) ∧ (j = 35 → x = c) ∧
  (j = 86 → x = d) ∧ (j = 87 → x = e)
instance (a b c d e : Bool) (j : Nat) (x : Bool) : Decidable (agrees a b c d e j x) := by
  unfold agrees; infer_instance

-- For each of the 32 assignments the other labels can be relaxed
-- independently. Reachable vertices retain the corresponding bit.
theorem cuts : ∀ a b c d e : Bool,
    home.testBit (index a b c d e) = true ∧
    goal.testBit (index a b c d e) = formula a b c d e ∧
    stop.testBit (index a b c d e) = !(formula a b c d e) ∧
    ∀ edge ∈ graph, ∀ z : Bool, agrees a b c d e (label edge) z →
       edge.1.testBit (index a b c d e) = true →
       (dest edge z).testBit (index a b c d e) = true := by decide +kernel

theorem gate (s : Nat → Bool) :
    Reach s goal ↔ formula (s 16) (s 19) (s 35) (s 86) (s 87) = true := by
  obtain ⟨a,b,c,d⟩ := cuts (s 16) (s 19) (s 35) (s 86) (s 87)
  have mark : ∀ v, Reach s v →
      v.testBit (index (s 16) (s 19) (s 35) (s 86) (s 87)) = true := by
    intro v hv
    induction hv with
    | beginAtHome => exact a
    | step edge member _ ih =>
      exact d edge member (s (label edge))
        ⟨congrArg s,congrArg s,congrArg s,congrArg s,congrArg s⟩ ih
  constructor
  · intro p
    exact b.symm.trans (mark goal p)
  · intro p
    rcases finishes s with h|h
    · exact h
    have q := mark stop h
    rw [c,p] at q
    contradiction

#print axioms gate
end Gate43
