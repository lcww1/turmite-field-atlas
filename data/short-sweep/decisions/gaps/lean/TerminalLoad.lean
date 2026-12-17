import TurmiteLean.Parity.OverflowGrowth

namespace TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

/-!
Quadratic gap time from terminal raw traffic. No return clock, reflection or
freshness hypotheses enter the estimates below. The finite cap is a premise.
-/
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

private theorem row_le (t : List Event) : (net row t).natAbs ≤ rowReads t := by
  induction t with
  | nil => simp [net,rowReads]
  | cons e es ih =>
    simp only [rowReads,List.countP_cons,net,List.map_cons,List.sum_cons] at *
    by_cases h : axisKey e = row
    · have small : (directionSign e.2).natAbs = 1 := by cases e.2 <;> rfl
      simp [h] at *; omega
    · simp [h] at *; omega

def wrongWay (t : List Event) (k : LineKey) : Bool := decide (orient k (net k t) < 0)

def terminalOut (ks : List LineKey) (t : List Event) :=
  (ks.map fun k => (-(orient k (net k t))).toNat).sum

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

def load (L : List Cell) (t : List Event) :=
  eastZero t + rowReads t + terminalOut (otherLines (footprintLines L)) t


/-- Twice the central and outward charge, paying the larger of the two directions
on row −1. Keeping the factor two avoids a parity argument. -/
def twiceLoad (L : List Cell) (t : List Event) :=
  centralCount t + (net row t).natAbs + 2*terminalOut (otherLines (footprintLines L)) t

theorem twice_le (L : List Cell) (t : List Event) : twiceLoad L t ≤ 2*load L t := by
  have h := row_le t
  unfold twiceLoad centralCount load
  omega

