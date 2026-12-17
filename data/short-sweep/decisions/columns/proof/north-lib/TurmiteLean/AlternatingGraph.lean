import TurmiteLean.Matching

namespace TurmiteLean

inductive EdgeTag where
  | segment | repairing
  deriving DecidableEq, Repr

structure AlternatingGraph (P : Type u) where
  segment : PerfectMatching P
  repairing : PerfectMatching P

namespace AlternatingGraph
variable {P : Type u} (G : AlternatingGraph P)

def matching : EdgeTag → PerfectMatching P
  | .segment => G.segment
  | .repairing => G.repairing

/-- The tag is part of edge identity, preserving parallel edges. -/
def Edge := (tag : EdgeTag) × (G.matching tag).Edge
def edgeAt (p : P) (tag : EdgeTag) : G.Edge := ⟨tag, (G.matching tag).edge p⟩
def Incident (p : P) (e : G.Edge) : Prop := (G.matching e.1).edge p = e.2
def Incidence (p : P) := {e : G.Edge // G.Incident p e}

theorem incident_endpoints (p q : P) (tag : EdgeTag) :
    G.Incident p (G.edgeAt q tag) ↔ p = q ∨ (G.matching tag).mate p = q :=
  (G.matching tag).edge_eq_iff p q

/-- Exactly two incident undirected edges, counted with multiplicity. -/
def incidenceBijection (p : P) : Bijection EdgeTag (G.Incidence p) where
  toFun tag := ⟨G.edgeAt p tag, rfl⟩
  invFun e := e.val.1
  left_inv _ := rfl
  right_inv e := by
    apply Subtype.ext
    cases e with
    | mk e h =>
      cases e with
      | mk tag edge =>
        change (⟨tag, (G.matching tag).edge p⟩ : G.Edge) = ⟨tag, edge⟩
        exact congrArg (fun e => (⟨tag, e⟩ : G.Edge)) h

theorem parallel_edges_distinct (p : P) :
    G.edgeAt p .segment ≠ G.edgeAt p .repairing := by
  intro h
  have := congrArg Sigma.fst h
  cases this

/-- A finite undirected path, extended by one matching edge at a time. -/
inductive Connected : P → P → Prop where
  | refl (p) : Connected p p
  | segment {p q} : Connected p q → Connected p (G.segment.mate q)
  | repairing {p q} : Connected p q → Connected p (G.repairing.mate q)

theorem connected_trans {p q r : P} (h : G.Connected p q) (k : G.Connected q r) :
    G.Connected p r := by
  induction k with
  | refl => exact h
  | segment _ ih => exact ih.segment
  | repairing _ ih => exact ih.repairing

theorem connected_symm {p q : P} (h : G.Connected p q) : G.Connected q p := by
  induction h with
  | refl => exact .refl _
  | @segment q _ ih =>
    apply G.connected_trans (q := q) _ ih
    simpa [G.segment.involutive] using (Connected.refl (G := G) (G.segment.mate q)).segment
  | @repairing q _ ih =>
    apply G.connected_trans (q := q) _ ih
    simpa [G.repairing.involutive] using (Connected.refl (G := G) (G.repairing.mate q)).repairing

def componentSetoid : Setoid P where
  r := G.Connected
  iseqv := ⟨Connected.refl, G.connected_symm, G.connected_trans⟩

def Component := Quotient G.componentSetoid
def component (p : P) : G.Component := Quotient.mk _ p

theorem component_eq_iff (p q : P) : G.component p = G.component q ↔ G.Connected p q :=
  ⟨fun h => Quotient.exact h, fun h => Quotient.sound (s := G.componentSetoid) h⟩

/-- A word is a path in the two generating involutions; head is applied last. -/
def follow : List EdgeTag → P → P
  | [], p => p
  | tag :: word, p => (G.matching tag).mate (follow word p)

theorem connected_iff_word (p q : P) : G.Connected p q ↔ ∃ w, G.follow w p = q := by
  constructor
  · intro h
    induction h with
    | refl => exact ⟨[], rfl⟩
    | segment _ ih =>
      obtain ⟨w, rfl⟩ := ih
      exact ⟨.segment :: w, rfl⟩
    | repairing _ ih =>
      obtain ⟨w, rfl⟩ := ih
      exact ⟨.repairing :: w, rfl⟩
  · rintro ⟨w, rfl⟩
    induction w with
    | nil => exact .refl p
    | cons tag w ih =>
      cases tag
      · exact ih.segment
      · exact ih.repairing

end AlternatingGraph
end TurmiteLean
