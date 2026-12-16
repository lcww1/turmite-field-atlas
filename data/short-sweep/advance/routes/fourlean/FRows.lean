import FPorts

/-!
# Reading a row after stretching the space between two clusters

The hypothesis on the clusters is strict horizontal separation. Translating
the two parts of a row by integers of the same residue modulo four, moving the right part
at least as far east as the left part, preserves the virtual-past departure
count at every represented x as well as the ordered script at that x.
-/
namespace SweepFour

def opening : Policy := fun i => i==2 || i==4 || i==5 || i==9 || i==14 || i==15
def Extends (f : Policy) := ∀ i < 16, f i = opening i

theorem transfer_policy {f : Policy} (ext : Extends f) (xs : List Bool)
    (i : Nat) (h : i+xs.length ≤ 16) : accepts f i xs = accepts opening i xs := by
  induction xs generalizing i with
  | nil => rfl
  | cons x xs ih =>
    rw [List.length_cons] at h
    rw [accepts, accepts, ext i (by omega), ih _ (by omega)]

def unscaled (l : List Recipe) : Row := l.map fun a => (a.1.pos.x,a.2)
def Frame.row (F : Frame) (l : List Recipe) : Row := l.map fun a => ((F.place a.1).x,a.2)

def apart (a b : Pin) : Bool :=
  if a.right == b.right then true
  else if a.right then decide (b.pos.x < a.pos.x) else decide (a.pos.x < b.pos.x)

def separated (l : List Recipe) : Bool :=
  l.all fun a => l.all fun b => apart a.1 b.1

def test (l : List Recipe) : Bool :=
  let r := unscaled l
  l.all fun a =>
    let x := a.1.pos.x
    decide (before x r + (script x r).length ≤ 16) && accepts opening (before x r) (script x r)

theorem compare_pins {F : Frame} (good : F.ok) {a b : Pin} (ok : apart a b=true) :
    ((F.place b).x = (F.place a).x ↔ b.pos.x = a.pos.x) ∧
    ((F.place b).x < (F.place a).x ∧ (F.place b).x%4 = (F.place a).x%4 ↔
       b.pos.x < a.pos.x ∧ b.pos.x%4 = a.pos.x%4) := by
  unfold Frame.ok at good
  cases h : a.right <;> cases j : b.right <;>
    simp [apart,Frame.place,Frame.offset,Pose.shift,h,j] at ok ⊢ <;> omega

theorem preserve {F : Frame} (good : F.ok) (a : Pin) (l : List Recipe)
    (apart_all : ∀ b ∈ l, apart a b.1 = true) :
    before (F.place a).x (F.row l) = before a.pos.x (unscaled l) ∧
    script (F.place a).x (F.row l) = script a.pos.x (unscaled l) := by
  induction l with
  | nil => exact ⟨rfl,rfl⟩
  | cons b l ih =>
    obtain ⟨u,v⟩ := compare_pins good (apart_all b (by simp))
    specialize ih (fun e he => apart_all e (List.mem_cons_of_mem _ he))
    constructor
    · simp only [Frame.row,unscaled,before,List.map_cons,List.countP_cons,v] at ih ⊢
      simp only [ih.1]
    · simp only [Frame.row,unscaled,script,List.map_cons,List.filter_cons,beq_iff_eq,u] at ih ⊢
      split <;> simp [ih.2]

theorem read_stretch {f : Policy} (ext : Extends f) {F : Frame} (good : F.ok)
    {l : List Recipe} (sep : separated l = true) (checked : test l = true) :
    readOK f (F.row l) := by
  intro x
  by_cases ne : script x (F.row l) = []
  · rw [ne]; rfl
  have ex : ∃ a ∈ l, (F.place a.1).x = x := by
    apply Classical.byContradiction
    intro bad
    simp only [not_exists,not_and] at bad
    apply ne
    simp [script,Frame.row,List.filter_eq_nil_iff]
    intro q
    constructor
    · intro p hp e; subst q; exact bad (p,false) hp
    · intro p hp e; subst q; exact bad (p,true) hp
  obtain ⟨a,ha,rfl⟩ := ex
  obtain ⟨be,sc⟩ := preserve good a.1 l (List.all_eq_true.mp (List.all_eq_true.mp sep a ha))
  rw [be,sc]
  have q := List.all_eq_true.mp checked a ha
  simp only [Bool.and_eq_true, decide_eq_true_eq] at q
  rw [transfer_policy ext _ _ q.1]
  exact q.2

theorem at_height (F : Frame) {h : Int} (l : List Recipe)
    (here : ∀ a ∈ l, a.1.pos.h=h) (y : Int) :
    line y (F.events l) = if y=h+F.base then F.row l else [] := by
  induction l with
  | nil => simp [Frame.events,Frame.row,line]
  | cons a l ih =>
    specialize ih (fun e he => here e (List.mem_cons_of_mem _ he))
    have he := here a (by simp)
    simp only [Frame.events,Frame.row,List.map_cons,line,Frame.place,Pose.shift,he] at ih ⊢
    rw [ih]
    by_cases e : y=h+F.base
    · simp [e]
    · simp [e,Ne.symm e]


/-- Only rigid horizontal placements are used here. -/
def rowOK (h : Int) (l : Layer) :=
  (entries l).all (fun a => decide (a.1.pos.h=h)) &&
  (separated (entries l) && test (entries l))

def Ready (f : Policy) (h : Int) (ps : List Port) (n : Nat) (s : Trace) :=
  Chain ps s ∧ s.length=n ∧ compatible f s ∧ ∀ y<h, line y s=[]

/-- A block checks the exact ordered interfaces, including every heading. -/
def inspect : List Layer → Int → List Request → List Request → Bool
  | [],_,u,v => decide (u=v)
  | l::rest,h,u,v =>
    decide (below l=u) && rowOK h l && inspect rest (h+1) (above l) v

def cost : List Layer → Nat
  | [] => 0
  | l::rest => (entries l).length + cost rest

def Frame.plus (F G : Frame) : Frame :=
  ⟨G.base+F.base,G.left+F.left,G.right+F.right⟩

def Frame.adjust (G : Frame) (p : Pin) : Pin := ⟨G.place p,p.right⟩
def Frame.adjustPorts (G : Frame) (ps : List Request) :=
  ps.map fun q => (G.adjust q.1,G.adjust q.2)

theorem Frame.adjust_eq (F G : Frame) (p : Pin) :
    F.place (G.adjust p) = (F.plus G).place p := by
  cases hp : p.right <;> simp [place,adjust,plus,offset,Pose.shift,hp,Int.add_assoc]

theorem Frame.shift_ports (F G : Frame) (ps : List Request) :
    F.ports (G.adjustPorts ps) = (F.plus G).ports ps := by
  simp [ports,adjustPorts,List.map_map,Function.comp_def,adjust_eq]

/-- Collapse the tags at exactly zero separation. -/
def fixed (ps : List Request) : List Request :=
  ps.map fun q => (⟨q.1.pos,false⟩,⟨q.2.pos,false⟩)

theorem Frame.collapse {F : Frame} (e : F.left=F.right) (ps : List Request) :
    F.ports (fixed ps) = F.ports ps := by
  simp [Frame.ports,fixed,List.map_map,Function.comp_def,Frame.place,Frame.offset,e]

end SweepFour
