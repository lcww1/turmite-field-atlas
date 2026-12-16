import DPorts

/-!
# Reading a row after stretching the space between two clusters

The hypothesis on the clusters is strict horizontal separation. Translating
the two parts of a row by integers of the same parity, moving the right part
at least as far east as the left part, preserves the virtual-past departure
count at every represented x as well as the ordered script at that x.
-/
namespace Diagonal

def opening : Policy := fun i => i==2 || i==4 || i==5
def Extends (f : Policy) := ∀ i < 9, f i = opening i

theorem transfer_policy {f : Policy} (ext : Extends f) (xs : List Bool)
    (i : Nat) (h : i+xs.length ≤ 9) : accepts f i xs = accepts opening i xs := by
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
    decide (before x r + (script x r).length ≤ 9) && accepts opening (before x r) (script x r)

theorem compare_pins {F : Frame} (good : F.ok) {a b : Pin} (ok : apart a b=true) :
    ((F.place b).x = (F.place a).x ↔ b.pos.x = a.pos.x) ∧
    ((F.place b).x < (F.place a).x ∧ (F.place b).x%2 = (F.place a).x%2 ↔
       b.pos.x < a.pos.x ∧ b.pos.x%2 = a.pos.x%2) := by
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

def oddTag (a : Recipe) : Recipe :=
  (⟨a.1.pos.shift 0 (if a.1.right then 1 else 0),a.1.right⟩,a.2)

def bothParities (l : List Recipe) :=
  (separated l && test l) && (separated (l.map oddTag) && test (l.map oddTag))

/-- Cross-lane parity changes require just one more row check. Horizontal
orders then stay fixed for all larger shifts of the corresponding parity. -/
theorem read_two {f : Policy} {F : Frame} (ext : Extends f) (good : F.left ≤ F.right)
    {r : List Recipe} (checked : bothParities r=true) : readOK f (F.row r) := by
  simp only [bothParities,Bool.and_eq_true] at checked
  by_cases e : F.left%2=F.right%2
  · exact read_stretch ext ⟨good,e⟩ checked.1.1 checked.1.2
  · let G : Frame := ⟨F.base,F.left,F.right-1⟩
    have he : G.ok := by simp only [Frame.ok,G]; omega
    have eq : F.row r = G.row (r.map oddTag) := by
      rw [Frame.row,Frame.row,List.map_map]
      apply List.map_congr_left
      intro a _
      cases q : a.1.right <;> simp [oddTag,Frame.place,Pose.shift,
        Frame.offset,G,q] <;> omega
    rw [eq]
    exact read_stretch ext he checked.2.1 checked.2.2

def rowOK (h : Int) (l : Layer) :=
  (entries l).all (fun a => decide (a.1.pos.h=h)) &&
  bothParities (entries l)

def Ready (f : Policy) (h : Int) (ps : List Port) (n : Nat) (s : Trace) :=
  Chain ps s ∧ s.length=n ∧ compatible f s ∧ ∀ y<h, line y s=[]

def Stack (f : Policy) (h : Int) (ps : List Port) (n : Nat) :=
  ∃ s, Ready f h ps n s

theorem stack_nil (f : Policy) (h : Int) : Stack f h [] 0 :=
  ⟨[],rfl,rfl,fun _ _ => rfl,fun _ _ => rfl⟩

theorem add_row {f : Policy} {F : Frame} {l : Layer} {h : Int} {n : Nat}
    (ext : Extends f) (good : F.left ≤ F.right) (ok : rowOK h l=true)
    (upper : Stack f (h+1+F.base) (F.ports (above l)) n) :
    ∃ s, Ready f (h+F.base) (F.ports (below l)) ((entries l).length+n) s ∧
       line (h+F.base) s = F.row (entries l) := by
  obtain ⟨s,port,len,read,lo⟩ := upper
  obtain ⟨t,chain,mix⟩ := fill_layer F l port
  simp only [rowOK,Bool.and_eq_true] at ok
  have base := at_height (h:=h) F (entries l)
    (fun a ha => of_decide_eq_true (List.all_eq_true.mp ok.1 a ha))
  have hit : line (h+F.base) t = F.row (entries l) := by
    rw [mix.left _ (lo _ (by omega)),base,ite_eq_left rfl]
  have rest (y : Int) (neq : y ≠ h+F.base) : line y t=line y s :=
    mix.right y (by rw [base,ite_eq_right neq])
  refine ⟨t,⟨chain,?_,?_,?_⟩,hit⟩
  · simp [mix.length,Frame.events,len]
  · intro y
    by_cases eq : y=h+F.base
    · rw [eq,hit]
      exact read_two ext good ok.2
    · rw [rest _ eq]; exact read y
  · intro y hy
    rw [rest _ (by omega)]
    exact lo _ (by omega)

/-- A block checks the exact ordered interfaces, including every heading. -/
def inspect : List Layer → Int → List Request → List Request → Bool
  | [],_,u,v => decide (u=v)
  | l::rest,h,u,v =>
    decide (below l=u) && rowOK h l && inspect rest (h+1) (above l) v

def cost : List Layer → Nat
  | [] => 0
  | l::rest => (entries l).length + cost rest

theorem extend {f : Policy} {F : Frame} {ls : List Layer} {h : Int} {u v : List Request}
    {n : Nat} (ext : Extends f) (good : F.left ≤ F.right) (ok : inspect ls h u v=true)
    (top : Stack f (h+(ls.length:Int)+F.base) (F.ports v) n) :
    Stack f (h+F.base) (F.ports u) (cost ls+n) := by
  induction ls generalizing h u with
  | nil =>
    simp only [inspect,decide_eq_true_eq] at ok
    subst v
    simpa [cost] using top
  | cons l ls ih =>
    simp only [inspect,Bool.and_eq_true,decide_eq_true_eq] at ok
    rw [← ok.1.1,cost,Nat.add_assoc]
    have alt : h+((l::ls).length:Int)+F.base=h+1+(ls.length:Int)+F.base := by
      rw [List.length_cons]; omega
    rw [alt] at top
    obtain ⟨t,ht,_⟩ := add_row ext good ok.1.2 (ih ok.2 top)
    exact ⟨t,ht⟩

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

end Diagonal
