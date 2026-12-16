import Volume
/-!
A raw departure count uses one byte. We prove replay correctness only
for accepted traversals, with no carries and no step beyond the panel.
This is a column-major generalisation of the earlier square checker.
-/
namespace StripMotion
open StripGeometry
structure Panel where
  west : Int
  south : Int
  width : Nat
  height : Nat

namespace Panel
variable (c : Panel)
def Inside (z : Cell) := c.west≤z.1 ∧ z.1<c.west+c.width ∧ c.south≤z.2 ∧ z.2<c.south+c.height
instance (z : Cell) : Decidable (c.Inside z) := by unfold Inside; infer_instance

def slot (z : Cell) := (z.2-c.south).toNat+c.height*(z.1-c.west).toNat

theorem separate {z y : Cell} (hz : c.Inside z) (hy : c.Inside y) (e : c.slot z=c.slot y) :
    z=y := by
  unfold Inside at hz hy
  unfold slot at e
  have left : (z.2-c.south).toNat<c.height := by omega
  have right : (y.2-c.south).toNat<c.height := by omega
  have dx := congrArg (fun a : Nat => a%c.height) e
  have dy := congrArg (fun a : Nat => a/c.height) e
  simp [Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt left,Nat.mod_eq_of_lt right] at dx
  have pos : 0 < c.height := by omega
  simp [Nat.add_mul_div_left _ _ pos,Nat.div_eq_of_lt left,Nat.div_eq_of_lt right] at dy
  exact Prod.ext (by omega) (by omega)

def digit (code i : Nat) := (code / 256^i)%256

