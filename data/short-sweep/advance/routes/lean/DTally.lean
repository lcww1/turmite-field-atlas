import DNetwork

/-!
A kernel-checked lower bound for every budget, including all 138 movable
row types. The mathematical recursion does not require memoisation.
-/
namespace Diagonal.Choice.Detour.Network

def Distinct (a b : Edge) := a.src≠b.src ∨ (a.mobile=false ∧ a.low<b.low) ∨
    (b.mobile=false ∧ b.low<a.low) ∨ symbol a.layer ≠ symbol b.layer

instance (a b : Edge) : Decidable (Distinct a b) := by unfold Distinct; infer_instance

def Legal (u z p : Nat) (e : Edge) :=
  e.src=u ∧ e.low≤z ∧ (e.mobile=true ∨ e.low=z) ∧ (symbol e.layer).length≤p

instance (u z p : Nat) (e : Edge) : Decidable (Legal u z p e) := by unfold Legal; infer_instance

abbrev Score := Nat → Nat → Nat → Nat

def one (next : Score) (u z p : Nat) (e : Edge) :=
  if Legal u z p e then next e.dst (z-e.low+e.high) (p-(symbol e.layer).length) else 0

def amount (next : Score) (u z p : Nat) (es : List Edge) :=
  (es.map (one next u z p)).sum

def terminal (u z p : Nat) := if u=0 ∧ z=0 ∧ p=0 then 1 else 0

def tally (E : List Edge) : Nat → Score
  | 0 => terminal
  | n+1 => fun u z p => if u=0 then terminal u z p else amount (tally E n) u z p E

def Certifies (E : List Edge) (score : Score) :=
  ∀ u z p, Pack (score u z p) (Path E u z p)

def first (E : List Edge) (u z p : Nat) (es : List Edge) (w : Code) :=
  Path E u z p w ∧ ∃ e∈es, Legal u z p e ∧ w.head?=some (symbol e.layer)

theorem empty (P : Code → Prop) : Pack 0 P :=
  ⟨fun i => Fin.elim0 i,fun i => Fin.elim0 i,fun i => Fin.elim0 i⟩

theorem base (E : List Edge) : Certifies E terminal := by
  intro u z p
  unfold terminal
  split
  · rename_i h
    obtain ⟨rfl,rfl,rfl⟩ := h
    exact ⟨fun _ => [],fun _ => .stop,by intros; omega⟩
  · exact empty _

theorem choose {E : List Edge} {next : Score} (h : Certifies E next)
    (u z p : Nat) {e : Edge} (he : e∈E) :
    Pack (one next u z p e) (first E u z p [e]) := by
  unfold one
  split
  · rename_i ok
    obtain ⟨v,m,inj⟩ := h e.dst (z-e.low+e.high) (p-(symbol e.layer).length)
    refine ⟨fun i => symbol e.layer::v i,?_,fun _ _ x => inj _ _ (List.cons.inj x).2⟩
    intro i
    refine ⟨?_,e,by simp,ok,rfl⟩
    have move : e.mobile=true ∨ z-e.low=0 := by
      rcases ok.2.2.1 with a|a
      · exact .inl a
      · exact .inr (by omega)
    have built := Path.step he move (m i)
    rw [ok.1,Nat.sub_add_cancel ok.2.1,Nat.add_sub_of_le ok.2.2.2] at built
    exact built
  · exact empty _

theorem branches {E : List Edge} {next : Score} (h : Certifies E next)
    (u z p : Nat) (es : List Edge) (included : es ⊆ E) (ok : es.Pairwise Distinct) :
    Pack (amount next u z p es) (first E u z p es) := by
  induction es with
  | nil => exact empty _
  | cons e es ih =>
    have hy := List.pairwise_cons.mp ok
    have a := choose h u z p (included (by exact List.mem_cons_self))
    have b := ih (fun _ t => included (List.mem_cons_of_mem e t)) hy.2
    rw [amount,List.map_cons,List.sum_cons]
    apply a.merge b
    · rintro w ⟨p,k,hh,v⟩
      exact ⟨p,k,by simp_all,v⟩
    · rintro w ⟨p,k,hh,v⟩
      exact ⟨p,k,List.mem_cons_of_mem _ hh,v⟩
    · rintro w ⟨_,a,ha,ka,ea⟩ ⟨_,b,hb,kb,eb⟩
      obtain rfl := List.mem_singleton.mp ha
      have eq := Option.some.inj (ea.symm.trans eb)
      obtain ⟨sa,pa,ma,_⟩ := ka
      obtain ⟨sb,pb,mb,_⟩ := kb
      rcases hy.1 _ hb with ne|⟨r,lt⟩|⟨r,lt⟩|ne
      · exact ne (sa.trans sb.symm)
      · rcases ma with ma|ma
        · simp_all
        · omega
      · rcases mb with mb|mb
        · simp_all
        · omega
      · exact ne eq

theorem correct {E : List Edge} (ok : E.Pairwise Distinct) (k : Nat) :
    Certifies E (tally E k) := by
  induction k with
  | zero => exact base E
  | succ k ih =>
    intro u z p
    simp only [tally]
    split
    · exact base E _ _ _
    · exact (branches ih u z p E (by exact fun _ h => h) ok).map (fun _ h => h.1)


theorem count_all {m : Nat} {f : Policy} (hm : 0<m)
    {q : Profile} (ext : q.Supports f)
    (periodic : ∀ i, f i=f (i%m)) {T : Table} {E : List Edge}
    (hc : Valid q T E) (hd : E.Pairwise Distinct) (p : Nat) :
    Many f m (3+p) (tally E p 1 0 p) :=
  multiplicity hm ext periodic hc (correct hd p 1 0 p)

end Diagonal.Choice.Detour.Network
#print axioms Diagonal.Choice.Detour.Network.count_all
