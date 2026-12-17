import TerminalLoad

/-!
From terminal counts to a bound on the physical clock.
The sum in the premise only charges intervals longer than their opening area.
Proof arguments follow the potential method of PairedDepartureBudget.
-/
namespace TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

private theorem perm_sum {a b : List Nat} (h : List.Perm a b) : a.sum = b.sum := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap => simp only [List.sum_cons]; omega
  | trans _ _ ih ik => exact ih.trans ik

private theorem reduced (f : LineKey → Nat) (K : List LineKey) (pred : LineKey → Bool) :
    ((K.filter pred).map f).sum ≤ (K.map f).sum := by
  induction K with
  | nil => simp
  | cons k ks ih =>
    simp only [List.filter_cons,List.map_cons,List.sum_cons]
    split <;> (try simp only [List.map_cons,List.sum_cons]) <;> omega

private theorem coverage (L : List Cell) (t : List Event) (h : ∀ e ∈ t, e.1 ∈ L) :
    variation t ≤ ((footprintLines L).map fun k => (net k t).natAbs).sum := by
  let A := (t.map axisKey).eraseDups
  let B := footprintLines L
  have sub : A ⊆ B := by
    intro k hk
    obtain ⟨e,he,rfl⟩ := List.mem_map.mp (List.mem_eraseDups.mp hk)
    exact line_mem L e (h e he)
  have nd : B.Nodup := distinct_keys _
  have hp : A.Perm (B.filter A.contains) := by
    apply (List.perm_ext_iff_of_nodup (distinct_keys _) (nd.filter _)).mpr
    intro k
    rw [List.mem_filter,List.contains_iff_mem]
    exact ⟨fun h => ⟨sub h,h⟩,fun h => h.2⟩
  exact Nat.le_trans (Nat.le_of_eq (perm_sum (hp.map (fun k => (net k t).natAbs))))
    (reduced _ B A.contains)

private theorem split_abs (ks : List LineKey) (t : List Event) (nd : ks.Nodup) :
    ((ks.map fun k => (net k t).natAbs).sum : Int) ≤
      signedNet (otherLines ks) t + 2*terminalOut (otherLines ks) t + (net row t).natAbs := by
  have exactOther (K : List LineKey) (nr : row ∉ K) :
      ((K.map fun k => (net k t).natAbs).sum : Int) =
      signedNet (otherLines K) t + 2*terminalOut (otherLines K) t := by
    induction K with
    | nil => simp [signedNet,terminalOut,otherLines]
    | cons k rest ih =>
      have ne : k ≠ row := fun h => nr (by simp [h])
      have prev := ih (fun h => nr (by simp [h]))
      have abs : (orient k (net k t)).natAbs = (net k t).natAbs := by
        unfold orient; split <;> omega
      simp [otherLines,ne,signedNet,terminalOut] at prev ⊢
      omega
  induction ks with
  | nil => simp [signedNet,terminalOut,otherLines]
  | cons k ks ih =>
    obtain ⟨sep,nd'⟩ := List.nodup_cons.mp nd
    by_cases q : k = row
    · subst k
      have prev := exactOther ks sep
      simp [otherLines,signedNet,terminalOut] at prev ⊢
      omega
    · have prev := ih nd'
      have abs : (orient k (net k t)).natAbs = (net k t).natAbs := by
        unfold orient; split <;> omega
      simp [otherLines,q,signedNet,terminalOut] at prev ⊢
      omega


