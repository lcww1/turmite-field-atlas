import FOrders

/-!
# Recoverable signatures of a row stack

At each level keep the horizontal coordinates and the ordered turns.
These signatures survive vertical re-indexing in diagonal coordinates.
-/
namespace SweepFour

abbrev Code := List Row
def symbol (l : Layer) := unscaled (entries l)
def code (ls : List Layer) : Code := ls.map symbol

def Seen (s : Trace) (h : Int) : Code → Prop
  | [] => True
  | w::rest => line h s = w ∧ Seen s (h+1) rest

theorem Seen.copy {s t : Trace} {h : Int} {c : Code} (ok : Seen s h c)
    (e : ∀ j ≥ h, line j s = line j t) : Seen t h c := by
  induction c generalizing h with
  | nil => trivial
  | cons a c ih =>
    exact ⟨by rw [←e h (by omega)]; exact ok.1,ih ok.2 (fun j hj => e j (by omega))⟩

theorem Seen.equal {s : Trace} {h : Int} {c d : Code} (hc : Seen s h c)
    (hd : Seen s h d) (len : c.length=d.length) : c=d := by
  induction c generalizing h d with
  | nil => cases d <;> simp_all
  | cons a c ih =>
    cases d with
    | nil => simp at len
    | cons b d =>
      have eq := hc.1.symm.trans hd.1
      rw [eq,ih hc.2 hd.2 (by simpa using len)]

def Marked (f : Policy) (h : Int) (ps : List Port) (n : Nat) (c : Code) :=
  ∃ s, Ready f h ps n s ∧ Seen s h c

theorem marked_nil (f : Policy) (h : Int) : Marked f h [] 0 [] :=
  ⟨[],⟨rfl,rfl,fun _ _ => rfl,fun _ _ => rfl⟩,trivial⟩

theorem mark_one {f : Policy} {F : Frame} {l : Layer} {h : Int} {n : Nat}
    {c : Code} (ext : Extends f) (good : F.left=0 ∧ F.right=0) (ok : rowOK h l=true)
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
      exact read_stretch ext (by simp [Frame.ok,good.1,good.2]) ok.2.1 ok.2.2
    · rw [rest _ eq]; exact read y
  · intro y hy
    rw [rest _ (by omega)]
    exact lo _ (by omega)
  · rw [hit]
    simp [Frame.row,symbol,unscaled,Frame.place,Frame.offset,Pose.shift,good.1,good.2]
  · rw [show h+F.base+1=h+1+F.base by omega]
    exact old.copy (fun j hj => (rest j (by omega)).symm)

theorem mark_block {f : Policy} {F : Frame} {ls : List Layer} {h : Int} {u v : List Request}
    {n : Nat} {c : Code} (ext : Extends f) (good : F.left=0 ∧ F.right=0)
    (ok : inspect ls h u v=true)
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


end SweepFour
