import Quartet37
namespace Bypass37
open Quartet37 West Flow Paint Axis
variable {a b : Board} {l : List Pose} {n i j : Nat}

/-- A four-pose square for the southbound gate and an impossible
    predecessor for the northbound gate. No long-route hypothesis. -/
structure Lock (a : Board) : Prop where
  r45 : ¬Quartet37.left (a 45 0)
  l46 : Quartet37.left (a 46 0)
  a1 : Quartet37.left (a 45 1)
  a2 : Quartet37.left (a 46 1)
  a3 : Quartet37.left (a 46 2)
  a4 : Quartet37.left (a 45 2)

theorem square (c : Lock a) :
    F a G=(46,1,1) ∧ F a (46,1,1)=(46,2,0) ∧
    F a (46,2,0)=(45,2,3) ∧ F a (45,2,3)=G := by
  rcases c with ⟨_,_,p,q,r,s⟩
  unfold Quartet37.left at p q r s
  simp [G,F,val,nextPose,p,q,r,s]

theorem sealedUpper (d : Closed a n) (lt : i<n) (c : Lock a) :
    ¬site (orbit a i) 45 1 := by
  have noG : orbit a i≠G := by
    intro eq
    obtain ⟨p,q,r,s⟩ := square c
    have one := predecessor (by unfold legal;decide) s (by decide) eq
    have two := predecessor (by unfold legal;decide) r (by decide) one.2
    have three := predecessor (by unfold legal;decide) q (by decide) two.2
    have four := predecessor (by unfold legal;decide) p (by decide) three.2
    have bad := Quartet37.unique d lt (by omega) (eq.trans four.2.symm)
    omega
  have noN : orbit a i≠(45,1,0) := by
    have r := c.r45
    have t := c.l46
    unfold Quartet37.left at r t
    exact block d lt (x:=46) (p:=(45,0,3)) (by decide)
      (by simp [F,val,nextPose,t]) (by simp [F,val,nextPose,r])
      (by unfold legal;decide) (by decide) (by decide)
  have v := admissible a i
  generalize orbit a i=p at *
  rcases p with ⟨x,y,h⟩
  simp [site,legal,G] at noG noN v ⊢
  omega

theorem neither (r : Reach a H) (t : Trip a b H l) (c : Lock a) (lt : i<l.length) :
    ¬site (orbit a i) 45 1 ∧ ¬site (orbit a i) 45 (-2) := by
  have d := closed r t
  have h := partner d lt
  have z := sealedUpper d (i:=reflIdx l.length i) (by unfold reflIdx;omega) c
  refine ⟨sealedUpper d lt c,?_⟩
  unfold site at z ⊢
  omega

structure Route (a : Board) : Prop where
  avoids : ∀ k, k≤420 → Quartet37.walk a T k ≠ H
  west : Quartet37.walk a T 319=W
  cross : Quartet37.walk a T 420=M

theorem separation (r : Reach a H) (t : Trip a b H l) (c : Lock a)
    (lt : i<l.length) (eq : orbit a i=T) (arc : Route a) :
    orbit a (i+319)=W ∧ i+839<l.length ∧ site (orbit a (i+839)) 43 (-2) ∧
    (∀ k, k<l.length → ¬site (orbit a k) 45 1 ∧ ¬site (orbit a k) 45 (-2)) := by
  have d := closed r t
  have pos : 0<i := by
    cases i with
    | zero => exact False.elim ((by decide : H≠T) eq)
    | succ j => omega
  have h : i+420<l.length := by
    apply Nat.lt_of_not_ge
    intro early
    have e := shift eq (l.length-i)
    rw [show i+(l.length-i)=l.length by omega,d.close] at e
    exact arc.avoids _ (by omega) e.symm
  have z := crossing d (i+420) (by omega) h (by rw [shift eq,arc.cross];rfl)
  have mirror := partner d lt
  rw [show reflIdx l.length i=i+839 by unfold reflIdx;omega,eq] at mirror
  exact ⟨(shift eq 319).trans arc.west,by omega,mirror,fun _ u => neither r t c u⟩

open Histories37
theorem survival : count ⟨true,false,false,false⟩=6 ∧ count ⟨true,true,false,false⟩=3 ∧
    count ⟨true,true,true,false⟩=2 ∧ count ⟨true,true,true,true⟩=1 := by decide +kernel
#print axioms neither
#print axioms separation
#print axioms survival
end Bypass37
