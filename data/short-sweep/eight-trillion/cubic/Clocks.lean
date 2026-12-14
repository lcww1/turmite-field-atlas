import Start
import Step0
import Step1
import End0
import End1
import Joins
/-!
Assemble the repeating schedule. At stage j=20+e+2u there remain
v=k−j transitions. Parity e determines which of the two alternating
steps or final schedules is required.
-/
namespace Cubic
open StripGeometry StripMotion
set_option maxRecDepth 100000
set_option maxHeartbeats 80000000

def size (k : Nat) := 6*k+3
def early (k : Nat) := 960*k*k+1920*k+3052
def middle (k : Nat) := 48*k*k+96*k+144
def late (k : Nat) := 24*k*k+120*k+2012
def clock (k : Nat) := 48*k*k*k+120*k*k+264*k+2184
def number (k : Nat) := 16*k*k+32*k+396

def enter (e : Bool) : Scene := if e then Step1.s0 else Step0.s0
def leave (e : Bool) : Scene := if e then Step1.last else Step0.last
def startEnd (e : Bool) : Scene := if e then End1.s0 else End0.s0
def finish (e : Bool) : Scene := if e then End1.last else End0.last
def gap (e : Bool) (u v : Nat) := 20+e.toNat+2*u+v
def At (e : Bool) (u v : Nat) (s : State Nat) :=
  match v with
  | 0 => (startEnd e).has (size (gap e u 0)) u 0 0 s
  | v+1 => (enter e).has (size (gap e u (v+1))) u v 0 s

def Ended (k : Nat) (s : State Nat) :=
   ∃ (e : Bool) (u : Nat),(finish e).has (size k) u 0 0 s

theorem zeroStart : Start.s0=⟨beginPose,Grid.zero⟩ := by decide +kernel
theorem immediate : test ⟨123,0,0⟩ Start.last Z Z End0.s0 Z Z=true := by decide +kernel
theorem more : test ⟨129,0,6⟩ Start.last Y' Z Step0.s0 Z Y=true := by decide +kernel
theorem final0 : test ⟨129,12,0⟩ Step0.last X Z End1.s0 X Z=true := by decide +kernel
theorem final1 : test ⟨135,12,0⟩ Step1.last X Z End0.s0 X' Z=true := by decide +kernel
theorem next0 : test ⟨135,12,6⟩ Step0.last X Y' Step1.s0 X Y=true := by decide +kernel
theorem next1 : test ⟨141,12,6⟩ Step1.last X Y' Step0.s0 X' Y=true := by decide +kernel

