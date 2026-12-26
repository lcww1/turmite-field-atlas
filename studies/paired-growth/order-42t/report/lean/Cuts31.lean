import Eight31

/- Separate entry and return tests. Supply one disjoint leg per required
   visit, with a per-pose bound on total departures over the supplied legs.
   The cut may contain many poses. There is no max-flow assumption. -/
namespace Cuts31
variable {α : Type} [DecidableEq α] {edge : α → α → Prop}

inductive Walk (edge : α → α → Prop) : α → List α → α → Prop where
  | done (x : α) : Walk edge x [] x
  | next {x y z : α} {xs : List α} (arc : edge x y) (rest : Walk edge y xs z) :
      Walk edge x (x::xs) z

def budget (cut : List α) (b : α → Nat) := (cut.map b).sum
def spent (cut xs : List α) := budget cut (fun p => xs.count p)

omit [DecidableEq α] in
theorem monotone {cut : List α} {a b : α → Nat} (le : ∀ z ∈ cut, a z ≤ b z) :
    budget cut a ≤ budget cut b := by
  induction cut with
  | nil => simp [budget]
  | cons z zs ih =>
    have h := ih (fun u hu => le u (List.mem_cons_of_mem _ hu))
    simpa only [budget,List.map_cons,List.sum_cons] using Nat.add_le_add (le z (by simp)) h

theorem toll {cut xs : List α} {p : α} (v : p ∈ cut) (h : p ∈ xs) :
    1 ≤ spent cut xs := by
  induction cut with
  | nil => simp at v
  | cons z zs ih =>
    simp only [spent,budget,List.map_cons,List.sum_cons]
    rcases List.mem_cons.mp v with e|t
    · subst z
      have one : 0 < xs.count p := List.count_pos_iff.mpr h
      omega
    · specialize ih t
      unfold spent budget at ih
      omega

theorem add (cut xs ys : List α) : spent cut (xs ++ ys) = spent cut xs + spent cut ys := by
  induction cut with
  | nil => simp [spent,budget]
  | cons z zs ih =>
    simp only [spent,budget,List.map_cons,List.sum_cons,List.count_append] at *
    omega

/-- An upper bound on the number of traversals, including departure
    from the source and excluding the final arrival. -/
theorem necessary {cut : List α} {u v : α} {legs : List (List α)} {credit : α → Nat}
    (separates : ∀ xs, Walk edge u xs v → ∃ p ∈ cut, p ∈ xs)
    (paths : ∀ xs ∈ legs, Walk edge u xs v)
    (available : ∀ z ∈ cut, legs.flatten.count z ≤ credit z) :
    legs.length ≤ budget cut credit := by
  refine Nat.le_trans (m:=spent cut legs.flatten) ?_ (monotone available)
  clear available
  induction legs with
  | nil => exact Nat.zero_le _
  | cons xs ls ih =>
    obtain ⟨p,h,k⟩ := separates xs (paths xs (by simp))
    have one := toll h k
    have prev := ih (fun ys m => paths ys (List.mem_cons_of_mem _ m))
    rw [List.length_cons,List.flatten_cons,add]
    omega

/-- The target is about to switch on pass n. It requires n entries
    but only n-1 completed returns. The current departure is not charged. -/
theorem reject {cut : List α} {u v : α} {legs : List (List α)} {credit : α → Nat}
    {n : Nat} {isReturn : Bool}
    (separates : ∀ xs, Walk edge u xs v → ∃ p ∈ cut, p ∈ xs)
    (paths : ∀ xs ∈ legs, Walk edge u xs v)
    (available : ∀ z ∈ cut, legs.flatten.count z ≤ credit z)
    (needed : n - isReturn.toNat ≤ legs.length)
    (small : budget cut credit < n - isReturn.toNat) : False :=
  Nat.not_lt_of_ge (Nat.le_trans needed (necessary separates paths available)) small

#print axioms reject
end Cuts31
