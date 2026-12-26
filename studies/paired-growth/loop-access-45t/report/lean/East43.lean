import EastData43
/- Two integer functions on vertices give two lower bounds. Attaining both
   forces each selected label to have the same crossing level in both. -/
namespace East43
set_option maxRecDepth 16000
set_option maxHeartbeats 12000000

def left (x : Nat) := (x >>> 4) &&& 15
def right (x : Nat) := x &&& 15
def second (j : Nat) := (back >>> (4*j)) &&& 15
def first (j : Nat) := max ((front >>> (4*j)) &&& 15) (second j)
def levels : List Nat := [1,2,3,4,5,6,7,8,9,10,11,12]
def allowed (k : Nat) := groups[k-1]?.getD []
def out (s : List Nat) (e : Row) :=
  if e.2.1 ∈ s then e.2.2.2 else e.2.2.1
inductive Reach (s : List Nat) : Nat → Prop where
  | start : Reach s home
  | step (e : Row) : e ∈ graph → Reach s e.1 → Reach s (out s e)

def test (D cost : Nat → Nat) (e : Row) : Bool :=
  let (x,j,y,z) := e
  decide (D y ≤ D x) && decide (D z ≤ D x + 1) &&
    (decide (D z ≤ D x) || ((cost j == D z) &&
      (!(first j == second j) || (allowed (D z)).contains j)))

theorem frontOK : graph.all (test left first) = true := by decide +kernel
theorem backOK : graph.all (test right second) = true := by decide +kernel

def Has (s : List Nat) (cost : Nat → Nat) (k : Nat) : Prop :=
  ∃ j ∈ s, cost j = k ∧ (first j = second j → j ∈ allowed k)

theorem cover {D cost : Nat → Nat} (h : D home = 0) (check : graph.all (test D cost) = true)
    {s : List Nat} {v : Nat} (r : Reach s v) (k : Nat) (pos : 0 < k)
    (le : k ≤ D v) : Has s cost k := by
  induction r with
  | start => omega
  | step e mem _ ih =>
    rcases e with ⟨x,j,y,z⟩
    have ok := List.all_eq_true.mp check _ mem
    simp only [test,Bool.and_eq_true,Bool.or_eq_true,decide_eq_true_eq,beq_iff_eq,
      Bool.not_eq_true',beq_eq_false_iff_ne,List.contains_iff_mem] at ok
    change k ≤ D (if j ∈ s then z else y) at le
    change k ≤ D x → _ at ih
    by_cases done : k ≤ D x
    · exact ih done
    split at le
    next picked =>
      rcases ok.2 with small | ⟨price,matchLevel⟩
      · omega
      have eq : k = D z := by omega
      subst k
      exact ⟨j,picked,price,fun u => matchLevel.resolve_left (fun nope => nope u)⟩
    next => omega

theorem covers {D cost : Nat → Nat} (start : D home = 0) (finish : D goal = 12)
    (testOK : graph.all (test D cost) = true) {s : List Nat} (r : Reach s goal) :
    ∀ k ∈ levels, Has s cost k := by
  intro k mem
  have bounds : levels.all (fun i => decide (0 < i ∧ i ≤ 12)) = true := by decide
  have h := of_decide_eq_true (List.all_eq_true.mp bounds _ mem)
  exact cover start testOK r k h.1 (finish.symm ▸ h.2)

theorem every {s : List Nat} {cost : Nat → Nat} (h : ∀ k ∈ levels, Has s cost k) :
    levels ⊆ s.map cost := by
  intro k m
  obtain ⟨j,jm,u,_⟩ := h k m
  exact List.mem_map.mpr ⟨j,jm,u⟩

theorem minimum {s : List Nat} (r : Reach s goal) : 12 ≤ s.length := by
  have nodup : levels.Nodup := by decide
  have lb := nodup.length_le_of_subset (every (covers rfl rfl frontOK r))
  rw [List.length_map] at lb
  exact lb

private theorem permute {a b : List Nat} (nd : a.Nodup) (sub : a ⊆ b)
    (len : b.length ≤ a.length) : a.Perm b := by
  induction a generalizing b with
  | nil =>
    have e : b = [] := List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero len)
    exact e ▸ List.Perm.nil
  | cons x xs ih =>
    obtain ⟨out,tail⟩ := List.nodup_cons.mp nd
    have mem : x ∈ b := sub (by simp)
    have rest : xs ⊆ b.erase x := by
      intro y h
      have ne : y ≠ x := by rintro rfl; exact out h
      exact (List.mem_erase_of_ne ne).mpr (sub (List.mem_cons_of_mem _ h))
    have atMost : (b.erase x).length ≤ xs.length := by
      rw [List.length_erase_of_mem mem]
      simp only [List.length_cons] at len
      omega
    exact (List.Perm.cons x (ih tail rest atMost)).trans (List.perm_cons_erase mem).symm

