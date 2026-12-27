/- The two tables are measured inputs, checked separately against the full fields.
   Vertices 0, 1 and 2 are home and the two targets. The remaining twelve pairs
   of vertices are the two headings per site, six above and six reflected.
   Selecting a site swaps outgoing arcs at both copies. -/
namespace Return40
abbrev Graph := Array Nat
def prior : Graph :=
  #[13,7,16,1,6,4,8,3,10,5,12,24,14,9,26,17,20,21,15,18,2,25,19,22,11,0,23]
def later : Graph :=
  #[5,14,16,1,6,4,8,3,10,21,12,9,13,26,7,17,20,0,15,18,25,23,19,11,22,2,24]
def turn (mask : Array Bool) (v : Nat) : Nat :=
  if v < 3 then v else
  if mask[((v-3)/2)%6]?.getD false then
    if v%2 == 1 then v+1 else v-1
  else v
def trace (g : Graph) (m : Array Bool) : Nat → Nat → Bool → Bool → Option (Bool × Bool)
  | 0, _, _, _ => none
  | k+1, j, u, l =>
    match g[turn m j]? with
    | none => none
    | some 0 => some (u,l)
    | some v => trace g m k v (u || v == 1) (l || v == 2)
def linked (g : Graph) (a b c d e f : Bool) :=
  trace g #[a,b,c,d,e,f] 27 0 false false
def entry (a b c : Bool) : Bool := c || (a && !b)
def both (b : Bool) := some (b,b)
set_option maxRecDepth 6000
set_option maxHeartbeats 12000000
theorem prior_law (a b c d e f : Bool) :
    linked prior a b c d e f = both (entry a b c && !d && !f) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide +kernel
theorem later_law (a b c d e f : Bool) :
    linked later a b c d e f = both (entry a b c || (!d && !e && f)) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide +kernel
theorem old_last_switch (a b c d e : Bool) :
    linked prior a b c d e true = both false := by
  rw [prior_law]
  simp
theorem new_third_switch (a b d e f : Bool) :
    linked later a b true d e f = both true := by
  rw [later_law]
  simp [entry]
theorem strict_inclusion (a b c d e f : Bool)
    (h : linked prior a b c d e f = both true) :
    linked later a b c d e f = both true := by
  rw [prior_law] at h
  rw [later_law]
  cases eq : entry a b c <;> simp [both, eq] at h ⊢
theorem converse_counterexample :
    linked later true true true false false true = both true ∧
    linked prior true true true false false true = both false := by
  rw [new_third_switch, old_last_switch]
  exact ⟨rfl,rfl⟩
end Return40
namespace Return40
def third : Graph :=
  #[4,14,20,15,5,8,6,1,10,3,12,9,13,26,7,21,0,17,16,18,25,23,19,11,22,2,24]
set_option maxRecDepth 6000
set_option maxHeartbeats 12000000
theorem third_law (a b c d e f : Bool) :
    linked third a b c d e f = both (!a && (c || (!d && !e && f))) := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide +kernel

theorem third_implies_later (a b c d e f : Bool)
    (h : linked third a b c d e f = both true) :
    linked later a b c d e f = both true := by
  rw [third_law] at h
  rw [later_law]
  cases a <;> cases c <;> simp [both,entry] at h ⊢
  exact h

theorem different_outcome :
    linked third true true true false false false = both false ∧
    linked later true true true false false false = both true := by
  rw [third_law, new_third_switch]
  exact ⟨rfl,rfl⟩
end Return40