theorem variation_by_load (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    variation (trace σ a n) ≤ L.length + twiceLoad L (trace σ a n) := by
  have cover := trace_stays σ a n L inside
  have lhs := coverage L _ cover
  have rhs := split_abs (footprintLines L) (trace σ a n) (distinct_keys _)
  have radius := radius_loss σ a n L cover
  have eq := distance_net σ a n L cover
  dsimp only [twiceLoad] at *
  omega

private def dist1 (x z : Int) : Int := if x < z then z-x else x-z
private def sumDist (K : List Int) (x : Int) := (K.map (dist1 x)).sum
def manhattan (u v : Cell) := ((u.1-v.1).natAbs + (u.2-v.2).natAbs : Nat)

/-- The list L need only cover the departures. The new arrival may lie outside. -/
theorem travel (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    manhattan (W σ (a+n)).cell (W σ a).cell ≤ L.length := by
  let f (j : Nat) := (manhattan (W σ (a+j)).cell (W σ a).cell : Int)
  have step (i : Nat) (_hi : i < n) : (f (i+1)-f i).natAbs ≤ 1 := by
    change ((manhattan (W σ (a+(i+1))).cell _ : Int) - _).natAbs ≤ 1
    have move : (W σ (a+(i+1))).cell =
        neighbour (W σ (a+i)).cell (exitSide (W σ (a+i))) := by
      rw [← Nat.add_assoc]; rfl
    rw [move]
    cases exitSide (W σ (a+i)) <;> simp only [f,neighbour,manhattan] <;> omega
  have val := coordinate_travel f n (L.map fun c => (manhattan c (W σ a).cell : Int))
    step (fun j hj => List.mem_map.mpr ⟨_,inside j hj,rfl⟩)
  simp [f,manhattan] at val ⊢
  omega

-- Adapt the private line-travel argument in PairedDepartureBudget.lean.
-- The shared displacement budget across the axes saves one factor of m².
private theorem dist_change (K : List Int) (x y : Int) :
    sumDist K x - sumDist K y ≤ ((K.length * (x-y).natAbs : Nat) : Int) := by
  induction K with
  | nil => simp [sumDist]
  | cons z zs ih =>
    have single : dist1 x z - dist1 y z ≤ (x-y).natAbs := by
      unfold dist1; split <;> split <;> omega
    simp only [sumDist,List.map_cons,List.sum_cons,List.length_cons,Nat.add_mul,Nat.one_mul,
      Int.natCast_add] at *
    omega

theorem endpoint (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    potential L (W σ (a+n)).cell - potential L (W σ a).cell ≤ (span L * L.length : Nat) := by
  let x := (W σ (a+n)).cell
  let y := (W σ a).cell
  have sum := Nat.mul_le_mul_left (span L) (travel σ a n L inside)
  change span L * ((x.1-y.1).natAbs+(x.2-y.2).natAbs) ≤ _ at sum
  rw [Nat.mul_add] at sum
  have dx := Nat.mul_le_mul_right (x.1-y.1).natAbs
    (show (columns L).length ≤ span L from Nat.le_max_left _ _)
  have dy := Nat.mul_le_mul_right (x.2-y.2).natAbs
    (show (rows L).length ≤ span L from Nat.le_max_right _ _)
  have cx := dist_change (columns L) x.1 y.1
  have cy := dist_change (rows L) x.2 y.2
  change sumDist (columns L) x.1 + sumDist (rows L) x.2 -
         (sumDist (columns L) y.1 + sumDist (rows L) y.2) ≤ _
  omega

/-- X+V+Y costs are linear in m as a sufficient *hypothesis*, not an assumption
about all blank walks baked into the definition. The result applies to any interval. -/
theorem duration (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L) :
    n ≤ span L * (2*L.length + twiceLoad L (trace σ a n)) := by
  have eq := line_budget σ a n L inside
  have ep := endpoint σ a n L inside
  have var := variation_by_load σ a n L inside
  have rhs : n ≤ span L * (L.length + variation (trace σ a n)) := by
    rw [Nat.mul_add]
    omega
  exact Nat.le_trans rhs (Nat.mul_le_mul_left _ (by omega))

theorem quadratic (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L)
    (cap : twiceLoad L (trace σ a n) ≤ 2*L.length) :
    n ≤ 4*L.length^2 := by
  have b : 2*L.length + twiceLoad L (trace σ a n) ≤ 4*L.length := by omega
  have v := Nat.le_trans (duration σ a n L inside) (Nat.mul_le_mul (span_le_area L) b)
  rw [← Nat.mul_assoc, Nat.mul_comm L.length 4, Nat.mul_assoc, ← Nat.pow_two] at v
  exact v

private theorem signs (ks : List LineKey) (t : List Event) :
    signedNet (ks.filter (wrongWay t)) t = -(terminalOut ks t : Int) := by
  induction ks with
  | nil => simp [terminalOut,signedNet]
  | cons k ks ih =>
    have h : wrongWay t k = true ↔ orient k (net k t) < 0 := by simp [wrongWay]
    simp only [signedNet,List.filter_cons,terminalOut,List.map_cons,List.sum_cons] at ih ⊢
    split
    · next g => have := h.mp g; simp only [List.map_cons,List.sum_cons]; omega
    · next g => have := mt h.mpr g; omega

-- Reuse the signed grouping argument of OverflowDistance.lean on a fixed
-- subset of the lines selected by their FINAL scores.
private theorem on_lines (ks : List LineKey) (nd : ks.Nodup) (e : Event) (t : List Event) :
    signedNet ks (e::t) = (if axisKey e ∈ ks then orient (axisKey e) (directionSign e.2) else 0)
      + signedNet ks t := by
  have point (k : LineKey) : orient k (net k (e::t)) =
      if axisKey e = k then orient (axisKey e) (directionSign e.2) + orient k (net k t)
      else orient k (net k t) := by
    by_cases eq : axisKey e = k
    · subst k
      simp [net,orient]
      split <;> omega
    · simp [net,eq]
  unfold signedNet
  simp only [point]
  have charge := split_charge ks (fun k => orient k (net k t)) (axisKey e)
    (orient (axisKey e) (directionSign e.2)) nd
  by_cases h : axisKey e ∈ ks <;> simp only [h,ite_true,ite_false] at charge ⊢ <;> exact charge

private theorem one_per (ks : List LineKey) (nd : ks.Nodup) (nr : row ∉ ks) (t : List Event) :
    (eastZero t : Int) + rowReads t - signedNet ks t ≤ (t.length : Int) := by
  induction t with
  | nil =>
    have h : signedNet ks [] = 0 := by
      induction ks with
      | nil => rfl
      | cons k ks ih =>
        obtain ⟨_,no⟩ := List.nodup_cons.mp nd
        have prev := ih no (fun g => nr (by simp [g]))
        simp [signedNet] at prev
        simp only [signedNet,List.map_cons,List.sum_cons,prev]
        simp [net,orient]
    simp [h,eastZero,rowReads]
  | cons e t ih =>
    have price :
        (if e.1.1 == 0 && e.2 == Side.east then (1:Int) else 0) +
          (if axisKey e == row then (1:Int) else 0) -
          (if axisKey e ∈ ks then orient (axisKey e) (directionSign e.2) else 0) ≤ 1 := by
      by_cases q : axisKey e = row
      · obtain ⟨x,d⟩ := e
        simp [q,nr]
        cases d <;> simp [axisKey,row] at q ⊢
      · by_cases z : (e.1.1 == 0 && e.2 == Side.east) = true
        · obtain ⟨x,d⟩ := e
          simp at z
          simp [z.2,z.1,axisKey,row,orient,toward,directionSign]
          split <;> omega
        · have h : (orient (axisKey e) (directionSign e.2)).natAbs = 1 := by
            unfold orient
            cases e.2 <;> split <;> rfl
          simp only [z,Bool.false_eq_true,ite_false,beq_iff_eq,q]
          split <;> omega
    rw [on_lines ks nd]
    simp only [eastZero,rowReads,List.countP_cons,List.length_cons] at ih ⊢
    by_cases u : (e.1.1 == 0 && e.2 == Side.east) = true <;>
      by_cases v : (axisKey e == row) = true <;>
      simp only [u,v,Bool.false_eq_true,ite_false,ite_true] at price ⊢ <;> omega

/-- This cap is automatic for a short interval, including the empty case. -/
theorem load_le_steps (L : List Cell) (t : List Event) : load L t ≤ t.length := by
  let K := otherLines (footprintLines L)
  have nd : K.Nodup := (distinct_keys _).filter _
  have nr : row ∉ K := by simp [K,otherLines]
  have z := one_per (K.filter (wrongWay t)) (nd.filter _)
    (fun h => nr (List.mem_filter.mp h).1) t
  rw [signs] at z
  change eastZero t + rowReads t + terminalOut K t ≤ t.length
  omega

theorem gap (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L)
    (cap : n > L.length → twiceLoad L (trace σ a n) ≤ 2*L.length) :
    n ≤ 4*L.length^2 := by
  apply quadratic σ a n L inside
  by_cases h : n > L.length
  · exact cap h
  · have x := load_le_steps L (trace σ a n)
    have y := twice_le L (trace σ a n)
    rw [trace_length] at x
    omega

/-- The actual line corrections yield a tighter computable upper bound. -/
theorem terminal_bound (start : SymbolField) (S : List Cell) (ks : List LineKey)
    (t : List Event) :
    terminalOut ks t ≤ 2*excess start S ks t + tailAbs start S ks t +
      2*heldNegative start S ks t := by
  induction ks with
  | nil => simp [terminalOut,excess,tailAbs,heldNegative]
  | cons k ks ih =>
    have line : (-(orient k (net k t))).toNat ≤
        2*(outward k (book start S k t) - inward k (book start S k t)) +
        (residualSign start S k t).natAbs + 2*(-balance start S k t).toNat := by
      dsimp only [orient,inward,outward,residualSign,balance]
      split <;> omega
    simp only [terminalOut,excess,tailAbs,heldNegative,List.map_cons,List.sum_cons] at ih ⊢
    omega

private theorem no_start (start : SymbolField) (S : List Cell) (ks : List LineKey) :
    tailSum start S ks [] = 0 := by
  induction ks with
  | nil => rfl
  | cons k ks ih =>
    have z : completedLine start S k [] = 0 := by
      unfold completedLine
      induction S.filter (fun c => siteLine c == k) with
      | nil => rfl
      | cons c cs ih =>
        have e : completed (start c) (exits c []) = 0 := by unfold completed; split <;> rfl
        simp [e,ih]
    simp only [tailSum,List.map_cons,List.sum_cons] at ih ⊢
    rw [ih]
    simp [residualSign,orient,net,z]

/-- Charge only the lines with net outward drift, then erase their endpoints.
This unconditional inequality shows how the new target relates to the old O. -/
theorem terminal_by_outside (σ : SymbolField) (a n : Nat) (S : List Cell)
    (nd : S.Nodup) (cover : ∀ e ∈ trace σ a n, e.1 ∈ S)
    (ks : List LineKey) (keys : ks.Nodup) :
    4*terminalOut ks (trace σ a n) ≤ 8*outside (W σ a).symbols S ks (trace σ a n) + 9*S.length := by
  let start := (W σ a).symbols
  let t := trace σ a n
  let K := ks.filter (wrongWay t)
  have knd : K.Nodup := keys.filter _
  have eq := signed_balance start S K t
  have bound := held_bound start S K t
  have tc := tail_change σ a n S nd cover K knd [] t rfl S cover
  dsimp only [List.nil_append] at tc
  rw [no_start] at tc
  have z : signedNet K t = -(terminalOut ks t : Int) := signs ks t
  have size : 8*space S K ≤ S.length := by
    have q (keys : List LineKey) : 8*space S keys ≤ (keys.map (capacity S)).sum := by
      induction keys with
      | nil => simp [space]
      | cons k ks ih =>
        simp only [space,tolerance,List.map_cons,List.sum_cons] at ih ⊢
        omega
    exact Nat.le_trans (q K) (capacity_total S K knd)
  have sub : outside start S K t ≤ outside start S ks t :=
    reduced (fun k => outward k (book start S k t)) ks (wrongWay t)
  rw [z] at eq
  change (tailSum start S K t - 0).natAbs ≤ 2*S.length at tc
  change 4*terminalOut ks t ≤ 8*outside start S ks t + 9*S.length
  omega

/-- The terminal test can be weakened to allow more charge on a narrow
footprint. This form does not ask for a uniform linear charge in area. -/
theorem weighted (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L)
    (cap : n > L.length → span L * twiceLoad L (trace σ a n) ≤ 2*L.length^2) :
    n ≤ 4*L.length^2 := by
  by_cases h : n > L.length
  · have c := cap h
    have b := duration σ a n L inside
    have d := Nat.mul_le_mul_right L.length (span_le_area L)
    rw [Nat.mul_add, ← Nat.mul_assoc,Nat.mul_comm (span L) 2,Nat.mul_assoc] at b
    simp only [Nat.pow_two] at *
    omega
  · exact gap σ a n L inside (fun hyp => (h hyp).elim)

/-- An alternate route through the original clipped outward count O.
The one linear premise here implies a duration estimate, even if
the sharper unchanged gate and sign estimates are unavailable. -/
theorem central_and_outside (σ : SymbolField) (a n : Nat) (L : List Cell)
    (inside : ∀ j < n, (W σ (a+j)).cell ∈ L)
    (cap : n > L.length →
      let t := trace σ a n
      eastZero t + rowReads t + 2*outside (W σ a).symbols (touched t)
        (otherLines (footprintLines L)) t ≤ L.length) :
    2*n ≤ 17*L.length^2 := by
  by_cases big : n > L.length
  · let t := trace σ a n
    let S := touched t
    have nd : S.Nodup := distinct_keys _
    have sub : S ⊆ L := by
      intro c hc
      obtain ⟨e,he,rfl⟩ := List.mem_map.mp (List.mem_eraseDups.mp hc)
      exact trace_stays σ a n L inside _ he
    have len := List.Nodup.length_le_of_subset nd sub
    have keys : (footprintLines L).Nodup := distinct_keys _
    have ty := terminal_by_outside σ a n S nd (touched_mem _) _ (keys.filter (fun k => !(k == row)))
    have lim : eastZero t + rowReads t + 2*outside (W σ a).symbols S
        (otherLines (footprintLines L)) t ≤ L.length := cap big
    have fee : 2*twiceLoad L t ≤ 13*L.length := by
      have c := twice_le L t
      change 4*terminalOut (otherLines (footprintLines L)) t ≤
        8*outside (W σ a).symbols S (otherLines (footprintLines L)) t + 9*S.length at ty
      unfold load at c
      omega
    have gain : 2*(2*L.length+twiceLoad L t) ≤ 17*L.length := by omega
    have step := Nat.mul_le_mul (span_le_area L) gain
    rw [← Nat.mul_assoc,Nat.mul_comm (span L) 2,Nat.mul_assoc,
      ← Nat.mul_assoc L.length 17,Nat.mul_comm L.length 17,Nat.mul_assoc,← Nat.pow_two] at step
    exact Nat.le_trans (Nat.mul_le_mul_left 2 (duration σ a n L inside)) step
  · have h := gap σ a n L inside (fun q => (big q).elim)
    omega

end TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