theorem entry (u : Nat) :
    ∃ a, Trip (turns (size (20+u))) blank (early (20+u)) a (320*(20+u)+542) ∧
      At false 0 u a := by
  have p:=Start.verified u 0
  simp only [Start.modulus,Line.eval,Quad.eval] at p
  rw [show 123+6*u+0*0=size (20+u) by unfold size;omega,
      show 425452+40320*u+0*0+960*u*u+0*u*0+0*0*0=early (20+u) by unfold early;grind,
      show 6942+320*u+0*0=320*(20+u)+542 by omega,zeroStart] at p
  obtain ⟨a,e,h⟩:=p blank ⟨rfl,Matches.blank _ _ _⟩
  refine ⟨a,e,?_⟩
  cases u with
  | zero => exact transfer immediate 0 0 h
  | succ u =>
    have adj : (Line.mk 129 0 6).eval 0 u=size (20+(u+1)) := by unfold size Line.eval;dsimp;omega
    have t:=transfer (a:=a) more 0 u
    rw [adj] at t
    simpa [At,enter,Y',Y,Z,Line.eval,Line.fix,gap,size,Nat.add_comm,Nat.add_left_comm,
      Nat.add_assoc] using t (by simpa [Y',Z,Line.eval,Line.fix,Nat.add_comm] using h)

theorem shift {a : State Nat} (e : Bool) (u v : Nat)
    (old : (leave e).has (size (gap e u (v+1))) u v 0 a) :
    At (!e) (u+e.toNat) v a := by
  cases e <;> cases v
  · have t:=transfer (a:=a) final0 u 0
    simp [At,startEnd,leave,X,Z,Line.eval,Line.fix,gap,size] at t old ⊢
    grind
  · rename_i v
    have t:=transfer (a:=a) next0 u v
    simp [At,enter,leave,X,Y,Y',Line.eval,gap,size] at t old ⊢
    grind
  · have t:=transfer (a:=a) final1 u 0
    simp [At,startEnd,leave,X,X',Z,Line.eval,Line.fix,gap,size] at t old ⊢
    grind
  · rename_i v
    have t:=transfer (a:=a) next1 u v
    simp [At,enter,leave,X,X',Y,Y',Line.eval,gap,size] at t old ⊢
    grind

theorem transition (e : Bool) (u v : Nat) :
    Link (size (gap e u (v+1))) u v 0 (enter e) (leave e)
      (middle (gap e u (v+1))) (16*gap e u (v+1)+24) := by
  cases e
  · have t:=Step0.verified u v
    simp only [gap,enter,leave,Step0.modulus,size,middle,Quad.eval,Line.eval,
      Bool.toNat_false,Bool.false_eq_true,ite_false] at t ⊢
    grind
  · have t:=Step1.verified u v
    simp only [gap,enter,leave,Step1.modulus,size,middle,Quad.eval,Line.eval,
      Bool.toNat_true,ite_true] at t ⊢
    grind

theorem lastRun (e : Bool) (u : Nat) :
    Link (size (gap e u 0)) u 0 0 (startEnd e) (finish e)
      (late (gap e u 0)) (8*gap e u 0+334) := by
  cases e
  · have t:=End0.verified u 0
    simp only [gap,startEnd,finish,End0.modulus,size,late,Quad.eval,Line.eval,
      Bool.toNat_false,Bool.false_eq_true,ite_false] at t ⊢
    grind
  · have t:=End1.verified u 0
    simp only [gap,startEnd,finish,End1.modulus,size,late,Quad.eval,Line.eval,
      Bool.toNat_true,ite_true] at t ⊢
    grind

theorem assemble (v : Nat) {e : Bool} {u k : Nat} (g : k=gap e u v)
    {a : State Nat} (h : At e u v a) :
    ∃ b,Trip (turns (size k)) a (v*middle k+late k) b
      (v*(16*k+24)+(8*k+334)) ∧ Ended k b := by
  induction v generalizing a e u with
  | zero =>
    subst k
    obtain ⟨b,t,r⟩:=lastRun e u a h
    exact ⟨b,by simpa using t,e,u,r⟩
  | succ v ih =>
    obtain ⟨b,t,r⟩:=transition e u v a h
    have gg : k=gap (!e) (u+e.toNat) v := by
      unfold gap at *
      cases e <;> simp at * <;> omega
    obtain ⟨c,l,m⟩:=ih gg (shift e u v r)
    rw [←g] at t
    rw [show (v+1)*middle k+late k=middle k+(v*middle k+late k) by grind,
        show (v+1)*(16*k+24)+(8*k+334)=(16*k+24)+(v*(16*k+24)+(8*k+334)) by grind]
    exact ⟨c,t.thenDo l,m⟩

theorem unbounded (k : Nat) (k20 : 20≤k) :
    ∃ b,Trip (turns (size k)) blank (clock k) b (number k) ∧ Ended k b := by
  obtain ⟨a,p,h⟩:=entry (k-20)
  have g : k=gap false 0 (k-20) := by simp [gap];omega
  obtain ⟨b,q,r⟩:=assemble _ g h
  have e : k=20+(k-20) := by omega
  rw [←e] at p
  have duration : early k + ((k-20)*middle k+late k)=clock k := by
    unfold early middle late clock
    generalize k-20 = v at *
    grind
  have count : 320*k+542 + ((k-20)*(16*k+24)+(8*k+334))=number k := by
    unfold number
    generalize k-20 = v at *
    grind
  rw [←duration,←count]
  exact ⟨b,p.thenDo q,r⟩
end Cubic
#print axioms Cubic.unbounded
