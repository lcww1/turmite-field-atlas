import Support
import DAll

/-!
Interpret a labelled one-counter network as ordered diagonal layers.
Positive row lengths and an exact bill allow comparison even when accepted
paths at the same period have different numbers of rows.
-/
namespace Diagonal.Choice.Detour.Network

structure Edge where
  src : Nat
  dst : Nat
  low : Nat
  high : Nat
  shift : Int
  mobile : Bool
  layer : Layer

abbrev Table := Nat → List Request

def Edge.use (e : Edge) (ps : List Request) := if e.mobile then ps else fixed ps
def Edge.test (p : Profile) (T : Table) (e : Edge) : Bool :=
  decide (0<(symbol e.layer).length) &&
  p.inspect [e.layer] 0 (e.use (Frame.adjustPorts ⟨0,0,e.low⟩ (T e.src)))
    (e.use (Frame.adjustPorts ⟨1,e.shift,e.shift+e.high⟩ (T e.dst)))

def Valid (q : Profile) (T : Table) (E : List Edge) :=
  T 0=[] ∧
  (atGap 1 0 0).ports (T 1)=Frame.ports ⟨0,0,0⟩ (above row0) ∧
  ∀ e ∈ E, e.test q T=true

inductive Path (E : List Edge) : Nat → Nat → Nat → Code → Prop where
  | stop : Path E 0 0 0 []
  | step {e : Edge} {z p : Nat} {c : Code} (edge : e∈E)
      (move : e.mobile=true ∨ z=0) (tail : Path E e.dst (z+e.high) p c) :
      Path E e.src (z+e.low) ((symbol e.layer).length+p) (symbol e.layer::c)

theorem Edge.lift {e : Edge} {z : Nat} (move : e.mobile=true ∨ z=0)
    (h : Int) (x : Int) (p : List Request) (F : Frame) :
    (atGap h x z).ports (e.use (F.adjustPorts p)) =
    ((atGap h x z).plus F).ports p := by
  rcases move with k|rfl
  · simp only [use,k,ite_true,Frame.shift_ports]
  · unfold use
    split
    · exact Frame.shift_ports _ _ _
    · rw [Frame.collapse (F:=atGap h x 0) (by simp [atGap]),Frame.shift_ports]

theorem Path.mark {f : Policy} {q : Profile} (ext : q.Supports f) {T : Table} {E : List Edge}
    (ok : Valid q T E) {u z p w} (walk : Path E u z p w) : At f (T u) z p w := by
  induction walk with
  | stop =>
    intro h x
    rw [ok.1]
    exact marked_nil _ _
  | @step e r k t hx mobile _ ih =>
    intro h x
    let F := atGap h x r
    have low : F.plus ⟨0,0,e.low⟩=atGap h x (r+e.low) := by
      simp [F,atGap,Frame.plus]; omega
    have high : F.plus ⟨1,e.shift,e.shift+e.high⟩=atGap (1+h) (e.shift+x) (r+e.high) := by
      simp [F,atGap,Frame.plus]; omega
    have top : Marked f (0+(([e.layer].length:Int))+F.base)
        (F.ports (e.use (Frame.adjustPorts ⟨1,e.shift,e.shift+e.high⟩ (T e.dst)))) k t := by
      rw [Edge.lift mobile,high]
      exact ih _ _
    have lower := Profile.mark_block ext (good h x r) (Bool.and_eq_true_iff.mp (ok.2.2 e hx)).2 top
    rw [Edge.lift mobile,low,Int.zero_add] at lower
    simpa only [atGap,cost,Nat.add_zero,symbol,List.length_map,code,List.map_cons,List.map_nil,
      List.cons_append,List.nil_append] using lower

inductive Paid : Nat → Code → Prop where
  | nil : Paid 0 []
  | cons {a : List Bool} {w : Code} {p : Nat} (pos : 0<a.length) (rest : Paid p w) :
      Paid (a.length+p) (a::w)

theorem Path.paid {q : Profile} {T : Table} {E : List Edge} (ok : Valid q T E)
    {u z p w} (walk : Path E u z p w) : Paid p w := by
  induction walk with
  | stop => exact .nil
  | @step e r k t hx _ _ ih =>
    exact .cons (of_decide_eq_true (Bool.and_eq_true_iff.mp (ok.2.2 e hx)).1) ih

theorem Paid.same {s : Trace} {h : Int} {p q : Nat} {w v : Code}
    (a : Paid p w) (b : Paid q v) (x : Seen s h w) (y : Seen s h v) (cost : p=q) :
    w=v := by
  induction a generalizing q v h with
  | nil =>
    cases b with
    | nil => rfl
    | cons => omega
  | @cons u z i pos _ ih =>
    cases b with
    | nil => omega
    | @cons r w j pos2 first =>
      have head := x.1.symm.trans y.1
      subst r
      rw [ih first x.2 y.2 (by omega)]

theorem realizable {f : Policy} {q : Profile} (ext : q.Supports f) {T : Table} {E : List Edge}
    (ok : Valid q T E) {p c} (w : Path E 1 0 p c) : Physical f (3+p) (symbol row0::c) := by
  have top := w.mark ext ok 1 0
  rw [ok.2.1] at top
  exact finish_floor ext.1 ground_ok ground_port ground_line top

theorem multiplicity {m : Nat} {f : Policy} (hm : 0<m) {q : Profile} (ext : q.Supports f)
    (periodic : ∀ i, f i=f (i%m)) {T : Table} {E : List Edge} (ok : Valid q T E)
    {p n} (pack : Pack n (Path E 1 0 p)) : Many f m (3+p) n := by
  obtain ⟨c,h,inj⟩ := pack
  let tr i := Classical.choose (realizable ext ok (h i))
  have test i : Canonical f (3+p) (tr i) ∧ Seen (tr i) 0 (symbol row0::c i) :=
    Classical.choose_spec (realizable ext ok (h i))
  refine ⟨fun i => turns (tr i),fun i => (test i).1.toWitness.order hm periodic,?_⟩
  intro i j e
  have same := canonical_unique (test i).1 (test j).1 e
  have u := (test i).2
  rw [same] at u
  exact inj _ _ ((h i).paid ok |>.same ((h j).paid ok) u.2 (test j).2.2 rfl)

end Diagonal.Choice.Detour.Network

