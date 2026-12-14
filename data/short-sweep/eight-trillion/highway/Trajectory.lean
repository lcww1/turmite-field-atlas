import Std

/-!
# Translated ant paths on a diagonal strip

A point (h,x) denotes the ordinary lattice point (x,h−x). This choice
makes the physical displacement (−2,+2) a decrement of the second
component by two with no change in h. Directions are N, E, S, W.

Departure count, reduced modulo the rule length, is exactly the colour.
A seed is given in raw counts. Only its residues matter for a cyclic rule.
-/
namespace Strip
abbrev Site := Int × Int
abbrev Grid := Site → Nat
abbrev Policy := Nat → Bool

inductive Dir where
  | N | E | S | W
  deriving DecidableEq, Repr
open Dir

structure Pose where
  h : Int
  x : Int
  d : Dir
  deriving DecidableEq, Repr
def Pose.atSite (a : Pose) : Site := (a.h,a.x)
def Pose.shift (a : Pose) (r u : Int) := {a with h := a.h+r, x := a.x+u}
def turn (a : Pose) : Bool → Dir
  | true => match a.d with | N => E | E => S | S => W | W => N
  | false => match a.d with | N => W | W => S | S => E | E => N

def advance (a : Pose) (b : Bool) : Pose :=
  match turn a b with
  | N => ⟨a.h+1,a.x,N⟩
  | E => ⟨a.h+1,a.x+1,E⟩
  | S => ⟨a.h-1,a.x,S⟩
  | W => ⟨a.h-1,a.x-1,W⟩

theorem adv_shift (a : Pose) (b : Bool) (r u : Int) :
    advance (a.shift r u) b = (advance a b).shift r u := by
  rcases a with ⟨h,x,d⟩
  cases d <;> cases b <;> simp [advance,turn,Pose.shift] <;> omega

structure Walk where
  pose : Pose
  board : Grid

def put (g : Grid) (z : Site) : Grid := fun v => g v + if z = v then 1 else 0
def step (f : Policy) (s : Walk) : Walk :=
  ⟨advance s.pose (f (s.board s.pose.atSite)),put s.board s.pose.atSite⟩

def run (f : Policy) (s : Walk) : Nat → Walk
  | 0 => s
  | t+1 => step f (run f s t)

theorem run_add (f : Policy) (s : Walk) (t u : Nat) :
    run f s (t+u) = run f (run f s t) u := by
  induction u with
  | zero => rfl
  | succ u ih =>
    change step f (run f s (t+u)) = step f (run f (run f s t) u)
    rw [ih]

abbrev Event := Pose × Bool
abbrev Trace := List Event
def shift (es : Trace) (r u : Int) := es.map fun e => (e.1.shift r u, e.2)

def joins (a : Pose) (es : Trace) (b : Pose) : Bool :=
  match es with
  | [] => a == b
  | (z,d)::rest => (z==a) && joins (advance z d) rest b

theorem joins_append {s t : Trace} {a b c : Pose} (h : joins a s b = true)
    (k : joins b t c = true) : joins a (s++t) c = true := by
  induction s generalizing a with
  | nil =>
    simp [joins] at h
    exact h.symm ▸ k
  | cons x s ih =>
    simp only [joins,Bool.and_eq_true] at h
    exact Bool.and_eq_true_iff.mpr ⟨h.1, ih h.2⟩

theorem joins_shift {s : Trace} {a b : Pose} (r u : Int) (h : joins a s b = true) :
    joins (a.shift r u) (shift s r u) (b.shift r u) = true := by
  induction s generalizing a with
  | nil =>
    simp [joins] at h
    simp [h,shift,joins]
  | cons x s ih =>
    simp only [joins,Bool.and_eq_true,beq_iff_eq] at h
    simp only [shift,List.map_cons,joins,adv_shift,h.1]
    exact Bool.and_eq_true_iff.mpr ⟨by simp,ih (by rw [← h.1]; exact h.2)⟩

/-- Chronological projection of the trace onto one diagonal. -/
abbrev Row := List (Int × Bool)
def line (h : Int) : Trace → Row
  | [] => []
  | (z,d)::rest => if z.h=h then (z.x,d)::line h rest else line h rest

