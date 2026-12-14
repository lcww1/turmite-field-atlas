import Digits
/-! Soundness of a whole list of events, including all read indices and lengths. -/
namespace Cubic
open StripGeometry StripMotion

structure Scene where
  pose : Pose
  grid : Grid
deriving DecidableEq

def Scene.has (s : Scene) (n u v h : Nat) (a : State Nat) :=
  a.head=s.pose ∧ Matches n u v h s.grid a.tape

def Link (n u v h : Nat) (s t : Scene) (d c : Nat) : Prop :=
  ∀ a,s.has n u v h a → ∃ b,Trip (turns n) a d b c ∧ t.has n u v h b

variable {n u v h d c e b : Nat} {s t w : Scene}

theorem Link.seq (a : Link n u v h s t d c) (f : Link n u v h t w e b) :
    Link n u v h s w (d+e) (c+b) := by
  intro x hx
  obtain ⟨y,p,hy⟩:=a x hx
  obtain ⟨z,q,hz⟩:=f y hy
  exact ⟨z,p.thenDo q,hz⟩

theorem Link.id (s : Scene) : Link n u v h s s 0 0 :=
  fun x hx=>⟨x,.empty x,hx⟩

structure Pulse where
  q : Line
  j : Nat
  r : Bool

namespace Pulse
variable (a : Pulse)
def duration : Line := (a.q.times 4).plus (Line.fix (a.j+a.r.toNat))
def ls (i : Nat) := a.q.plus (Line.fix (decide (i<a.j)).toNat)
def rs (i : Nat) := right a.j i a.r
def dl (i : Nat) : Line := (a.ls i).plus (Line.fix (a.rs i).toNat)
def watch (n t : Line) (g : Grid) (z : Cell) (i : Nat) :=
  safe n t (g.read z) (a.ls i) (ring z) z (a.rs i)

@[simp] theorem dl_eval (i u v) :
    (a.dl i).eval u v=gain (a.q.eval u v) a.j i a.r := by
  simp [dl,gain,left,rs,ls]

@[simp] theorem duration_eval (u v) :
    a.duration.eval u v=4*a.q.eval u v+a.j+a.r.toNat := by
  simp [duration]
  omega

def updated (s : Scene) : Scene :=
  let p:=s.pose
  let g:=s.grid.increase p.loc (a.dl 0)
  let f:=g.increase (L p).loc (a.dl 1)
  let j:=f.increase (L (L p)).loc (a.dl 2)
  ⟨target p a.j a.r,j.increase (L (L (L p))).loc (a.dl 3)⟩

def accepts (n t : Line) (s : Scene) : Bool :=
  let p:=s.pose
  let g:=s.grid.increase p.loc (a.dl 0)
  let f:=g.increase (L p).loc (a.dl 1)
  let j:=f.increase (L (L p)).loc (a.dl 2)
  decide (a.j<4) && decide (Distinct p) &&
  a.watch n t s.grid p.loc 0 && a.watch n t s.grid (L p).loc 1 &&
  a.watch n t s.grid (L (L p)).loc 2 && a.watch n t s.grid (L (L (L p))).loc 3 &&
  s.grid.fits p.loc (a.dl 0) && g.fits (L p).loc (a.dl 1) &&
  f.fits (L (L p)).loc (a.dl 2) && j.fits (L (L (L p))).loc (a.dl 3)

theorem sound {n t : Line} (n4 : 4≤n.c) (bound : h<t.eval u v)
    (ok : a.accepts n t s=true) :
    Link (n.eval u v) u v h s (a.updated s) (a.duration.eval u v) a.r.toNat := by
  simp only [accepts,Bool.and_eq_true] at ok
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨j,d⟩,e0⟩,e1⟩,e2⟩,e3⟩,f0⟩,f1⟩,f2⟩,f3⟩:=ok
  intro start hs
  rcases start with ⟨p,g⟩
  obtain ⟨rfl,k⟩:=hs
  have valid (z i) (e : a.watch n t s.grid z i=true) :
      Reads (turns (n.eval u v)) z (g z) (left (a.q.eval u v) a.j i) (right a.j i a.r) := by
    obtain ⟨q,qh,_⟩:=k z
    simpa only [ls,Line.plus_eval,Line.fix_eval,left,rs] using safe_sound n4 e bound qh
  have step0:=event (of_decide_eq_true j) (of_decide_eq_true d) g
    (valid _ _ e0) (valid _ _ e1) (valid _ _ e2) (valid _ _ e3)
  rw [duration_eval]
  refine ⟨_,step0,rfl,?_⟩
  have k':=(((k.push f0).push f1).push f2).push f3
  simpa only [dl_eval,fourGain,four,updated] using k'

end Pulse

def duration : List Pulse → Line
  | [] => Line.fix 0
  | a::rest => a.duration.plus (duration rest)

def count : List Pulse → Nat
  | [] => 0
  | a::rest => a.r.toNat + count rest

def verify (n t : Line) : List Pulse → Scene → Option Scene
  | [],s => some s
  | a::rest,s =>
    if a.accepts n t s then verify n t rest (a.updated s) else none

theorem verify_sound {n r : Line} {l : List Pulse} (n4 : 4≤n.c) (bound : h<r.eval u v)
    (ok : verify n r l s=some t) :
    Link (n.eval u v) u v h s t ((duration l).eval u v) (count l) := by
  induction l generalizing s with
  | nil =>
    simp [verify] at ok
    subst t
    simpa [duration,count] using Link.id (n:=n.eval u v) (u:=u) (v:=v) (h:=h) s
  | cons a rest ih =>
    simp only [verify] at ok
    split at ok <;> try contradiction
    rename_i valid
    simpa only [duration,Line.plus_eval,count] using (a.sound n4 bound valid).seq (ih ok)

end Cubic
#print axioms Cubic.verify_sound
