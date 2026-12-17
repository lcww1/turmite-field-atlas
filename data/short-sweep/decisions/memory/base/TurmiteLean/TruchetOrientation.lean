import TurmiteLean.ComponentCardinality

namespace TurmiteLean
namespace TruchetOrientation
open SequentialRepairing SegmentExtraction ReconstructionConnectivity

def isEntry (r : LatticeHalfEdge) : Bool := match r.side with
  | .north | .south => !(oddColour r.cell)
  | .east | .west => oddColour r.cell

theorem cross_entry (r : LatticeHalfEdge) : isEntry (cross r) = !(isEntry r) := by
  obtain ⟨⟨x,y⟩,s⟩ := r
  have parity : (x+y)%2 = 0 ∨ (x+y)%2 = 1 := by omega
  rcases parity with h | h
  all_goals cases s <;> simp [isEntry,cross,neighbour,Side.opposite,oddColour,h]
  all_goals first | exact decide_eq_true (by omega) | exact decide_eq_false (by omega)

theorem internal_entry (T : Configuration) (r : LatticeHalfEdge) : isEntry (T.internal r) = !(isEntry r) := by
  obtain ⟨c,s⟩ := r
  cases ht : T c <;> cases ho : oddColour c <;> cases s <;> simp [isEntry,Configuration.internal,ht,ho,Tile.mate]

theorem opposite_entry (c : Cell) (s : Side) : isEntry ⟨c,s.opposite⟩ = isEntry ⟨c,s⟩ := by
  cases s <;> rfl

theorem power_entry (T : Configuration) (n : Nat) (r : LatticeHalfEdge) :
    isEntry (T.curveGraph.power n r) = isEntry r := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change isEntry (cross (T.internal (T.curveGraph.power n r))) = _
    rw [cross_entry,internal_entry,Bool.not_not,ih]

theorem segment_entry (T : Configuration) (F : ExchangedCells) (h : Terminates T F) (p : F.Port) :
    isEntry (F.global ((matching T F h).mate p)) = !(isEntry (F.global p)) := by
  obtain ⟨n,hn⟩ := endpoint_segment T F h p
  change isEntry (F.global (endpoint T F h p)) = _
  rw [← hn.1]
  exact (power_entry T n (cross (F.global p))).trans (cross_entry (F.global p))

@[simp] theorem singleton_cell (x : Cell) (p : (singleton x).Port) : p.cell.val = x := by
  have h := p.cell.property
  simpa [SequentialRepairing.singleton,ExchangedCells.Contains] using h

def atSide (x : Cell) (s : Side) : (singleton x).Port := ⟨⟨x,by simp [SequentialRepairing.singleton,ExchangedCells.Contains]⟩,s⟩

theorem singleton_side_spec (x : Cell) (p : (singleton x).Port) : atSide x p.side = p := by
  apply (singleton x).global_injective
  obtain ⟨c,s⟩ := p
  have hc : c.val = x := singleton_cell x ⟨c,s⟩
  simp only [atSide,ExchangedCells.global,hc]

/-- Four labelled ports of a singleton cell are exactly its four sides. -/
def sideBijection (x : Cell) : Bijection (singleton x).Port Side :=
  ⟨HalfEdge.side,atSide x,singleton_side_spec x,fun _ => rfl⟩

noncomputable def sideMatching (T : Configuration) (x : Cell) (h : Terminates T (singleton x)) : PerfectMatching Side where
  mate s := ((matching T (singleton x) h).mate (atSide x s)).side
  involutive s := by
    rw [singleton_side_spec,(matching T (singleton x) h).involutive]
    rfl
  fixedPointFree s := by
    intro he
    have hp := singleton_side_spec x ((matching T (singleton x) h).mate (atSide x s))
    rw [he] at hp
    exact (matching T (singleton x) h).fixedPointFree _ hp.symm