@[simp] theorem line_append (h : Int) (s t : Trace) :
    line h (s++t) = line h s ++ line h t := by
  induction s with
  | nil => rfl
  | cons x s ih => simp only [List.cons_append,line,ih]; split <;> rfl

theorem line_shift (h r u : Int) (s : Trace) :
    line h (shift s r u) = (line (h-r) s).map (fun a => (a.1+u,a.2)) := by
  induction s with
  | nil => rfl
  | cons e s ih =>
    rw [shift,List.map_cons,line,line,← shift,ih]
    simp only [Pose.shift]
    by_cases he : e.1.h+r=h
    · simp [show e.1.h = h-r by omega]
    · simp [he, show e.1.h ≠ h-r by omega]

def script (x : Int) (r : Row) := (r.filter (fun a => a.1 == x)).map Prod.snd
def before (x : Int) (r : Row) := r.countP fun a => decide (a.1 < x ∧ a.1 % 2 = x % 2)
def upcoming (x : Int) (r : Row) := ∃ a ∈ r, x ≤ a.1 ∧ a.1 % 2 = x % 2

def accepts (f : Policy) (i : Nat) : List Bool → Bool
  | [] => true
  | d::ds => (f i == d) && accepts f (i+1) ds

def readOK (f : Policy) (r : Row) : Prop :=
  ∀ x, accepts f (before x r) (script x r) = true

def compatible (f : Policy) (s : Trace) : Prop := ∀ h, readOK f (line h s)


def playable (f : Policy) (g : Grid) (u : Int) (es : Trace) :=
  ∀ h x, accepts f (g (h,x+u)) (script x (line h es)) = true

theorem projection (h x : Int) (a : Pose) (d : Bool) (es : Trace) :
    script x (line h ((a,d)::es)) =
    if a.atSite = (h,x) then d::script x (line h es) else script x (line h es) := by
  by_cases hh : a.h=h
  · by_cases hx : a.x=x <;> simp [line,hh,hx,script,Pose.atSite]
  · simp [line,hh,Pose.atSite]

theorem put_eq (a : Pose) (g : Grid) (u h x : Int) :
    put g (a.shift 0 u).atSite (h,x+u) =
      g (h,x+u) + if a.atSite=(h,x) then 1 else 0 := by
  simp [put,Pose.atSite,Pose.shift]

theorem advance_ok {f : Policy} {g : Grid} {u : Int} {a : Pose}
    {d : Bool} {es : Trace} (ok : playable f g u ((a,d)::es)) :
    step f ⟨a.shift 0 u,g⟩ =
      ⟨(advance a d).shift 0 u,put g (a.shift 0 u).atSite⟩ ∧
    playable f (put g (a.shift 0 u).atSite) u es := by
  constructor
  · have h := ok a.h a.x
    rw [projection,ite_eq_left (show a.atSite=(a.h,a.x) from rfl),accepts] at h
    have spin := beq_iff_eq.mp (Bool.and_eq_true_iff.mp h).1
    have site : (a.shift 0 u).atSite=(a.h,a.x+u) := by simp [Pose.atSite,Pose.shift]
    simp only [step,site,spin,adv_shift]
  · intro h x
    specialize ok h x
    rw [projection] at ok
    rw [put_eq]
    by_cases h₁ : a.atSite=(h,x)
    · rw [ite_eq_left h₁, accepts] at ok
      rw [ite_eq_left h₁]
      exact (Bool.and_eq_true_iff.mp ok).2
    · simpa [h₁] using ok

def point (b : Pose) : Trace → Nat → Pose
  | [], _ => b
  | e::_, 0 => e.1
  | _::es, i+1 => point b es i