theorem variation_by_drop (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    (variation (trace σ a n) : Int) ≤
      radius (W σ a).cell - radius (W σ (a+n)).cell + twiceLoad L (trace σ a n) := by
  have cover := trace_stays σ a n L inside
  have lhs := coverage L _ cover
  have rhs := split_abs (footprintLines L) (trace σ a n) (distinct_keys _)
  have eq := distance_net σ a n L cover
  dsimp only [twiceLoad] at *
  omega

private theorem moves (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    ((W σ (a+n)).cell.1 - (W σ a).cell.1).natAbs ≤ span L ∧
    ((W σ (a+n)).cell.2 - (W σ a).cell.2).natAbs ≤ span L := by
  let path := fun k => (W σ (a+k)).cell
  have step (k : Nat) : ((path (k+1)).1 - (path k).1).natAbs ≤ 1 ∧
      ((path (k+1)).2 - (path k).2).natAbs ≤ 1 := by
    have move : path (k+1) = neighbour (path k) (exitSide (W σ (a+k))) := by
      dsimp only [path]; rw [← Nat.add_assoc]; rfl
    rw [move]; cases exitSide (W σ (a+k)) <;> simp [neighbour] <;> omega
  have X := coordinate_travel (fun k => (path k).1) n (columns L) (fun i _ => (step i).1)
    (fun i hi => List.mem_eraseDups.mpr (List.mem_map.mpr ⟨path i,inside i hi,rfl⟩))
  have Y := coordinate_travel (fun k => (path k).2) n (rows L) (fun i _ => (step i).2)
    (fun i hi => List.mem_eraseDups.mpr (List.mem_map.mpr ⟨path i,inside i hi,rfl⟩))
  exact ⟨Nat.le_trans X (Nat.le_max_left _ _), Nat.le_trans Y (Nat.le_max_right _ _)⟩

private def cd (x z : Int) : Int := if x < z then z-x else x-z
private def sumCD (K : List Int) (x : Int) := (K.map (cd x)).sum

private theorem change_coord (K : List Int) (x y : Int) :
    sumCD K x - sumCD K y ≤ ((K.length * (x-y).natAbs : Nat) : Int) := by
  induction K with
  | nil => simp [sumCD]
  | cons z zs ih =>
    have single : cd x z - cd y z ≤ (x-y).natAbs := by
      unfold cd; split <;> split <;> omega
    simp only [sumCD,List.map_cons,List.sum_cons,List.length_cons,Nat.add_mul,Nat.one_mul,
      Int.natCast_add] at *
    omega

private theorem endpoint_span (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    potential L (W σ (a+n)).cell - potential L (W σ a).cell ≤ (2*(span L)^2 : Nat) := by
  let x := (W σ (a+n)).cell
  let y := (W σ a).cell
  have h := moves σ a n L inside
  have dx := Nat.mul_le_mul (show (columns L).length ≤ span L from Nat.le_max_left _ _) h.1
  have dy := Nat.mul_le_mul (show (rows L).length ≤ span L from Nat.le_max_right _ _) h.2
  have cx := change_coord (columns L) x.1 y.1
  have cy := change_coord (rows L) x.2 y.2
  change sumCD (columns L) x.1 + sumCD (rows L) x.2 -
         (sumCD (columns L) y.1 + sumCD (rows L) y.2) ≤ _
  simp only [Nat.pow_two,x,y] at *
  omega

/-- Charge exactly w(4w+2H) using distinct occupied coordinate levels. -/
theorem span_charge (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    n ≤ span L * (4*span L + twiceLoad L (trace σ a n)) := by
  have cover := trace_stays σ a n L inside
  have projection := moves σ a n L inside
  have dist : radius (W σ a).cell - radius (W σ (a+n)).cell ≤ (2*span L : Nat) := by
    unfold radius
    omega
  have var := variation_by_drop σ a n L inside
  have q : variation (trace σ a n) ≤ (2*span L + twiceLoad L (trace σ a n)) := by omega
  have eq := line_budget σ a n L inside
  have ep := endpoint_span σ a n L inside
  have rhs : n ≤ span L * (2*span L + variation (trace σ a n)) := by
    rw [Nat.mul_add,← Nat.mul_assoc,Nat.mul_comm (span L) 2,Nat.mul_assoc,← Nat.pow_two]
    omega
  exact Nat.le_trans rhs (Nat.mul_le_mul_left _ (by omega))


/-- Another sufficient test via compactness and terminal traffic, independent
of the amortised bound below. -/
theorem compact_gap (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L)
    (width : (span L)^2 ≤ 2*L.length)
    (traffic : twiceLoad L (trace σ a n) ≤ 2*L.length) :
    n^2 ≤ 32*L.length^3 := by
  have hd : n ≤ span L * (4*L.length) :=
    Nat.le_trans (duration σ a n L inside) (Nat.mul_le_mul_left _ (by omega))
  rw [Nat.pow_two] at width
  calc
    _ ≤ (span L * (4*L.length))*(span L * (4*L.length)) := by
      rw [Nat.pow_two]; exact Nat.mul_le_mul hd hd
    _ = (span L*span L)*(4*4*L.length*L.length) := by ac_rfl
    _ ≤ (2*L.length)*(4*4*L.length*L.length) := Nat.mul_le_mul_right _ width
    _ = 32*L.length^3 := by
      rw [show (32:Nat) = 2*(4*4) by decide, Nat.pow_succ,Nat.pow_two]
      ac_rfl

def longFee (σ : SymbolField) (a n : Nat) (L : List Cell) :=
  if n > L.length then span L * (4*span L + twiceLoad L (trace σ a n)) else 0

def feeSum (σ : SymbolField) (clock wait : Nat → Nat) (foot : Nat → List Cell) (M : Nat) :=
  ((List.range M).map fun i => longFee σ (clock i+1) (wait i) (foot i)).sum

/-- For the discovery application, block i starts at clock i (the value
of the function clock at index i), then has wait i old departures on i+1 sites. The last record is at
the next discovery departure. The theorem applies to any such decomposition.
List cardinalities and containment are explicit premises. -/
theorem amortised (σ : SymbolField) (clock wait : Nat → Nat)
    (foot : Nat → List Cell) (M : Nat)
    (start : clock 0 = 0)
    (spacing : ∀ i < M, clock (i+1) = clock i+1+wait i)
    (area : ∀ i < M, (foot i).length = i+1)
    (inside : ∀ i < M, ∀ j < wait i, (W σ (clock i+1+j)).cell ∈ foot i) :
    2*clock M ≤ M^2 + 3*M + 2*feeSum σ clock wait foot M := by
  induction M with
  | zero => simp [start,feeSum]
  | succ M ih =>
    have step := ih (fun i h => spacing i (by omega)) (fun i h => area i (by omega))
      (fun i h => inside i (by omega))
    have hm : M < M.succ := Nat.lt_succ_self _
    have bound : wait M ≤ M+1+longFee σ (clock M+1) (wait M) (foot M) := by
      unfold longFee
      split
      · have c := span_charge σ _ _ _ (inside M hm)
        omega
      · have e := area M hm
        omega
    rw [spacing M hm]
    simp only [feeSum,List.range_succ,List.map_append,List.map_cons,List.map_nil,
      List.sum_append,List.sum_cons,List.sum_nil,Nat.add_zero,Nat.pow_two,Nat.succ_mul,
      Nat.mul_succ] at step ⊢
    omega

/-- A single prefix-level hypothesis suffices. It allows large individual gaps. -/
theorem quadratic_clock (σ : SymbolField) (clock wait : Nat → Nat)
    (foot : Nat → List Cell) (M : Nat)
    (start : clock 0 = 0)
    (spacing : ∀ i < M, clock (i+1) = clock i+1+wait i)
    (area : ∀ i < M, (foot i).length = i+1)
    (inside : ∀ i < M, ∀ j < wait i, (W σ (clock i+1+j)).cell ∈ foot i)
    (budget : feeSum σ clock wait foot M ≤ 2*M^2) :
    clock M ≤ 4*M^2 := by
  have h := amortised σ clock wait foot M start spacing area inside
  have le : M ≤ M^2 := by
    cases M with
    | zero => simp
    | succ k => simp only [Nat.pow_two,Nat.succ_mul]; omega
  omega

end TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

