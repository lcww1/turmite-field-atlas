import Paint
/- A path is specified by all incoming poses, followed by the terminal pose.
   The comparison allows arbitrary edits at arbitrarily many sites. -/
namespace Itinerary36
open West Paint
abbrev Site := Int × Int
def site (p : Pose) : Site := (p.1,p.2.1)
def digit (a : Board) (s : Site) := a s.1 s.2
def turns (u : Nat) : Bool := decide (1 ≤ u ∧ u ≤ 4)
def inc (u : Nat) := (u+1)%10
def later (u : Nat) : Nat → Nat
  | 0 => u
  | n+1 => later (inc u) n

def agreesAt (u v : Nat) : Nat → Bool
  | 0 => true
  | n+1 => (turns u == turns v) && agreesAt (inc u) (inc v) n

def uses (s : Site) : List Pose → Nat
  | [] => 0
  | p::ps => if s=site p then uses s ps + 1 else uses s ps

def Matches (a b : Board) (xs : List Pose) :=
  ∀ s, agreesAt (digit a s) (digit b s) (uses s xs) = true

inductive Walk : Board → Pose → List Pose → Pose → Board → Prop where
  | stop (a : Board) (p : Pose) : Walk a p [] p a
  | step {a d : Board} {p q : Pose} {xs : List Pose} :
      Walk (update a p) (F a p) xs q d → Walk a p (p::xs) q d

variable {a b d : Board} {p q : Pose} {xs : List Pose} {u v n : Nat}
theorem updateAt (a : Board) (p : Pose) (s : Site) :
    digit (update a p) s = if s=site p then inc (digit a s) else digit a s := by
  by_cases h : s=site p
  · subst s;simp [update,digit,site,inc,val,put]
  · have h' : ¬(s.1=p.1 ∧ s.2=p.2.1) := fun e => h (Prod.ext e.1 e.2)
    simp [digit,update,put,h,h']

theorem finalDigits (w : Walk a p xs q d) (s : Site) :
    digit d s = later (digit a s) (uses s xs) := by
  induction w with
  | stop => rfl
  | @step a d p q xs _ ih =>
    rw [ih,updateAt]
    by_cases e : s=site p <;> simp only [uses,e,ite_true,ite_false,later]

theorem sameStep (p : Pose) :
    F a p=F b p ↔ turns (val a p)=turns (val b p) := by
  constructor
  · intro h
    have e := congrArg (fun r : Pose => r.2.2) h
    have r : ∀ c, (nextPose p c).2.2 = (p.2.2 + if 1 ≤ c ∧ c ≤ 4 then 3 else 1)%4 := by
      intro c
      rcases p with ⟨u,y,d⟩
      simp only [nextPose]
      generalize hz : (d + if 1 ≤ c ∧ c ≤ 4 then 3 else 1)%4 = z
      have r : z=0 ∨ z=1 ∨ z=2 ∨ z=3 := by omega
      rcases r with rfl|rfl|rfl|rfl <;> rfl
    simp only [F,r] at e
    by_cases h₁ : 1 ≤ val a p ∧ val a p ≤ 4 <;>
      by_cases h₂ : 1 ≤ val b p ∧ val b p ≤ 4 <;>
      simp [turns,h₁,h₂] at e ⊢ <;> omega
  · intro h
    apply Paint.keep
    letI : ∀ u, Decidable (left u) := fun _ => by unfold left;infer_instance
    change decide (left (val a p)) = decide (left (val b p)) at h
    exact ⟨fun r => of_decide_eq_true (h.symm.trans (decide_eq_true r)),
           fun r => of_decide_eq_true (h.trans (decide_eq_true r))⟩

theorem peel : Matches a b (p::xs) ↔
    F a p=F b p ∧ Matches (update a p) (update b p) xs := by
  rw [sameStep]
  constructor
  · intro h
    have e := h (site p)
    simp only [uses,ite_true,agreesAt,Bool.and_eq_true,beq_iff_eq] at e
    refine ⟨e.1,?_⟩
    intro s
    rw [updateAt,updateAt]
    by_cases k : s=site p
    · subst s;simpa using e.2
    · simpa [uses,k] using h s
  · rintro ⟨h,l⟩ s
    have g := l s
    rw [updateAt,updateAt] at g
    by_cases k : s=site p
    · subst s
      simp only [uses,ite_true,agreesAt,Bool.and_eq_true,beq_iff_eq]
      exact ⟨h,by simpa using g⟩
    · simpa [uses,k] using g

theorem startPose (w : Walk a p xs q d) : xs.headD q=p := by cases w <;> rfl

theorem exact (w : Walk a p xs q d) (b : Board) :
    (∃ e, Walk b p xs q e) ↔ Matches a b xs := by
  induction w generalizing b with
  | stop => exact ⟨fun _ _ => rfl,fun _ => ⟨_,.stop _ _⟩⟩
  | @step a d p q xs t ih =>
    rw [peel,← ih]
    constructor
    · rintro ⟨e,h⟩
      cases h with
      | step r =>
        have eq := (startPose t).symm.trans (startPose r)
        exact ⟨eq,e,by rwa [eq]⟩
    · rintro ⟨eq,e,h⟩
      rw [eq] at h
      exact ⟨e,.step h⟩

theorem shorter (h : agreesAt u v n) (k : Nat) (hk : k≤n) : agreesAt u v k := by
  induction k generalizing n u v with
  | zero => rfl
  | succ k ih =>
    cases n with
    | zero => omega
    | succ n =>
      simp only [agreesAt,Bool.and_eq_true] at h ⊢
      exact ⟨h.1,ih h.2 (by omega)⟩

def options (u n : Nat) := (List.range 10).filter fun v => agreesAt u v n
def variableTurn (u n : Nat) :=
  (options u n).any fun v => turns (later v n) != turns (later u n)
def runLength (u : Nat) := if turns u then 4 else 6
def untilChange (u : Nat) := if u=0 then 1 else if u<5 then 5-u else 11-u

theorem six (hu : u<10) (hv : v<10) (h : agreesAt u v n) (hn : 6≤n) : u=v := by
  have ok : ((List.range 10).all fun x => (List.range 10).all fun y =>
      !(agreesAt x y 6) || x==y) = true := by decide +kernel
  have r := List.all_eq_true.mp (List.all_eq_true.mp ok u (List.mem_range.mpr hu))
      v (List.mem_range.mpr hv)
  simpa [shorter h 6 hn] using r

theorem localCriterion (hu : u<10) (n : Nat) :
    variableTurn u n = true ↔ n=0 ∨ (n≤untilChange u ∧ n<runLength u) := by
  by_cases hn : n<6
  · have ok : ((List.range 10).all fun x => (List.range 6).all fun j =>
        variableTurn x j == decide (j=0 ∨ (j≤untilChange x ∧ j<runLength x))) = true :=
        by decide +kernel
    have r := List.all_eq_true.mp (List.all_eq_true.mp ok u (List.mem_range.mpr hu))
        n (List.mem_range.mpr hn)
    simp only [beq_iff_eq] at r
    rw [r,decide_eq_true_eq]
  · have l : runLength u≤6 := by unfold runLength;split <;> omega
    constructor
    · intro h
      obtain ⟨v,m,e⟩ := List.any_eq_true.mp h
      obtain ⟨vlt,t⟩ := List.mem_filter.mp m
      have eq := six hu (List.mem_range.mp vlt) t (by omega)
      simp [eq] at e
    · omega

#print axioms exact
#print axioms finalDigits
#print axioms six
#print axioms localCriterion
end Itinerary36
