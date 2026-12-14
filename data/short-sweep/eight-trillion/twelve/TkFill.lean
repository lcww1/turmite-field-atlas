import TkExtents
import TkCorners
/-! Monotonicity of the visited rectangle and an all-times limit for its fill. -/
namespace Blank12
set_option maxRecDepth 16384

def Box.capacity (b : Box) := b.width.toNat*b.height.toNat

theorem nested {b c : Box} {t i : Nat} (f : Exact t b) (g : Exact i c) (le : t≤i) :
    b.capacity≤c.capacity := by
  obtain ⟨a,lo,w⟩:=f.west
  obtain ⟨d,di,e⟩:=f.east
  obtain ⟨s,si,p⟩:=f.south
  obtain ⟨n,ni,q⟩:=f.north
  have left:=(g.covers a (by omega)).1
  have right:=(g.covers d (by omega)).2.1
  have low:=(g.covers s (by omega)).2.2.1
  have high:=(g.covers n (by omega)).2.2.2
  unfold Box.capacity Box.width Box.height
  exact Nat.mul_le_mul (by omega) (by omega)

theorem spans (j : Nat) :
    (box0.grow j).capacity=16*(j*j)+716*j+8010 := by
  have w : (box0.grow j).width.toNat=4*j+90 := by
    simp only [Box.grow,box0,Box.width];omega
  have h : (box0.grow j).height.toNat=4*j+89 := by
    simp only [Box.grow,box0,Box.height];omega
  rw [Box.capacity,w,h];grind

def full :=
  ∀ m : Nat, ∃ a,0<a ∧ ∀ i,a≤i→
    ∃ b,Exact i b ∧ 0<b.capacity ∧
    m*b.capacity<m*area i+b.capacity ∧ m*area i<m*b.capacity+b.capacity

namespace Input
variable (h : Input)
include h

theorem box_exists (t : Nat) (low : arrival≤t) : ∃ b,Exact t b := by
  obtain ⟨j,a,b⟩:=witness.index 0 0 (t-arrival)
  rw [elapsed] at a b
  have m : t0 j≤t:=by unfold t0;omega
  have n : t<t0 (j+1):=by unfold t0;omega
  have c:=h.boxLaw j
  by_cases t<t1 j
  · exact ⟨_,c.step0 t m (by omega)⟩
  by_cases t<t2 j
  · exact ⟨_,c.step1 t (by omega) (by omega)⟩
  by_cases t<t3 j
  · exact ⟨_,c.step2 t (by omega) (by omega)⟩
  by_cases t<t4 j
  · exact ⟨_,c.step3 t (by omega) (by omega)⟩
  by_cases t<t5 j
  · exact ⟨_,c.step4 t (by omega) (by omega)⟩
  by_cases t<t6 j
  · exact ⟨_,c.step5 t (by omega) (by omega)⟩
  by_cases t<t7 j
  · exact ⟨_,c.step6 t (by omega) (by omega)⟩
  exact ⟨_,c.step7 t (by omega) n⟩

theorem box_join (j : Nat) : Exact (arrival+evenTime j) (box0.grow j) :=
  (h.boxLaw j).step0 (t0 j) (Nat.le_refl _) (by unfold t1;omega)

theorem filled : full := by
  intro m
  let k:=50*(m+1)
  refine ⟨arrival+evenTime k,by unfold arrival;omega,?_⟩
  intro i hi
  obtain ⟨j,a,b,p,q⟩:=h.bracket (i:=i) (by omega)
  obtain ⟨z,box⟩:=h.box_exists i (by omega)
  have low : k≤j := by
    by_cases y:k≤j
    · exact y
    have h:=increasing_clock (j:=j+1) (k:=k) (by omega)
    omega
  have start:=nested (h.box_join j) box a
  have finish:=nested box (h.box_join (j+1)) (Nat.le_of_lt b)
  rw [spans] at start finish
  rw [show 16*((j+1)*(j+1))+716*(j+1)+8010=16*(j*j)+748*j+8742 by grind] at finish
  rw [show evenSize j=16*(j*j)+704*j+7724 by unfold evenSize;grind] at p
  rw [show evenSize (j+1)=16*(j*j)+736*j+8444 by unfold evenSize;grind] at q
  unfold k at low
  have d1 : z.capacity≤area i+72*j := by omega
  have d2 : area i≤z.capacity+72*j := by omega
  have r1:=Nat.mul_le_mul_left m d1
  have r2:=Nat.mul_le_mul_left m d2
  rw [Nat.mul_add] at r1 r2
  have r3:=Nat.mul_le_mul_right j (show m*72≤2*j by omega)
  rw [Nat.mul_assoc,Nat.mul_assoc] at r3
  exact ⟨z,box,by omega,by omega,by omega⟩

end Input
end Blank12
#print axioms Blank12.Input.filled
