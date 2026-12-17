import TurmiteLean.ExchangedCells

namespace TurmiteLean
namespace SegmentExtraction
variable (T : Configuration) (F : ExchangedCells)

/-- Cross out of p, then traverse old internal arcs and external boundaries. -/
def trajectory (p : LatticeHalfEdge) (n : Nat) : LatticeHalfEdge := T.curveGraph.power n (cross p)
@[simp] theorem trajectory_zero (p : LatticeHalfEdge) : trajectory T p 0 = cross p := rfl
theorem trajectory_succ (p : LatticeHalfEdge) (n : Nat) :
    trajectory T p (n+1) = cross (T.internal (trajectory T p n)) := rfl

def FirstReturn (p q : F.Port) (n : Nat) : Prop :=
  trajectory T (F.global p) n = F.global q ∧
  ∀ k, k < n → ¬ F.Contains (trajectory T (F.global p) k).cell
def Segment (p q : F.Port) : Prop := ∃ n, FirstReturn T F p q n

/-- Only eventual return is assumed, not an endpoint matching. -/
def Terminates : Prop := ∀ p : F.Port, ∃ n, F.Contains (trajectory T (F.global p) n).cell
def AffectedOldFinite : Prop := ∀ p : F.Port,
  FinitePorts {h : LatticeHalfEdge // T.CurveConnected (F.global p) h}

theorem finite_affected_implies_termination (finite : AffectedOldFinite T F) : Terminates T F := by
  intro p
  let a := T.internal (F.global p)
  have ha : T.CurveConnected (F.global p) a :=
    (AlternatingGraph.Connected.refl (G := T.curveGraph) (F.global p)).repairing
  let seq (n : Nat) : {h : LatticeHalfEdge // T.CurveConnected (F.global p) h} :=
    ⟨T.curveGraph.power n a, T.curveGraph.connected_trans ha (T.curveGraph.connected_power a n)⟩
  obtain ⟨i,j,hij,he⟩ := finite_sequence_repeats (finite p) seq
  have he := congrArg Subtype.val he
  obtain ⟨k,hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt hij)
  have hp : T.curveGraph.power k a = a := by
    apply T.curveGraph.power_injective i
    simpa [seq,hk,T.curveGraph.power_add] using he.symm
  have hpos : 0 < k := by omega
  cases k with
  | zero => omega
  | succ n =>
    refine ⟨n, ?_⟩
    rw [T.curveGraph.power_succ_right] at hp
    have hq : T.curveGraph.Q a = cross (F.global p) := by
      simp [a,Configuration.curveGraph,AlternatingGraph.Q,Configuration.internalMatching,externalMatching]
    rw [hq] at hp
    change F.Contains (T.curveGraph.power n (cross (F.global p))).cell
    rw [hp]
    exact p.cell.property

theorem firstReturn_exists (termination : Terminates T F) (p : F.Port) :
    ∃ q n, FirstReturn T F p q n := by
  obtain ⟨n, hn, hmin⟩ := exists_least_nat
    (fun n => F.Contains (trajectory T (F.global p) n).cell) (termination p)
  let h := trajectory T (F.global p) n
  refine ⟨⟨⟨h.cell,hn⟩,h.side⟩, n, ?_, hmin⟩
  rfl

theorem firstReturn_unique {p q r : F.Port} {n m : Nat}
    (h : FirstReturn T F p q n) (k : FirstReturn T F p r m) : n = m ∧ q = r := by
  have hn : F.Contains (trajectory T (F.global p) n).cell := h.1 ▸ q.cell.property
  have hm : F.Contains (trajectory T (F.global p) m).cell := k.1 ▸ r.cell.property
  have he : n = m := by
    by_cases hnm : n < m
    · exact False.elim (k.2 n hnm hn)
    by_cases hmn : m < n
    · exact False.elim (h.2 m hmn hm)
    omega
  refine ⟨he, F.global_injective ?_⟩
  exact h.1.symm.trans (he ▸ k.1)

theorem firstReturn_ne {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) : q ≠ p := by
  intro he
  subst q
  exact T.curveGraph.power_ne_segment n (cross (F.global p))
    (by simpa [trajectory,Configuration.curveGraph, externalMatching] using h.1)

/-- Reverse traversal has the same number of surviving arcs. -/
theorem reverse_endpoint {p q : F.Port} {n : Nat}
    (h : FirstReturn T F p q n) : trajectory T (F.global q) n = F.global p := by
  have hr := T.curveGraph.power_segment_power n (cross (F.global p))
  change T.curveGraph.power n (cross (T.curveGraph.power n (cross (F.global p)))) = _ at hr
  have he : T.curveGraph.power n (cross (F.global p)) = F.global q := h.1
  rw [he] at hr
  simpa [trajectory,Configuration.curveGraph,externalMatching] using hr

theorem reverse_interior {p q : F.Port} {n k j : Nat}
    (h : FirstReturn T F p q n) (hn : n = k+(j+1)) :
    trajectory T (F.global q) k = T.internal (trajectory T (F.global p) j) := by
  calc
    trajectory T (F.global q) k =
        T.curveGraph.power k (cross (T.curveGraph.power n (cross (F.global p)))) := by
          have he : T.curveGraph.power n (cross (F.global p)) = F.global q := h.1
          rw [he]; rfl
    _ = cross (T.curveGraph.power (j+1) (cross (F.global p))) := by
      rw [hn,T.curveGraph.power_add]
      exact T.curveGraph.power_segment_power k _
    _ = T.internal (trajectory T (F.global p) j) := by
      rw [T.curveGraph.power_succ]
      exact cross_involutive _

theorem firstReturn_symm {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) :
    FirstReturn T F q p n := by
  refine ⟨reverse_endpoint T F h, ?_⟩
  intro k hk
  let j := n-1-k
  rw [reverse_interior T F h (show n = k+(j+1) by dsimp [j]; omega)]
  exact h.2 j (by dsimp [j]; omega)

/-- Connectivity after deleting all old internal arcs at F. -/
inductive SurvivingConnected : LatticeHalfEdge → LatticeHalfEdge → Prop where
  | refl (p) : SurvivingConnected p p
  | external {p q} : SurvivingConnected p q → SurvivingConnected p (cross q)
  | internal {p q} : SurvivingConnected p q → ¬ F.Contains q.cell → SurvivingConnected p (T.internal q)

theorem surviving_trans {p q r : LatticeHalfEdge}
    (h : SurvivingConnected T F p q) (k : SurvivingConnected T F q r) :
    SurvivingConnected T F p r := by
  induction k with
  | refl => exact h
  | external _ ih => exact ih.external
  | internal _ hout ih => exact ih.internal hout

theorem surviving_symm {p q : LatticeHalfEdge} (h : SurvivingConnected T F p q) :
    SurvivingConnected T F q p := by
  induction h with
  | refl => exact .refl _
  | @external q _ ih =>
    apply surviving_trans T F (q := q) _ ih
    simpa using (SurvivingConnected.refl (T := T) (F := F) (cross q)).external
  | @internal q _ hout ih =>
    apply surviving_trans T F (q := q) _ ih
    simpa using (SurvivingConnected.refl (T := T) (F := F) (T.internal q)).internal hout

def survivingSetoid : Setoid LatticeHalfEdge where
  r := SurvivingConnected T F
  iseqv := ⟨SurvivingConnected.refl, surviving_symm T F, surviving_trans T F⟩
def survivingComponent (p : LatticeHalfEdge) : Quotient (survivingSetoid T F) := Quotient.mk _ p
def GeometricSegment := {c : Quotient (survivingSetoid T F) //
  ∃ p : F.Port, survivingComponent T F (F.global p) = c}

theorem firstReturn_trajectory_connected {p q : F.Port} {n : Nat}
    (h : FirstReturn T F p q n) (k : Nat) (hk : k ≤ n) :
    SurvivingConnected T F (F.global p) (trajectory T (F.global p) k) := by
  induction k with
  | zero => exact (SurvivingConnected.refl (F.global p)).external
  | succ k ih => exact ((ih (by omega)).internal (h.2 k (by omega))).external

theorem firstReturn_connected {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) :
    SurvivingConnected T F (F.global p) (F.global q) := by
  rw [← h.1]
  exact firstReturn_trajectory_connected T F h n (Nat.le_refl n)

/-- The two endpoints plus both half-edges of each surviving internal arc. -/
def OnTrace (p q : F.Port) (n : Nat) (r : LatticeHalfEdge) : Prop :=
  r = F.global p ∨ r = F.global q ∨ ∃ j, j < n ∧
    (r = trajectory T (F.global p) j ∨ r = T.internal (trajectory T (F.global p) j))

theorem onTrace_cross {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n)
    {r : LatticeHalfEdge} (hr : OnTrace T F p q n r) : OnTrace T F p q n (cross r) := by
  rcases hr with hr | hr | ⟨j,hj,hr | hr⟩
  · subst r
    cases n with
    | zero => exact Or.inr (Or.inl h.1)
    | succ n => exact Or.inr (Or.inr ⟨0,by omega,Or.inl rfl⟩)
  · subst r
    cases n with
    | zero => exact Or.inl (by rw [← h.1]; exact cross_involutive _)
    | succ n =>
      exact Or.inr (Or.inr ⟨n,by omega,Or.inr (by rw [← h.1,trajectory_succ]; exact cross_involutive _)⟩)
  · subst r
    cases j with
    | zero => exact Or.inl (cross_involutive _)
    | succ j =>
      exact Or.inr (Or.inr ⟨j,by omega,Or.inr (by rw [trajectory_succ]; exact cross_involutive _)⟩)
  · subst r
    by_cases he : j+1 = n
    · exact Or.inr (Or.inl (by rw [← trajectory_succ,he]; exact h.1))
    · exact Or.inr (Or.inr ⟨j+1,by omega,Or.inl (trajectory_succ T _ j).symm⟩)

theorem onTrace_internal {p q : F.Port} {n : Nat} (_h : FirstReturn T F p q n)
    {r : LatticeHalfEdge} (hr : OnTrace T F p q n r) (outside : ¬ F.Contains r.cell) :
    OnTrace T F p q n (T.internal r) := by
  rcases hr with hr | hr | ⟨j,hj,hr | hr⟩
  · exact False.elim (outside (hr ▸ p.cell.property))
  · exact False.elim (outside (hr ▸ q.cell.property))
  · subst r; exact Or.inr (Or.inr ⟨j,hj,Or.inr rfl⟩)
  · subst r; exact Or.inr (Or.inr ⟨j,hj,Or.inl (T.internal_involutive _)⟩)

/-- The entire surviving component is precisely this finite trace. -/
theorem firstReturn_trace_iff {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n)
    (r : LatticeHalfEdge) : SurvivingConnected T F (F.global p) r ↔ OnTrace T F p q n r := by
  constructor
  · intro hr
    induction hr with
    | refl => exact Or.inl rfl
    | external _ ih => exact onTrace_cross T F h ih
    | internal _ hout ih => exact onTrace_internal T F h ih hout
  · rintro (rfl | rfl | ⟨j,hj,rfl | rfl⟩)
    · exact .refl _
    · exact firstReturn_connected T F h
    · exact firstReturn_trajectory_connected T F h j (by omega)
    · exact (firstReturn_trajectory_connected T F h j (by omega)).internal (h.2 j hj)

theorem firstReturn_component_finite {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) :
    FinitePorts {r : LatticeHalfEdge // SurvivingConnected T F (F.global p) r} := by
  classical
  let trace := F.global p :: F.global q :: (List.range n).flatMap
    (fun j => [trajectory T (F.global p) j,T.internal (trajectory T (F.global p) j)])
  let xs : List {r : LatticeHalfEdge // SurvivingConnected T F (F.global p) r} := trace.filterMap (fun r =>
    if hr : SurvivingConnected T F (F.global p) r then some ⟨r,hr⟩ else none)
  refine ⟨xs, ?_⟩
  rintro ⟨r,hr⟩
  apply List.mem_filterMap.mpr
  refine ⟨r, ?_, ?_⟩
  · have ht := (firstReturn_trace_iff T F h r).mp hr
    rcases ht with rfl | rfl | ⟨j,hj,rfl | rfl⟩
    · simp [trace]
    · simp [trace]
    · simp only [trace,List.mem_cons,List.mem_flatMap,List.mem_range]
      exact Or.inr (Or.inr ⟨j,hj,by simp⟩)
    · simp only [trace,List.mem_cons,List.mem_flatMap,List.mem_range]
      exact Or.inr (Or.inr ⟨j,hj,by simp⟩)
  · simp [hr]

/-- Local geometry proves exactly two boundary ports in this surviving component. -/
theorem firstReturn_two_ports {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) (r : F.Port) :
    SurvivingConnected T F (F.global p) (F.global r) ↔ r = p ∨ r = q := by
  constructor
  · intro hr
    have hin := (firstReturn_trace_iff T F h (F.global r)).mp hr
    rcases hin with hin | hin | ⟨j,hj,hin | hin⟩
    · exact Or.inl (F.global_injective hin)
    · exact Or.inr (F.global_injective hin)
    · exact False.elim (h.2 j hj (hin ▸ r.cell.property))
    · have hc := congrArg HalfEdge.cell hin
      exact False.elim (h.2 j hj (hc ▸ r.cell.property))
  · rintro (rfl | rfl)
    · exact .refl _
    · exact firstReturn_connected T F h

noncomputable def endpoint (termination : Terminates T F) (p : F.Port) : F.Port :=
  Classical.choose (firstReturn_exists T F termination p)
theorem endpoint_segment (termination : Terminates T F) (p : F.Port) :
    Segment T F p (endpoint T F termination p) :=
  Classical.choose_spec (firstReturn_exists T F termination p)

theorem segment_endpoint_iff (termination : Terminates T F) (p q : F.Port) :
    Segment T F p q ↔ endpoint T F termination p = q := by
  obtain ⟨n,h⟩ := endpoint_segment T F termination p
  constructor
  · rintro ⟨m,k⟩; exact (firstReturn_unique T F h k).2
  · rintro rfl; exact ⟨n,h⟩
theorem endpoint_involutive (termination : Terminates T F) (p : F.Port) :
    endpoint T F termination (endpoint T F termination p) = p := by
  apply (segment_endpoint_iff T F termination _ _).mp
  obtain ⟨n,h⟩ := endpoint_segment T F termination p
  exact ⟨n,firstReturn_symm T F h⟩
theorem endpoint_ne (termination : Terminates T F) (p : F.Port) : endpoint T F termination p ≠ p := by
  obtain ⟨n,h⟩ := endpoint_segment T F termination p
  exact firstReturn_ne T F h

/-- Matching properties are derived from first-return geometry, not stored assumptions. -/
noncomputable def matching (termination : Terminates T F) : PerfectMatching F.Port :=
  ⟨endpoint T F termination, endpoint_involutive T F termination, endpoint_ne T F termination⟩

theorem surviving_ports_iff (termination : Terminates T F) (p q : F.Port) :
    SurvivingConnected T F (F.global p) (F.global q) ↔
      p = q ∨ (matching T F termination).mate p = q := by
  obtain ⟨n,h⟩ := endpoint_segment T F termination p
  simpa [eq_comm,matching] using firstReturn_two_ports T F h q

theorem empty_segment (p q : F.Port) (h : cross (F.global p) = F.global q) :
    FirstReturn T F p q 0 := ⟨h,fun k hk => by omega⟩
theorem empty_segment_endpoint (termination : Terminates T F) (p q : F.Port)
    (h : cross (F.global p) = F.global q) : (matching T F termination).mate p = q :=
  (segment_endpoint_iff T F termination p q).mp ⟨0,empty_segment T F p q h⟩

end SegmentExtraction
end TurmiteLean
