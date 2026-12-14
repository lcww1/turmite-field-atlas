import Circuit
/-!
A schedule is a list of packets. Within each packet complete all-left
loops and the number of returns of the small circuit may depend on the
parameters. Packet durations are quadratic, right-turn counts affine.
-/
namespace Cubic
open StripMotion StripGeometry

structure Quad where
  c : Nat
  u : Nat
  v : Nat
  uu : Nat
  uv : Nat
  vv : Nat
deriving DecidableEq

namespace Quad
def zero : Quad := ⟨0,0,0,0,0,0⟩
def plus (a b : Quad) : Quad :=
  ⟨a.c+b.c,a.u+b.u,a.v+b.v,a.uu+b.uu,a.uv+b.uv,a.vv+b.vv⟩
def times (a b : Line) : Quad :=
  ⟨a.c*b.c,a.c*b.u+a.u*b.c,a.c*b.v+a.v*b.c,
    a.u*b.u,a.u*b.v+a.v*b.u,a.v*b.v⟩
def eval (a : Quad) (u v : Nat) :=
  a.c+a.u*u+a.v*v+a.uu*u*u+a.uv*u*v+a.vv*v*v
@[simp] theorem zero_eval (u v) : zero.eval u v=0 := by simp [eval,zero]
@[simp] theorem plus_eval (a b : Quad) (u v) :
    (a.plus b).eval u v=a.eval u v+b.eval u v := by
  simp only [eval,plus];grind
@[simp] theorem times_eval (a b : Line) (u v) :
    (times a b).eval u v=a.eval u v*b.eval u v := by
  simp only [eval,times,Line.eval];grind

end Quad

structure Packet where
  copies : Line
  pulses : List Pulse

namespace Packet
variable (p : Packet)

def apply (n : Line) (s : Scene) : Option Scene :=
  match verify n p.copies p.pulses s with
  | none => none
  | some t =>
    if p.copies=Line.fix 1 then some t
    else if decide (t.pose=s.pose) && registered s.grid &&
           decide (patch (delta n (Line.fix 1)) square s.grid=some t.grid) then
      (patch (delta (Line.fix 0) p.copies) square s.grid).map (Scene.mk s.pose)
    else none

def length := Quad.times p.copies (duration p.pulses)
def nr := p.copies.times (count p.pulses)

theorem sound {n : Line} {s t : Scene} (n4 : 4≤n.c) (ok : p.apply n s=some t) (u v : Nat) :
    Link (n.eval u v) u v 0 s t (p.length.eval u v) (p.nr.eval u v) := by
  simp only [length,nr,Quad.times_eval,Line.times_eval]
  unfold apply at ok
  split at ok <;> try contradiction
  rename_i f hf
  split at ok
  · rename_i h
    have lt : 0 < p.copies.eval u v := by simp [h]
    have single:=verify_sound n4 lt hf
    have e:=Option.some.inj ok
    subst t
    simpa only [h,Line.fix_eval,Nat.one_mul] using single
  split at ok <;> try contradiction
  rename_i valid
  simp only [Bool.and_eq_true,decide_eq_true_eq] at valid
  obtain ⟨⟨closed,reg⟩,test⟩:=valid
  obtain ⟨q,after,eq⟩:=Option.map_eq_some_iff.mp ok
  subst t
  apply cycle p.copies test reg _ after
  intro h bound
  rw [show (Scene.mk s.pose f.grid)=f by rw [←closed]]
  exact verify_sound n4 bound hf

end Packet

def schedule (n : Line) : List Packet → Scene → Option Scene
  | [],s => some s
  | p::l,s => (p.apply n s).bind (schedule n l)

def moves : List Packet → Quad
  | [] => Quad.zero
  | p::l => p.length.plus (moves l)

def turnsUsed : List Packet → Line
  | [] => Line.fix 0
  | p::l => p.nr.plus (turnsUsed l)

def Across (n : Line) (s t : Scene) (d : Quad) (c : Line) :=
  ∀ u v, Link (n.eval u v) u v 0 s t (d.eval u v) (c.eval u v)

theorem schedule_sound {n : Line} {s t : Scene} {l : List Packet}
    (n4 : 4≤n.c) (ok : schedule n l s=some t) :
    Across n s t (moves l) (turnsUsed l) := by
  intro u v
  induction l generalizing s with
  | nil =>
    simp [schedule] at ok
    subst t
    simpa [moves,turnsUsed] using Link.id (n:=n.eval u v) (u:=u) (v:=v) (h:=0) s
  | cons p l ih =>
    simp only [schedule,Option.bind_eq_some_iff] at ok
    obtain ⟨m,valid,rest⟩:=ok
    simpa only [moves,turnsUsed,Quad.plus_eval,Line.plus_eval] using
      (p.sound n4 valid u v).seq (ih rest)

theorem certify {n : Line} {s t : Scene} {d : Quad} {c : Line} (l : List Packet)
    (ok : 4≤n.c ∧ schedule n l s=some t ∧ moves l=d ∧ turnsUsed l=c) :
    Across n s t d c := by
  rw [←ok.2.2.1,←ok.2.2.2]
  exact schedule_sound ok.1 ok.2.1

theorem Across.seq {n : Line} {s t w : Scene} {d q : Quad} {c a : Line}
    (p : Across n s t d c) (e : Across n t w q a) :
    Across n s w (d.plus q) (c.plus a) := by
  intro u v
  rw [Line.plus_eval,Quad.plus_eval]
  exact (p u v).seq (e u v)

end Cubic
#print axioms Cubic.certify