theorem digit_bump (code i j : Nat) (h : digit code i < 255) :
    digit (code+256^i) j=if j=i then digit code i+1 else digit code j := by
  unfold digit at *
  induction i generalizing j code with
  | zero =>
    cases j with
    | zero => simp;omega
    | succ j =>
      simp only [Nat.pow_zero,Nat.pow_succ',←Nat.div_div_eq_div_mul,Nat.succ_ne_zero,ite_false] at *
      rw [show (code+1)/256=code/256 by simp at h;omega]
  | succ i ih =>
    rw [Nat.pow_succ',←Nat.div_div_eq_div_mul] at h
    cases j with
    | zero => simp [Nat.pow_succ']
    | succ j =>
      simp only [Nat.pow_succ',←Nat.div_div_eq_div_mul,Nat.succ.injEq]
      rw [Nat.add_mul_div_left _ _ (by omega),ih _ _ h]

end Panel
namespace Triangle
/-- LLRLRRLLL. -/
def literal : Word := ⟨9,by decide,fun i => decide (i=2 ∨ i=4 ∨ i=5)⟩
def w := raw literal.cyclic
def field : Panel := ⟨-48,-248,300,480⟩
def label (u i : Nat) := (u >>> (8*i))%256
def update (u i : Nat) := u+(1 <<< (8*i))
def decode (u : Nat) (z : Cell) := if field.Inside z then label u (field.slot z) else 0
def whereAt (i : Nat) : Cell := ((i/480 : Nat)-(48:Int),(i%480 : Nat)-(248:Int))
def direction (d : Nat) : Cell :=
  if d%4=0 then (0,1) else if d%4=1 then (1,0) else if d%4=2 then (0,-1) else (-1,0)
def face (d x : Nat) := (d+(if x%9=2 ∨ x%9=4 ∨ x%9=5 then 1 else 3))%4
def move (i h : Nat) := if h=0 then i+1 else if h=1 then i+480 else if h=2 then i-1 else i-480
def guard (i : Nat) := 480≤i ∧ i<143520 ∧ 0<i%480 ∧ i%480<479

structure Point where
  i : Nat
  d : Nat
  u : Nat
  gain : Nat
deriving DecidableEq

def inflate (s : Point) : State Nat := ⟨⟨whereAt s.i,direction s.d⟩,decode s.u⟩
def replay (ok : Cell → Bool) : Nat → Nat → Nat → Nat → Nat → Option Point
  | 0,i,d,u,q => some ⟨i,d,u,q⟩
  | n+1,i,d,u,q =>
    if ((i<480) || (i>=143520) || (i%480=0) || (i%480=479) || (label u i >= 255) ||
        !(ok (whereAt i))) then none else
      let h:=face d (label u i)
      replay ok n (move i h) h (update u i) (q+(if label u i=0 then 1 else 0))

theorem label_eq (u i : Nat) : label u i=Panel.digit u i := by
  simp only [label,Panel.digit,Nat.shiftRight_eq_div_pow,Nat.pow_mul]

theorem writeOne (i u : Nat) (hi : guard i) (hv : label u i < 255) :
    decode (update u i)=write (decode u) (whereAt i) (label u i+1) := by
  have inside : field.Inside (whereAt i) := by
    unfold guard at hi
    simp [Panel.Inside,field,whereAt];omega
  have slot : field.slot (whereAt i)=i := by
    simp [Panel.slot,field,whereAt];omega
  funext z
  unfold write decode
  by_cases h : field.Inside z
  · have iff : field.slot z=i ↔ z=whereAt i :=
      ⟨fun e => field.separate h inside (e.trans slot.symm),fun e=>e.symm ▸ slot⟩
    rw [label_eq] at hv
    simp only [h,ite_true,←iff,label_eq,update,Nat.shiftLeft_eq,Nat.pow_mul,Nat.one_mul]
    exact Panel.digit_bump u i _ hv
  · have ne : z≠whereAt i := by
      intro e;subst z;exact h inside
    simp [ne,h]

theorem whereMove (i h : Nat) (hi : guard i) (hh : h<4) :
    whereAt (move i h) = add (whereAt i) (direction h) := by
  unfold guard at hi
  have : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases this with rfl|rfl|rfl|rfl <;>
    simp [whereAt,move,add,direction,Prod.ext_iff] <;> omega

theorem faceTurn (d x : Nat) :
    direction (face d x)= turn (literal.cyclic x) (direction d) := by
  have h : d%4=0 ∨ d%4=1 ∨ d%4=2 ∨ d%4=3 := by omega
  unfold face
  simp only [Word.cyclic,literal]
  split <;> rename_i eq <;> rw [←Nat.mod_add_mod] <;>
    rcases h with h|h|h|h <;> simp [eq,direction,turn,h]

theorem advance (i d u q j : Nat) (hi : guard i) (hv : label u i < 255) :
    let h:=face d (label u i)
    step w (inflate ⟨i,d,u,q⟩)=inflate ⟨move i h,h,update u i,j⟩ ∧
    charge (inflate ⟨i,d,u,q⟩) = if label u i=0 then 1 else 0 := by
  have inside : field.Inside (whereAt i) := by
    unfold guard at hi
    simp [Panel.Inside,field,whereAt];omega
  have slot : field.slot (whereAt i)=i := by
    simp [Panel.slot,field,whereAt];omega
  have atHead : decode u (whereAt i)=label u i := by simp [decode,inside,slot]
  have turn_eq:=faceTurn d (label u i)
  have pose:=whereMove i (face d (label u i)) hi (Nat.mod_lt _ (by decide))
  simp only [step,w,inflate,raw,atHead,pose,turn_eq,writeOne _ _ hi hv,charge,and_self]

theorem valid {ok : Cell → Bool} {n i d u q : Nat} {t : Point}
    (good : replay ok n i d u q =some t) :
    run w (inflate ⟨i,d,u,q⟩) n=inflate t ∧
    fresh w (inflate ⟨i,d,u,q⟩) n + q = t.gain ∧
    Within w (fun z => ok z=true) (inflate ⟨i,d,u,q⟩) n := by
  induction n generalizing i d u q with
  | zero =>
    simp [replay] at good
    subst t
    exact ⟨rfl,by simp [fresh],fun i hi=>by omega⟩
  | succ n ih =>
    rw [replay] at good
    split at good <;> try contradiction
    rename_i hi
    simp at hi
    have g : guard i := by unfold guard;omega
    have p : label u i < 255 := by omega
    have a := advance i d u q (q+(if label u i=0 then 1 else 0)) g p
    obtain ⟨eq,cost,within⟩ := ih good
    constructor
    · rw [run,a.1];exact eq
    constructor
    · rw [fresh,a.1,a.2];omega
    · intro j hj
      cases j with
      | zero => exact hi.2
      | succ j => rw [run,a.1];exact within _ (by omega)

structure Goes (s t : Point) (n : Nat) : Prop where
  eq : run w (inflate s) n=inflate t
  cost : fresh w (inflate s) n+s.gain=t.gain

theorem checked {s t : Point} {n : Nat}
    (ok : replay (fun _ => true) n s.i s.d s.u s.gain=some t) :
    Goes s t n := ⟨(valid ok).1,(valid ok).2.1⟩

theorem append {s t u : Point} {n m : Nat} (e : Goes s t n) (f : Goes t u m) :
    Goes s u (n+m) := by
  constructor
  · rw [run_add,e.eq,f.eq]
  · rw [fresh_append,e.eq]; have:=e.cost;have:=f.cost;omega

def start : Point := ⟨23288,0,0,0⟩
theorem blank : inflate start=blankWalk := by
  unfold blankWalk inflate start
  congr 1
  funext y
  simp [decode,label,Nat.shiftRight_eq_div_pow]
end Triangle
end StripMotion
#print axioms StripMotion.Triangle.valid
