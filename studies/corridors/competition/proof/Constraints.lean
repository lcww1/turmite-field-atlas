import FortyTwo

/- Exact recognition of the 42-turn passage. In the inherited local frame
   (u,v) is forward and right from the initial west heading. -/
namespace Launch
open Diagonal
set_option maxRecDepth 6000
set_option maxHeartbeats 4000000

abbrev Event := Cell × Bool

def right (c : Nat) := decide (c=1 ∨ c=2 ∨ c=3 ∨ c=6)

def reads (g : Tape) : List Event → Bool
  | [] => true
  | (z,b)::xs => (right (g z) == b) && reads (put g z) xs

def atSite (z : Cell) (c : Nat) : List Event → Bool
  | [] => true
  | (w,b)::xs => if w=z then (right c == b) && atSite z ((c+1)%7) xs
                  else atSite z c xs

theorem factor (xs : List Event) (g : Tape) :
    reads g xs = true ↔ ∀ z, atSite z (g z) xs = true := by
  induction xs generalizing g with
  | nil => simp [reads,atSite]
  | cons q xs ih =>
    obtain ⟨w,b⟩ := q
    rw [reads,Bool.and_eq_true,ih]
    constructor
    · rintro ⟨a,h⟩ z
      specialize h z
      by_cases e : w=z
      · subst w;simp only [put,ite_true] at h; simp [atSite,h,a]
      · simpa [atSite,e,put,Ne.symm e] using h
    · intro h
      have v := h w
      simp only [atSite,ite_true,Bool.and_eq_true] at v
      refine ⟨v.1,fun z => ?_⟩
      by_cases e : w=z
      · subst w;simpa [put] using v.2
      simpa [atSite,e,put,Ne.symm e] using h z

theorem away (xs : List Event) (z : Cell) (c : Nat) (h : z ∉ xs.map Prod.fst) :
    atSite z c xs = true := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    obtain ⟨w,b⟩ := x
    simp only [List.map_cons,List.mem_cons,not_or] at h
    simpa [atSite,Ne.symm h.1] using ih h.2

def plan := path.zip ([2,2,5,5,2,2,5,4,2,2,2,5,4,2,2,3,5,2,6,6,6,3,0,6,3,3,1,0,4,4,2,0,3,3,3,1,4,4,3,1,4,3].map right)

def valid (g : Tape) := ∀ z, g z < 7

def common (z : Cell) (c : Nat) : Bool :=
  if z=(-3,4) then right c else
  if z=(-2,2) ∨ z=(-1,1) then !right c else
  c == model z

def last (z : Cell) (c : Nat) : Bool :=
  if z=(0,0) ∨ z=(-3,5) ∨ z=(-2,5) then right c else
  if z=(0,1) ∨ z=(0,5) ∨ z=(-1,5) then decide (c=1 ∨ c=2) else c==2

def continuing (z : Cell) (c : Nat) : Bool :=
  if z=(0,0) ∨ z=(-3,5) then right c else
  if z=(0,1) ∨ z=(-2,5) then decide (c=1 ∨ c=2) else c==2

def Core (g : Tape) := ∀ z ∈ core, common z (g z) = true
def Last (g : Tape) := ∀ z ∈ edge, last z (g z) = true
def Keep (g : Tape) := ∀ z ∈ edge, continuing z (g z) = true

theorem small {g : Tape} (h : valid g) (z : Cell) : g z ∈ List.range 7 :=
  List.mem_range.mpr (h z)

theorem one {g : Tape} (hg : valid g) :
    reads g plan = true ↔ Core g ∧ Last g := by
  have a : ∀ z ∈ core, ∀ c ∈ List.range 7, atSite z c plan = common z c := by decide +kernel
  have b : ∀ z ∈ edge, ∀ c ∈ List.range 7, atSite z c plan = last z c := by decide +kernel
  have cover : ∀ z ∈ plan.map Prod.fst, z ∈ band := by decide +kernel
  rw [factor]
  constructor
  · intro ok
    exact ⟨fun z hz => (a z hz _ (small hg z)).symm.trans (ok z),
           fun z hz => (b z hz _ (small hg z)).symm.trans (ok z)⟩
  · rintro ⟨c,d⟩ z
    by_cases h : z ∈ plan.map Prod.fst
    · rcases List.mem_append.mp (cover z h) with e|e
      · exact (b z e _ (small hg z)).trans (d z e)
      · exact (a z e _ (small hg z)).trans (c z e)
    exact away _ _ _ h

theorem sameStep (p : Pose) (a b : Nat) (h : right a = right b) :
    step p a = step p b := by
  have eq : (a=1 ∨ a=2 ∨ a=3 ∨ a=6) ↔ (b=1 ∨ b=2 ∨ b=3 ∨ b=6) := by
    simpa [right] using congrArg (fun q => q=true) h
  simp only [step,eq]

theorem compare {p : Pose} {g f : Tape} (xs : List Event)
    (a : reads g xs = true) (b : reads f xs = true)
    (c : follows f p (xs.map Prod.fst) = true) :
    follows g p (xs.map Prod.fst) = true := by
  induction xs generalizing p g f with
  | nil => exact c
  | cons z xs ih =>
    obtain ⟨w,q⟩ := z
    simp only [List.map_cons,reads,Bool.and_eq_true,beq_iff_eq,follows] at *
    rw [sameStep p _ _ (a.1.trans b.1.symm)]
    exact ⟨c.1,ih a.2 b.2 c.2⟩

