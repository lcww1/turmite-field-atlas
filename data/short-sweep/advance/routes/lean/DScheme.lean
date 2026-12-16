import DPeriod

/-!
# A reusable two-interface construction

The outward block increases the distance between two clusters. The bridge
changes the boundary type. The inward block consumes one increment of
separation, possibly translating the entire upper part sideways as well.
The top cap is used at zero separation. Each pair of inserted blocks adds
its combined number of events to the period.
-/
namespace Diagonal

structure Scheme where
  /-- Nonnegative extra displacement of the right cluster per outward block. -/
  width : Nat
  /-- Common translation after consuming an inward block. -/
  lateral : Int
  sPort : List Request
  uPort : List Request
  floorRow : Layer
  foundation : List Layer
  outward : List Layer
  bridge : List Layer
  inward : List Layer
  cap : List Layer
  floor_ok : rowOK 0 floorRow = true
  floor_port : Frame.ports ⟨0,0,0⟩ (below floorRow) = [(origin,endpoint)]
  floor_line : Frame.row ⟨0,0,0⟩ (entries floorRow) = [(0,false),(0,false),(1,false)]
  foundation_ok : inspect foundation 1 (above floorRow)
    (fixed (Frame.adjustPorts ⟨1+foundation.length,0,0⟩ sPort)) = true
  outward_ok : inspect outward 0 sPort
    (Frame.adjustPorts ⟨outward.length,0,width⟩ sPort) = true
  bridge_ok : inspect bridge 0 sPort
    (Frame.adjustPorts ⟨bridge.length,0,0⟩ uPort) = true
  inward_ok : inspect inward 0 (Frame.adjustPorts ⟨0,0,width⟩ uPort)
    (Frame.adjustPorts ⟨inward.length,lateral,lateral⟩ uPort) = true
  cap_ok : inspect cap 0 (fixed uPort) [] = true

namespace Scheme
def base (P : Scheme) :=
  (entries P.floorRow).length+cost P.foundation+cost P.bridge+cost P.cap
def gain (P : Scheme) := cost P.outward+cost P.inward

def frame (P : Scheme) (h x : Int) (k : Nat) : Frame :=
  ⟨h,x,x+P.width*k⟩

theorem sound (P : Scheme) (h x : Int) (k : Nat) :
    (P.frame h x k).left ≤ (P.frame h x k).right := by
  exact Int.le_add_of_nonneg_right (Int.mul_nonneg (Int.natCast_nonneg _) (Int.natCast_nonneg _))

theorem wider (P : Scheme) (h x d : Int) (k : Nat) :
    (P.frame h x k).plus ⟨d,0,P.width⟩ = P.frame (d+h) x (k+1) := by
  simp [frame,Frame.plus,Int.mul_add]
  omega

theorem same (P : Scheme) (h x d t : Int) (k : Nat) :
    (P.frame h x k).plus ⟨d,t,t⟩ = P.frame (d+h) (t+x) k := by
  simp [frame,Frame.plus,Int.add_assoc]

/-- Consume k units of separation, then attach the cap. -/
theorem back (P : Scheme) {f : Policy} (ext : Extends f) (k : Nat) (h x : Int) :
    Stack f h ((P.frame h x k).ports P.uPort) (cost P.cap+cost P.inward*k) := by
  induction k generalizing h x with
  | zero =>
    have g := extend (n:=0) ext (P.sound h x 0) P.cap_ok (stack_nil _ _)
    rw [Frame.collapse (F:=P.frame h x 0) (by simp [frame])] at g
    simpa [frame] using g
  | succ k ih =>
    let F := P.frame h x k
    have upper : Stack f (0+(P.inward.length:Int)+F.base)
        (F.ports (Frame.adjustPorts ⟨P.inward.length,P.lateral,P.lateral⟩ P.uPort))
        (cost P.cap+cost P.inward*k) := by
      rw [Frame.shift_ports,P.same,Int.zero_add]
      exact ih _ _
    have lower := extend ext (P.sound h x k) P.inward_ok upper
    rw [Frame.shift_ports,P.wider,Int.zero_add,Int.zero_add] at lower
    rw [Nat.mul_succ,show cost P.cap+(cost P.inward*k+cost P.inward) =
      cost P.inward + (cost P.cap+cost P.inward*k) by omega]
    exact lower

theorem across (P : Scheme) {f : Policy} (ext : Extends f) (k : Nat) (h x : Int) :
    Stack f h ((P.frame h x k).ports P.sPort)
      (cost P.bridge+(cost P.cap+cost P.inward*k)) := by
  let F := P.frame h x k
  have upper : Stack f (0+(P.bridge.length:Int)+F.base)
      (F.ports (Frame.adjustPorts ⟨P.bridge.length,0,0⟩ P.uPort)) (cost P.cap+cost P.inward*k) := by
    rw [Frame.shift_ports,P.same,Int.zero_add]
    exact P.back ext k _ _
  have lower := extend ext (P.sound h x k) P.bridge_ok upper
  rw [Int.zero_add] at lower
  exact lower