theorem physical {f : Policy} (u : Int) (g : Grid) {a b : Pose} (es : Trace)
    (path : joins a es b = true) (ok : playable f g u es) :
    let s := run f ⟨a.shift 0 u,g⟩ es.length
    s.pose = b.shift 0 u ∧
    (∀ h x, s.board (h,x+u) = g (h,x+u) + (script x (line h es)).length) ∧
    (∀ i ≤ es.length, (run f ⟨a.shift 0 u,g⟩ i).pose = (point b es i).shift 0 u) := by
  induction es generalizing a g with
  | nil =>
    simp [joins] at path
    subst b
    simp [run,line,script]
    rfl
  | cons e es ih =>
    rcases e with ⟨v,d⟩
    simp only [joins,Bool.and_eq_true,beq_iff_eq] at path
    obtain ⟨rfl,hp⟩ := path
    have next := advance_ok ok
    have recd := ih _ hp next.2
    have up (i : Nat) : run f ⟨v.shift 0 u,g⟩ (i+1) =
        run f ⟨(advance v d).shift 0 u,put g (v.shift 0 u).atSite⟩ i := by
      rw [Nat.add_comm,run_add]
      change run f (step f ⟨v.shift 0 u,g⟩) i = _
      rw [next.1]
    simp only [List.length_cons,up]
    refine ⟨recd.1,?_,?_⟩
    · intro h x
      rw [recd.2.1,put_eq,projection]
      split <;> simp [Nat.add_comm,Nat.add_assoc,Nat.add_left_comm]
    · intro i hi
      cases i with
      | zero => rfl
      | succ i => rw [up]; exact recd.2.2 _ (by omega)


/-- The finite seed supplies the count of earlier visits in virtual copies
of the period, only where at least one future visit is possible. -/
noncomputable def initial (es : Trace) (z : Site) : Nat := by
  classical
  exact if upcoming z.2 (line z.1 es) then before z.2 (line z.1 es) else 0

def OnTape (es : Trace) (g : Grid) (u : Int) :=
  ∀ h x, upcoming x (line h es) → g (h,x+u) = before x (line h es)

theorem init_ok (es : Trace) : OnTape es (initial es) 0 := by
  intro h x hh
  simp [initial,hh]

theorem transfer (x : Int) (r : Row) :
    before (x-2) r + (script (x-2) r).length = before x r := by
  induction r with
  | nil => rfl
  | cons a r ih =>
    simp only [before,script,List.countP_cons,List.filter_cons,
               List.length_map,decide_eq_true_eq,beq_iff_eq] at ih ⊢
    repeat' first | split | (try simp only [List.length_cons]); omega

theorem first_visit (x : Int) (r : Row) (ne : script x r ≠ []) : upcoming x r := by
  induction r with
  | nil => exact False.elim (ne rfl)
  | cons a r ih =>
    by_cases ha : a.1=x
    · exact ⟨a,by simp, by omega,by omega⟩
    have h : script x (a::r) = script x r := by simp [script,ha]
    rw [h] at ne
    obtain ⟨c,hc,hc'⟩ := ih ne
    exact ⟨c, List.mem_cons_of_mem _ hc,hc'⟩

theorem next_tape {f : Policy} {g : Grid} {es : Trace} {u : Int}
    (ready : OnTape es g u) (good : compatible f es) :
    playable f g u es := by
  intro h x
  by_cases he : script x (line h es) = []
  · rw [he]; rfl
  rw [ready _ _ (first_visit _ _ he)]
  exact good h x

def origin : Pose := ⟨0,0,N⟩
def endpoint : Pose := ⟨0,-2,N⟩
noncomputable def launch (es : Trace) : Walk := ⟨origin, initial es⟩

theorem period_step {f : Policy} {g : Grid} {es : Trace} {u : Int}
    (ready : OnTape es g u) (good : compatible f es) (path : joins origin es endpoint = true) :
    let state := run f ⟨origin.shift 0 u,g⟩ es.length
    state.pose = origin.shift 0 (u-2) ∧ OnTape es state.board (u-2) := by
  have part := physical u g es path (next_tape ready good)
  constructor
  · rw [part.1]; simp [origin,endpoint,Pose.shift]; omega
  intro h x hx
  have ok : upcoming (x-2) (line h es) := by
    obtain ⟨c,hc,h₁,h₂⟩ := hx
    exact ⟨c,hc,by omega,by omega⟩
  rw [show x+(u-2) = x-2+u by omega,part.2.1,ready h (x-2) ok,transfer]


/-- Absolute coordinates of a grid point are (x,h−x). Bounding h and x
is equivalent to support inside a finite box. -/
def FiniteStart (g : Grid) := ∃ b : Int, ∀ h x, g (h,x) ≠ 0 →
    -b ≤ h ∧ h ≤ b ∧ -b ≤ x ∧ x ≤ b