theorem physical {g : Tape} (a : reads g plan = true) :
    walk g input 42 = (finish g path,target) := by
  have b : reads model plan = true := by decide +kernel
  have c : follows model input path = true := by decide +kernel
  have xs : plan.map Prod.fst = path := by decide +kernel
  rw [←xs] at c
  have d := compare plan a b c
  rw [xs] at d
  have e := sound d
  rwa [show path.length=42 by rfl] at e

theorem counted {g : Tape} (hg : valid g) (xs : List Cell) (z : Cell) :
    finish g xs z = (g z + xs.count z) % 7 := by
  induction xs generalizing g with
  | nil => simpa [finish] using (Nat.mod_eq_of_lt (hg z)).symm
  | cons w xs ih =>
    have valid' : valid (put g w) := by
      intro a;unfold put;split
      · omega
      · exact hg _
    rw [finish, ih valid']
    by_cases e : w=z
    · subst w;simp [put];omega
    · simp [put,e,Ne.symm e]

def out (z : Cell) (c : Nat) := (c+path.count z)%7

theorem maintain {g : Tape} (h : valid g) : valid (after g) := by
  intro z;rw [after,counted h];omega

theorem link {g : Tape} (hg : valid g) (cg : Core g) :
    Last g ∧ Core (after g) ↔ Keep g := by
  have left : ∀ z ∈ edge, ∀ c ∈ List.range 7,
      (last z c = true ∧ (∀ w ∈ core, diag 1 w = z → common w (out z c) = true)) →
      continuing z c = true := by decide +kernel
  have sub : ∀ z ∈ edge, ∀ c ∈ List.range 7, continuing z c = true → last z c = true := by
    decide +kernel
  have right : ∀ w ∈ core, ∀ c ∈ List.range 7,
      (diag 1 w ∈ core → common (diag 1 w) c = true) →
      (diag 1 w ∈ edge → continuing (diag 1 w) c = true) →
      common w (out (diag 1 w) c) = true := by decide +kernel
  constructor
  · rintro ⟨l,r⟩ z h
    apply left z h _ (small hg z)
    refine ⟨l z h,?_⟩
    intro w hw e
    subst z
    have a := r w hw
    rw [after,counted hg] at a
    exact a
  · intro a
    refine ⟨fun z h => sub z h _ (small hg z) (a z h),?_⟩
    intro w h
    rw [after,counted hg]
    exact right w h _ (small hg _) (cg _) (a _)

def shift (g : Tape) (i : Nat) : Tape := fun z => g (diag i z)

theorem fresh (g : Tape) (i : Nat) (z : Cell) (h : z ∈ edge) :
    shift (after g) i z = shift g (i+1) z := by
  have edgePos : ∀ w ∈ edge, w.1=0 ∨ w.2=5 := by decide +kernel
  have inside : ∀ w ∈ path, w.1≤0 ∧ w.2≤5 := by decide +kernel
  have next : diag 1 (diag i z)=diag (i+1) z := by simp [diag,Int.add_assoc]
  unfold shift after
  rw [next]
  apply untouched
  intro bad
  have a := inside _ bad
  have b := edgePos _ h
  unfold diag at a
  omega

/-- n+1 blocks, with all actual old colours tested at each visit. -/
def Runs (g : Tape) : Nat → Prop
 | 0 => reads g plan = true
 | n+1 => reads g plan = true ∧ Runs (after g) n

theorem exact_test {g : Tape} (hg : valid g) (n : Nat) :
    Runs g n ↔ Core g ∧ (∀ i, i<n → Keep (shift g i)) ∧ Last (shift g n) := by
  induction n generalizing g with
  | zero =>
    have id0 : shift g 0 = g := by funext z;simp [shift,diag]
    simp [Runs,one hg,id0]
  | succ n ih =>
    have id0 : shift g 0 = g := by funext z;simp [shift,diag]
    have l : Last (shift (after g) n) ↔ Last (shift g (n+1)) := by
      constructor <;> intro a z hz <;> specialize a z hz <;> rwa [fresh g n z hz] at *
    have k (i : Nat) : Keep (shift (after g) i) ↔ Keep (shift g (i+1)) := by
      constructor <;> intro a z hz <;> specialize a z hz <;> rwa [fresh g i z hz] at *
    rw [Runs,one hg,ih (maintain hg),l]
    constructor
    · rintro ⟨⟨a,b⟩,c,d,e⟩
      refine ⟨a,?_,e⟩
      intro i hi
      cases i with
      | zero => rw [id0];exact (link hg a).mp ⟨b,c⟩
      | succ i => exact (k i).mp (d i (by omega))
    · rintro ⟨a,b,c⟩
      have h := b 0 (by omega)
      rw [id0] at h
      obtain ⟨j,v⟩ := (link hg a).mpr h
      exact ⟨⟨a,j⟩,v,fun i hi => (k i).mpr (b (i+1) (by omega)),c⟩

#print axioms physical
#print axioms exact_test
end Launch
