import Arithmetic
import Checkpoints
/-!
Connection from packed moves to physical coordinates. No wraparound is
permitted. Positive terminal counts are required to be strictly away
from the frame boundary. Monotonicity then implies every departure is
strictly inside, before converting a packed displacement to a real move.
-/
namespace Blank16
open StripMotion StripGeometry
abbrev frame := Sixteen.frame
def rule := phase 16 1 (by decide)
def blank : State Nat := ⟨⟨(0,0),(0,1)⟩,fun _=>0⟩
def actual (t : Nat) := run (raw rule.cyclic) blank t
def physical (t : Nat) := run rule.physical blank t

theorem compatible : Sixteen.Compatible rule := by
  intro i h
  change i≤4 at h
  change decide (i%16=1 ∨ i%16=16+1-3)=decide (i=1)
  simp [Nat.mod_eq_of_lt (show i<16 by omega)]
  omega

theorem heads (t : Nat) : (physical t).head=(actual t).head := by
  have e : rule.project blank=blank := by simp [Word.project,blank]
  unfold physical
  rw [←e,←Word.run_project]
  rfl

def vec (d : Nat) : Cell :=
  match d with
  | 0 => (0,1)
  | 1 => (1,0)
  | 2 => (0,-1)
  | _ => (-1,0)

def inside (z : Cell) := -34<z.1 ∧ z.1<33 ∧ -33<z.2 ∧ z.2<34
instance (z) : Decidable (inside z) := by unfold inside;infer_instance

def decode (a : Nat) (z : Cell) :=
  if frame.Inside z then digit a (frame.slot z) else 0

def Valid (k : Nat) : Prop :=
  ∀ z,frame.Inside z→0<digit k (frame.slot z)→inside z

def Image (a : State Nat) (p : Code) : Prop :=
  frame.Inside a.head.loc ∧
  (∃ d,d<4 ∧ a.head.dir=vec d ∧ p.2=32*frame.slot a.head.loc+d) ∧
  a.tape=decode p.1

theorem vec_step :
    (List.range 4).all (fun d=>(List.range 16).all (fun q=>
      decide (turn (rule.cyclic q) (vec d)=vec ((d+turnBy q)%4))))=true :=
  by decide +kernel

theorem label {z : Cell} {d : Nat} (pos : frame.Inside z)
    (hd : d<4) {p : Code} (hp : p.2=32*frame.slot z+d) :
    direction p<4 ∧ turn (rule.cyclic (decode p.1 z)) (vec d)=vec (direction p) := by
  have hslot : p.2/32=frame.slot z := by omega
  have q : value p.1 (p.2/32)=decode p.1 z%16 := by
    rw [low,hslot]
    simp [decode,pos]
  have eq : (d+turnBy (decode p.1 z%16))%4=direction p := by
    unfold direction
    rw [q,hp];omega
  rw [←eq]
  have t:=List.all_eq_true.mp vec_step d (List.mem_range.mpr hd)
  have a:=of_decide_eq_true (List.all_eq_true.mp t (decode p.1 z%16)
    (List.mem_range.mpr (Nat.mod_lt _ (by decide))))
  have m : rule.cyclic (decode p.1 z%16)=rule.cyclic (decode p.1 z) := by
    simp [rule,phase,Word.cyclic]
  rw [m] at a
  exact ⟨by omega,a⟩

theorem location {z : Cell} (hz : inside z) {d : Nat} (hd : d<4) :
    frame.Inside (add z (vec d)) ∧
    32*frame.slot z+offset d-2176=32*frame.slot (add z (vec d))+d := by
  unfold inside at hz
  have DC : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  have table : offset 0=4352 ∧ offset 1=2209 ∧ offset 2=2 ∧ offset 3=2147 := by decide +kernel
  rcases DC with e|e|e|e <;> subst d <;>
    simp only [table.1,table.2.1,table.2.2.1,table.2.2.2,
      frame,Sixteen.frame,Panel.Inside,Panel.slot,add,vec] <;> omega

theorem physical_step {s : State Nat} {t : Nat} (h : Image s (spin start t))
    (bound : t+1<base) (here : inside s.head.loc) :
    Image (step (raw rule.cyclic) s) (spin start (t+1)) := by
  obtain ⟨pos,⟨d,hd,head,enc⟩,tape0⟩:=h
  have ht:=label pos hd enc
  have hh : turn (rule.cyclic (s.tape s.head.loc)) s.head.dir =
      vec (direction (spin start t)) := by rw [tape0,head];exact ht.2
  have eq : compass t/32=frame.slot s.head.loc := by unfold compass;omega
  have loc:=location here ht.1
  refine ⟨?_,⟨_,ht.1,?_,?_⟩,?_⟩
  · simp only [step,raw,hh]
    exact loc.1
  · simp only [step,raw,hh]
  · simp only [step,raw,hh,next,head_move]
    have ee : (spin start t).2/32=frame.slot s.head.loc:=eq
    rw [ee]
    exact loc.2
  · funext z
    simp only [step,raw,write,tape0]
    by_cases iz:frame.Inside z
    · have iff : frame.slot z=frame.slot s.head.loc ↔ z=s.head.loc :=
        ⟨frame.separate iz pos,fun e=>e ▸ rfl⟩
      have r:=raised bound (frame.slot z)
      simp only [eq,iff] at r
      simp only [decode,iz,pos,ite_true]
      unfold tape at r
      rw [r]
      split <;> simp_all
    · have ne : z≠s.head.loc := fun e=>iz (e.symm ▸ pos)
      simp [decode,iz,ne]

theorem bridge {u : Nat} {p : Code} (ok : Done start u p)
    (bound : u<base) (border : Valid p.1) :
    ∀ t,t≤u→Image (actual t) (spin start t) := by
  intro t
  induction t with
  | zero =>
    intro _
    change Image blank start
    exact ⟨by decide,⟨0,by decide,rfl,rfl⟩,by funext z;simp [decode,blank,start,digit]⟩
  | succ t ih =>
    intro lt
    have img:=ih (by omega)
    have use:=used bound lt
    unfold tape at use
    rw [ok.checked] at use
    obtain ⟨d,hd,_,enc⟩:=img.2.1
    rw [show compass t/32=frame.slot (actual t).head.loc by unfold compass;omega] at use
    have good:=border _ img.1 use
    have e : actual (t+1)=step (raw rule.cyclic) (actual t) := run_add _ _ t 1
    rw [e]
    exact physical_step img (by omega) good

theorem endpoint {t : Nat} {p : Code} (ok : Done start t p)
    (bound : t<base) (border : Valid p.1) :
    Image (actual t) p := by
  rw [←ok.checked]
  exact bridge ok bound border t (Nat.le_refl _)

end Blank16
#print axioms Blank16.endpoint
