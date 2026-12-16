import DSigns

/-!
A finite prefix, in place of a hard-wired maximum of nine. This module
generalises the ordered-read and marked-layer lemmas for checking longer
right and left clusters while preserving the earlier floor proof.
-/
namespace Diagonal

structure Profile where
  opening : Policy
  len : Nat

namespace Profile

def Supports (p : Profile) (f : Policy) :=
  Extends f ∧ ∀ i < p.len, f i = p.opening i

theorem transfer_policy {p : Profile} {f : Policy} (ext : Supports p f) (xs : List Bool)
    (i : Nat) (h : i+xs.length ≤ p.len) : accepts f i xs = accepts p.opening i xs := by
  induction xs generalizing i with
  | nil => rfl
  | cons x xs ih =>
    rw [List.length_cons] at h
    rw [accepts, accepts, ext.2 i (by omega), ih _ (by omega)]

def test (p : Profile) (l : List Recipe) : Bool :=
  let r := unscaled l
  l.all fun a =>
    let x := a.1.pos.x
    decide (before x r + (script x r).length ≤ p.len) && accepts p.opening (before x r) (script x r)

theorem read_stretch {p : Profile} {f : Policy} (ext : Supports p f) {F : Frame} (good : F.ok)
    {l : List Recipe} (sep : separated l = true) (checked : test p l = true) :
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

def bothParities (p : Profile) (l : List Recipe) :=
  (separated l && test p l) && (separated (l.map oddTag) && test p (l.map oddTag))

/-- Cross-lane parity changes require just one more row check. Horizontal
orders then stay fixed for all larger shifts of the corresponding parity. -/
theorem read_two {p : Profile} {f : Policy} {F : Frame} (ext : Supports p f) (good : F.left ≤ F.right)
    {r : List Recipe} (checked : bothParities p r=true) : readOK f (F.row r) := by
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

def rowOK (p : Profile) (h : Int) (l : Layer) :=
  (entries l).all (fun a => decide (a.1.pos.h=h)) &&
  bothParities p (entries l)

def inspect (p : Profile) : List Layer → Int → List Request → List Request → Bool
  | [],_,u,v => decide (u=v)
  | l::rest,h,u,v =>
    decide (below l=u) && rowOK p h l && inspect p rest (h+1) (above l) v

theorem mark_one {p : Profile} {f : Policy} {F : Frame} {l : Layer} {h : Int} {n : Nat}
    {c : Code} (ext : Supports p f) (good : F.left ≤ F.right) (ok : rowOK p h l=true)
    (upper : Marked f (h+1+F.base) (F.ports (above l)) n c) :
    ∃ s, Ready f (h+F.base) (F.ports (below l)) ((entries l).length+n) s ∧
      Seen s (h+F.base) (symbol l::c) ∧ line (h+F.base) s = F.row (entries l) := by
  obtain ⟨s,⟨port,len,read,lo⟩,old⟩ := upper
  obtain ⟨t,chain,mix⟩ := fill_layer F l port
  simp only [rowOK,Bool.and_eq_true] at ok
  have base := at_height (h:=h) F (entries l)
    (fun a ha => of_decide_eq_true (List.all_eq_true.mp ok.1 a ha))
  have hit : line (h+F.base) t = F.row (entries l) := by
    rw [mix.left _ (lo _ (by omega)),base,ite_eq_left rfl]
  have rest (y : Int) (neq : y ≠ h+F.base) : line y t=line y s :=
    mix.right y (by rw [base,ite_eq_right neq])
  refine ⟨t,⟨chain,?_,?_,?_⟩,⟨?_,?_⟩,hit⟩
  · simp [mix.length,Frame.events,len]
  · intro y
    by_cases eq : y=h+F.base
    · rw [eq,hit]
      exact read_two ext good ok.2
    · rw [rest _ eq]; exact read y
  · intro y hy
    rw [rest _ (by omega)]
    exact lo _ (by omega)
  · rw [hit]
    simp [Frame.row,symbol,List.map_map,Function.comp_def]
  · rw [show h+F.base+1=h+1+F.base by omega]
    exact old.copy (fun j hj => (rest j (by omega)).symm)

theorem mark_block {p : Profile} {f : Policy} {F : Frame} {ls : List Layer} {h : Int} {u v : List Request}
    {n : Nat} {c : Code} (ext : Supports p f) (good : F.left ≤ F.right)
    (ok : inspect p ls h u v=true)
    (top : Marked f (h+(ls.length:Int)+F.base) (F.ports v) n c) :
    Marked f (h+F.base) (F.ports u) (cost ls+n) (code ls++c) := by
  induction ls generalizing h u with
  | nil =>
    simp only [inspect,decide_eq_true_eq] at ok
    subst v
    simpa [cost,code] using top
  | cons l ls ih =>
    simp only [inspect,Bool.and_eq_true,decide_eq_true_eq] at ok
    rw [← ok.1.1,cost,Nat.add_assoc]
    have alt : h+((l::ls).length:Int)+F.base=h+1+(ls.length:Int)+F.base := by
      rw [List.length_cons]; omega
    rw [alt] at top
    obtain ⟨t,ht,seen,_⟩ := mark_one ext good ok.1.2 (ih ok.2 top)
    exact ⟨t,ht,seen⟩

end Profile
end Diagonal