/-- Insert j outward blocks before closing the remaining separation. -/
theorem out (P : Scheme) {f : Policy} (ext : Extends f) (j k : Nat) (h x : Int) :
    Stack f h ((P.frame h x k).ports P.sPort)
     (cost P.bridge+(cost P.cap+cost P.inward*k)+P.gain*j) := by
  induction j generalizing h x k with
  | zero => simpa using P.across ext k h x
  | succ j ih =>
    let F := P.frame h x k
    have upper : Stack f (0+(P.outward.length:Int)+F.base)
        (F.ports (Frame.adjustPorts ⟨P.outward.length,0,P.width⟩ P.sPort))
        (cost P.bridge+(cost P.cap+cost P.inward*(k+1))+P.gain*j) := by
      rw [Frame.shift_ports,P.wider,Int.zero_add]
      exact ih (k+1) _ _
    have lower := extend ext (P.sound h x k) P.outward_ok upper
    rw [Int.zero_add] at lower
    have eq : cost P.bridge+(cost P.cap+cost P.inward*k)+P.gain*(j+1) =
      cost P.outward + (cost P.bridge+(cost P.cap+cost P.inward*(k+1))+P.gain*j) := by
      rw [Nat.mul_succ,Nat.mul_succ,gain]
      omega
    rw [eq]
    exact lower

theorem built (P : Scheme) {f : Policy} (ext : Extends f) (k : Nat) :
    ∃ s, Witness f (P.base+P.gain*k) s := by
  let F : Frame := ⟨0,0,0⟩
  have good : F.left ≤ F.right := Int.le_refl _
  have upper : Stack f (1+(P.foundation.length:Int)+F.base)
      (F.ports (fixed (Frame.adjustPorts ⟨1+P.foundation.length,0,0⟩ P.sPort)))
      (cost P.bridge+cost P.cap+P.gain*k) := by
    rw [Frame.collapse (F:=F) rfl,Frame.shift_ports]
    simpa [frame,F,Frame.plus] using P.out ext k 0 (1+P.foundation.length) 0
  have lower := extend ext good P.foundation_ok upper
  obtain ⟨s,⟨chain,len,comp,_⟩,floor⟩ := add_row ext good P.floor_ok lower
  rw [P.floor_port] at chain
  rw [P.floor_line] at floor
  have pos : (entries P.floorRow).length=3 := by
    have a := congrArg List.length P.floor_line
    simpa [Frame.row] using a
  unfold base
  exact ⟨s,⟨by omega,by omega,chain.one,comp,floor⟩⟩

theorem family (P : Scheme) {n : Nat} {f : Policy} (hn : 0<n) (ext : Extends f)
    (periodic : ∀ i, f i = f (i%n)) (k : Nat) :
    Realises f n (P.base+P.gain*k) := by
  obtain ⟨_,ok⟩ := P.built ext k
  exact ok.realises hn periodic
end Scheme

/-- A complete finite stack with a single ground row. Used for the two
initial periods of each series and any additional finite examples. -/
structure Single where
  floorRow : Layer
  rest : List Layer
  floor_ok : rowOK 0 floorRow=true
  floor_port : Frame.ports ⟨0,0,0⟩ (below floorRow) = [(origin,endpoint)]
  floor_line : Frame.row ⟨0,0,0⟩ (entries floorRow) = [(0,false),(0,false),(1,false)]
  rest_ok : inspect rest 1 (above floorRow) []=true

def Single.period (C : Single) := (entries C.floorRow).length+cost C.rest

theorem Single.built (C : Single) {f : Policy} (ext : Extends f) :
    ∃ s, Witness f C.period s := by
  let F : Frame := ⟨0,0,0⟩
  have good : F.left ≤ F.right := Int.le_refl _
  have lower := extend (n:=0) ext good C.rest_ok (stack_nil _ _)
  obtain ⟨s,⟨chain,len,comp,_⟩,floor⟩ := add_row ext good C.floor_ok lower
  rw [C.floor_port] at chain
  rw [C.floor_line] at floor
  have pos : (entries C.floorRow).length=3 := by
    have a := congrArg List.length C.floor_line
    simpa [Frame.row] using a
  unfold period
  exact ⟨s,⟨by omega,by omega,chain.one,comp,floor⟩⟩

theorem Single.realises (C : Single) {n : Nat} {f : Policy} (hn : 0<n) (ext : Extends f)
    (periodic : ∀ i, f i = f (i%n)) : Realises f n C.period := by
  obtain ⟨_,ok⟩ := C.built ext
  exact ok.realises hn periodic
end Diagonal