theorem sideMatching_noncrossing (T : Configuration) (x : Cell) (h : Terminates T (singleton x)) (s : Side) :
    (sideMatching T x h).mate s ≠ s.opposite := by
  intro he
  have hp := singleton_side_spec x ((matching T (singleton x) h).mate (atSide x s))
  rw [show ((matching T (singleton x) h).mate (atSide x s)).side = s.opposite from he] at hp
  have hb := segment_entry T (singleton x) h (atSide x s)
  rw [← hp] at hb
  change isEntry ⟨x,s.opposite⟩ = !(isEntry ⟨x,s⟩) at hb
  rw [opposite_entry] at hb
  cases hh : isEntry ⟨x,s⟩ <;> simp [hh] at hb

/-- Ordinary finite support yields finite half-edge reachability, without all curves being finite. -/
theorem component_finite (T U : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (agree : AgreeOutside T U F) (r : LatticeHalfEdge) (hit : F.Contains r.cell) :
    FinitePorts {s : LatticeHalfEdge // U.CurveConnected r s} := by
  classical
  let c : F.AffectedComponents U := ⟨U.curveComponent r,portAt F r hit,by rw [global_portAt]⟩
  obtain ⟨cs,hcs⟩ := intermediate_support_finite T U F h agree c
  let sides : List Side := [.north,.east,.south,.west]
  let hs : List LatticeHalfEdge := cs.flatMap (fun x => sides.map (fun s => ⟨x,s⟩))
  let xs : List {s : LatticeHalfEdge // U.CurveConnected r s} := hs.filterMap
    (fun s => if hh : U.CurveConnected r s then some ⟨s,hh⟩ else none)
  refine ⟨xs,?_⟩
  rintro ⟨s,conn⟩
  apply List.mem_filterMap.mpr
  refine ⟨s,?_,by simp [conn]⟩
  apply List.mem_flatMap.mpr
  have cellHit : s.cell ∈ cs := (hcs s.cell).mp
    ⟨U.arc s,(Quotient.sound (s := U.curveGraph.componentSetoid) conn).symm,rfl⟩
  refine ⟨s.cell,cellHit,List.mem_map.mpr ⟨s.side,?_,?_⟩⟩
  · cases s.side <;> simp [sides]
  · cases s; rfl

theorem singleton_termination (T U : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (agree : AgreeOutside T U F) (x : Cell) (hit : F.Contains x) : Terminates U (singleton x) := by
  apply finite_affected_implies_termination U (singleton x)
  intro p
  exact component_finite T U F h agree ((singleton x).global p) (by rw [show ((singleton x).global p).cell = x from singleton_cell x p]; exact hit)

/-- Exhaustive four-side classification; the prohibited third matching is explicit. -/
theorem matching_is_tile (M : PerfectMatching Side) (noncrossing : ∀ s, M.mate s ≠ s.opposite) :
    ∃ t : Tile, M = t.matching := by
  have iN := M.involutive .north; have iE := M.involutive .east
  have iS := M.involutive .south; have iW := M.involutive .west
  have nN := M.fixedPointFree .north; have nE := M.fixedPointFree .east
  have nS := M.fixedPointFree .south; have nW := M.fixedPointFree .west
  have cN := noncrossing .north; have cE := noncrossing .east
  have cS := noncrossing .south; have cW := noncrossing .west
  cases hN : M.mate .north <;> cases hE : M.mate .east <;>
    cases hS : M.mate .south <;> cases hW : M.mate .west <;>
    simp_all [Side.opposite]
  · exact ⟨.neSw,matching_ext (fun s => by cases s <;> simp [Tile.matching,Tile.mate,hN,hE,hS,hW])⟩
  · exact ⟨.nwSe,matching_ext (fun s => by cases s <;> simp [Tile.matching,Tile.mate,hN,hE,hS,hW])⟩

theorem singleton_segments_are_tile (T : Configuration) (x : Cell) (h : Terminates T (singleton x)) :
    ∃ t : Tile, sideMatching T x h = t.matching := matching_is_tile _ (sideMatching_noncrossing T x h)
end TruchetOrientation
end TurmiteLean
