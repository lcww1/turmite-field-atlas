import DTally

/-!
Sparse lower-bound certificates. Ignore unselected transitions, reuse a
proof at each remaining (state,gap,budget), and check insertions by their
first symbol. This avoids evaluating the exponential recursion directly.
-/
namespace Diagonal.Choice.Detour.Network

def key : List Bool → Nat
  | [] => 1
  | b::t => 2*key t + if b then 1 else 0

def startKey (w : Code) := key (w.head?.getD [])

def Rule (bank : List Edge) (u v a b : Nat) (mobile : Bool) (size tag : Nat) :=
  ∃ e∈bank, e.src=u ∧ e.dst=v ∧ e.low=a ∧ e.high=b ∧ e.mobile=mobile ∧
    (symbol e.layer).length=size ∧ key (symbol e.layer)=tag

theorem rule {bank : List Edge} (e : Edge) (h : e∈bank) : Rule bank e.src e.dst e.low e.high e.mobile
    (symbol e.layer).length (key (symbol e.layer)) :=
  ⟨e,h,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

abbrev Paths (bank : List Edge) (u z p n : Nat) := Pack n (Path bank u z p)
abbrev Same (bank : List Edge) (u z p n tag : Nat) :=
  Pack n (fun w => Path bank u z p w ∧ startKey w=tag)
abbrev Lower (bank : List Edge) (u z p n tag : Nat) :=
  Pack n (fun w => Path bank u z p w ∧ tag≤startKey w)

variable {bank : List Edge}

theorem lift {u v a b size tag n p : Nat} {mobile : Bool}
    (r : Rule bank u v a b mobile size tag) (z : Nat) (move : mobile=true ∨ z=0)
    (next : Paths bank v (z+b) p n) : Same bank u (z+a) (size+p) n tag := by
  obtain ⟨e,h,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩ := r
  obtain ⟨w,hw,inj⟩ := next
  exact ⟨fun i => symbol e.layer::w i,fun i => ⟨.step h move (hw i),rfl⟩,
    fun i j eq => inj i j (List.cons.inj eq).2⟩

theorem onePath {u z p n tag} (a : Same bank u z p n tag) : Paths bank u z p n :=
  a.map (fun _ h => h.1)

theorem single {u z p n tag} (a : Same bank u z p n tag) : Lower bank u z p n tag :=
  a.map (fun _ h => ⟨h.1,Nat.le_of_eq h.2.symm⟩)

theorem insert {u z p n m tag bound}
    (a : Same bank u z p n tag) (b : Lower bank u z p m bound) (lt : tag<bound) :
    Lower bank u z p (n+m) tag :=
  a.merge b (fun _ h => ⟨h.1,Nat.le_of_eq h.2.symm⟩)
    (fun _ h => ⟨h.1,Nat.le_trans (Nat.le_of_lt lt) h.2⟩)
    (fun _ h k => by have := h.2; have := k.2; omega)

theorem forget {u z p n tag} (a : Lower bank u z p n tag) : Paths bank u z p n :=
  a.map (fun _ h => h.1)

theorem done : Paths bank 0 0 0 1 := ⟨fun _ => [],fun _ => .stop,by intros; omega⟩

end Diagonal.Choice.Detour.Network