private theorem sumSame {a b : List Nat} (p : a.Perm b) : a.sum = b.sum := by
  induction p with
  | nil => rfl
  | cons _ _ ih => simp only [List.sum_cons,ih]
  | swap => simp only [List.sum_cons]; omega
  | trans _ _ h g => exact h.trans g

private theorem compareSums (s : List Nat) :
    (s.map second).sum ≤ (s.map first).sum ∧
    ((s.map first).sum = (s.map second).sum → ∀ j ∈ s, first j = second j) := by
  induction s with
  | nil => simp
  | cons j s ih =>
    have h : second j ≤ first j := Nat.le_max_right _ _
    simp only [List.map_cons,List.sum_cons,List.mem_cons]
    constructor
    · omega
    intro e t m
    rcases m with rfl|m
    · omega
    · exact ih.2 (by omega) _ m

theorem required {s : List Nat} (r : Reach s goal) (b : s.length ≤ 12) :
    ∀ k ∈ levels, ∃ j ∈ s, first j = k ∧ j ∈ allowed k := by
  have l := covers rfl rfl frontOK r
  have h := covers rfl rfl backOK r
  have nd : levels.Nodup := by decide
  have e := (sumSame (permute nd (every l) (by rw [List.length_map]; exact b))).symm.trans
    (sumSame (permute nd (every h) (by rw [List.length_map]; exact b)))
  intro k m
  obtain ⟨j,p,c,f⟩ := l k m
  exact ⟨j,p,c,f ((compareSums s).2 e j p)⟩

def follows (s : List Nat) (x : Nat) : List Nat → Bool
  | [] => x == goal
  | i::is => match graph[i]? with
    | none => false
    | some e => (e.1 == x) && follows s (out s e) is

theorem path {s : List Nat} (xs : List Nat) {x : Nat} (r : Reach s x)
    (ok : follows s x xs = true) : Reach s goal := by
  induction xs generalizing x with
  | nil => simp only [follows,beq_iff_eq] at ok; exact ok ▸ r
  | cons i is ih =>
    simp only [follows] at ok
    split at ok
    next => contradiction
    next e he =>
      obtain ⟨a,b⟩ := (iff_of_eq (Bool.and_eq_true _ _)).mp ok
      have eq : e.1 = x := beq_iff_eq.mp a
      exact ih (.step e (List.mem_of_getElem? he) (eq.symm ▸ r)) b

def options : List (List Nat) :=
  groups.foldr (fun g rest => g.flatMap fun j => rest.map (j :: ·)) [[]]
theorem eight : paths.map Prod.fst = options ∧ options.length = 8 ∧ options.Nodup := by decide +kernel

theorem works : paths.all (fun p => (p.1.length == 12) && follows p.1 home p.2) = true := by
  decide +kernel

theorem sufficient {s : List Nat} (mem : s ∈ options) : s.length = 12 ∧ Reach s goal := by
  rw [← eight.1] at mem
  obtain ⟨⟨t,ys⟩,m,rfl⟩ := List.mem_map.mp mem
  obtain ⟨h,f⟩ := (iff_of_eq (Bool.and_eq_true _ _)).mp (List.all_eq_true.mp works _ m)
  exact ⟨beq_iff_eq.mp h,path ys .start f⟩

#print axioms minimum
#print axioms required
#print axioms sufficient
end East43