theorem bounded_lines (es : Trace) :
    ∃ b : Int, ∀ h a, a ∈ line h es → -b ≤ h ∧ h ≤ b ∧ -b ≤ a.1 ∧ a.1 ≤ b := by
  induction es with
  | nil => exact ⟨0, by simp [line]⟩
  | cons e es ih =>
    obtain ⟨b,hb⟩ := ih
    refine ⟨max b (max (max e.1.h (-e.1.h)) (max e.1.x (-e.1.x))),?_⟩
    intro h a ha
    rw [line] at ha
    split at ha
    · rcases List.mem_cons.mp ha with rfl|q
      · dsimp; omega
      · have := hb h a q; omega
    · have := hb h a ha; omega

theorem seed_finite (es : Trace) : FiniteStart (initial es) := by
  obtain ⟨b,hb⟩ := bounded_lines es
  refine ⟨b,?_⟩
  intro h x hz
  by_cases up : upcoming x (line h es)
  · have hh : before x (line h es) ≠ 0 := by simpa [initial,up] using hz
    obtain ⟨a,ha,ha₁,_⟩ := up
    have hu := hb h a ha
    have lo : -b ≤ x := by
      by_cases hlow : -b ≤ x
      · exact hlow
      exfalso; apply hh
      apply List.countP_eq_zero.mpr
      intro i hi
      have := hb h i hi
      simp; omega
    omega
  · simp [initial,up] at hz

def Highway (f : Policy) (g : Grid) (p : Nat) := 0 < p ∧
  ∀ t, (run f ⟨origin,g⟩ (t+p)).pose = (run f ⟨origin,g⟩ t).pose.shift 0 (-2)

theorem blocks {f : Policy} {es : Trace}
    (path : joins origin es endpoint = true) (good : compatible f es) (j : Nat) :
    let u : Int := -2*(j:Int)
    let s := run f (launch es) (j*es.length)
    s.pose=origin.shift 0 u ∧ OnTape es s.board u := by
  induction j with
  | zero => rw [Nat.zero_mul]; exact ⟨rfl,init_ok es⟩
  | succ j ih =>
    rw [Nat.succ_mul,run_add]
    have h := period_step ih.2 good path
    have aux : -2*((↑(j+1) : Int)) = -2*(j:Int)-2 := by omega
    rw [aux]
    generalize he : run f (launch es) (j*es.length) = s at *
    rcases s with ⟨a,g⟩
    have e : a = origin.shift 0 (-2*(j:Int)) := ih.1
    subst a
    exact h

theorem position {f : Policy} {es : Trace}
    (path : joins origin es endpoint = true) (good : compatible f es)
    (j i : Nat) (hi : i ≤ es.length) :
    (run f (launch es) (j*es.length+i)).pose =
    (point endpoint es i).shift 0 (-2*(j:Int)) := by
  rw [run_add]
  have hs := blocks path good j
  generalize he : run f (launch es) (j*es.length) = s at *
  rcases s with ⟨a,g⟩
  have e : a = origin.shift 0 (-2*(j:Int)) := hs.1
  subst a
  exact (physical _ g es path (next_tape hs.2 good)).2.2 i hi

theorem highway {f : Policy} {es : Trace}
    (pos : es.length > 0) (path : joins origin es endpoint = true) (good : compatible f es) :
    Highway f (initial es) es.length := by
  refine ⟨pos,?_⟩
  intro t
  change (run f (launch es) (t+es.length)).pose = (run f (launch es) t).pose.shift 0 (-2)
  let j := t/es.length
  let i := t%es.length
  have h : t=j*es.length+i := by
    rw [Nat.mul_comm,Nat.add_comm]; exact (Nat.mod_add_div t es.length).symm
  have hi : i ≤ es.length := Nat.le_of_lt (Nat.mod_lt _ pos)
  rw [show t+es.length=(j+1)*es.length+i by rw [Nat.succ_mul]; omega,
      position path good _ _ hi, h, position path good _ _ hi]
  simp [Pose.shift]
  <;> omega
end Strip
