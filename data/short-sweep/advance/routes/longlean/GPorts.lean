import GWalk

/-!
# Ordered diagonal excursions

A row has a finite list of pieces. Each piece describes one arrival from
below followed by the local events in that excursion. A gap between events
is a request to the layer above, with explicit entry and exit poses. The
empty final event is useful only at the root of the walk. A satisfying
chain consumes its entire trace in order.
-/
namespace SweepLong

abbrev Port := Pose × Pose

def Chain : List Port → Trace → Prop
  | [], s => s = []
  | p::ps, s => ∃ t u, s = t++u ∧ joins p.1 t p.2 = true ∧ Chain ps u

theorem Chain.split {a b : List Port} {s : Trace} (w : Chain (a++b) s) :
    ∃ t u, s = t++u ∧ Chain a t ∧ Chain b u := by
  induction a generalizing s with
  | nil => exact ⟨[],s,rfl,rfl,w⟩
  | cons p a ih =>
    obtain ⟨t,v,rfl,hv,hs⟩ := w
    obtain ⟨l,r,rfl,hl,hr⟩ := ih hs
    exact ⟨t++l,r,(List.append_assoc ..).symm,⟨t,l,rfl,hv,hl⟩,hr⟩

theorem Chain.one {a b : Pose} {s : Trace} (w : Chain [(a,b)] s) :
    joins a s b = true := by
  obtain ⟨t,u,rfl,h,hu⟩ := w
  change u=[] at hu
  simpa [hu] using h

/-- A template may label two clusters. This construction uses rigid placements. -/
structure Pin where
  pos : Pose
  right : Bool
  deriving DecidableEq, Repr

structure Frame where
  base : Int
  left : Int
  right : Int
  deriving DecidableEq, Repr

def Frame.ok (F : Frame) := F.left ≤ F.right ∧ F.left%4 = F.right%4
def Frame.offset (F : Frame) (b : Bool) := if b then F.right else F.left
def Frame.place (F : Frame) (p : Pin) := p.pos.shift F.base (F.offset p.right)
def Pin.step (p : Pin) (b : Bool) : Pin := ⟨advance p.pos b,p.right⟩
theorem Frame.move (F : Frame) (p : Pin) (b : Bool) :
    F.place (p.step b) = advance (F.place p) b := (adv_shift ..).symm

abbrev Request := Pin × Pin
abbrev Recipe := Pin × Bool

def Frame.ports (F : Frame) (q : List Request) : List Port :=
  q.map fun v => (F.place v.1,F.place v.2)

def Frame.events (F : Frame) (r : List Recipe) : Trace :=
  r.map fun e => (F.place e.1,e.2)

inductive Piece where
  | halt (p : Pin)
  | last (p : Pin) (b : Bool)
  | more (p : Pin) (b : Bool) (tail : Piece)
  deriving Repr

def Piece.lower : Piece → Request
  | .halt p => (p,p)
  | .last p b => (p,p.step b)
  | .more p _ r => (p,r.lower.2)

def Piece.holes : Piece → List Request
  | .halt _ | .last .. => []
  | .more p b r => (p.step b,r.lower.1)::r.holes

def Piece.localEvents : Piece → List Recipe
  | .halt _ => []
  | .last p b => [(p,b)]
  | .more p b r => (p,b)::r.localEvents

abbrev Layer := List Piece
def below (l : Layer) := l.map Piece.lower
def above (l : Layer) := l.flatMap Piece.holes
def entries (l : Layer) := l.flatMap Piece.localEvents

/-- The combined trace preserves each component's chronological projections
on every diagonal where the other component is absent. -/
structure Blend (s t u : Trace) : Prop where
  length : u.length = s.length + t.length
  left : ∀ y, line y t=[] → line y u = line y s
  right : ∀ y, line y s=[] → line y u = line y t

theorem Blend.inl (s : Trace) : Blend s [] s := by
  exact ⟨rfl,fun _ _ => rfl,fun _ e => e⟩

theorem Blend.inr (s : Trace) : Blend [] s s := by
  exact ⟨(Nat.zero_add _).symm,fun _ e => e,fun _ _ => rfl⟩

theorem Blend.add {s t u v w z : Trace} (a : Blend s t u) (b : Blend v w z) :
    Blend (s++v) (t++w) (u++z) := by
  constructor
  · simp only [List.length_append,a.length,b.length]
    omega
  · intro y e
    simp only [line_append,List.append_eq_nil_iff] at e
    rw [line_append,line_append,a.left y e.1,b.left y e.2]
  · intro y e
    simp only [line_append,List.append_eq_nil_iff] at e
    rw [line_append,line_append,a.right y e.1,b.right y e.2]

theorem Frame.unit (F : Frame) (p : Pin) (b : Bool) :
    joins (F.place p) [(F.place p,b)] (F.place (p.step b)) = true := by
  simp [joins,F.move]

theorem Piece.fill (F : Frame) (p : Piece) {s : Trace}
    (ok : Chain (F.ports p.holes) s) :
    ∃ t, joins (F.place p.lower.1) t (F.place p.lower.2) = true ∧
        Blend (F.events p.localEvents) s t := by
  induction p generalizing s with
  | halt p =>
    change s=[] at ok
    subst s
    exact ⟨[],by simp [joins,lower],Blend.inl []⟩
  | last p b =>
    change s=[] at ok
    subst s
    exact ⟨_,F.unit p b,Blend.inl _⟩
  | more p b r ih =>
    obtain ⟨t,u,rfl,ht,hu⟩ := ok
    obtain ⟨v,hv,hb⟩ := ih hu
    refine ⟨_,joins_append (F.unit p b) (joins_append ht hv),?_⟩
    exact (Blend.inl [(F.place p,b)]).add ((Blend.inr t).add hb)

theorem fill_layer (F : Frame) (l : Layer) {s : Trace}
    (ok : Chain (F.ports (above l)) s) :
    ∃ t, Chain (F.ports (below l)) t ∧ Blend (F.events (entries l)) s t := by
  induction l generalizing s with
  | nil =>
    change s=[] at ok
    subst s
    exact ⟨[],rfl,Blend.inl []⟩
  | cons p l ih =>
    have eq1 : F.ports (above (p::l)) = F.ports p.holes ++ F.ports (above l) := by
      simp [Frame.ports,above]
    rw [eq1] at ok
    obtain ⟨u,v,rfl,hu,hv⟩ := ok.split
    obtain ⟨t,ht,bt⟩ := p.fill F hu
    obtain ⟨w,hw,bw⟩ := ih hv
    refine ⟨t++w,⟨t,w,rfl,ht,hw⟩,?_⟩
    have eq2 : F.events (entries (p::l)) = F.events p.localEvents ++ F.events (entries l) := by
      simp [Frame.events,entries]
    rw [eq2]
    exact bt.add bw

end SweepLong
