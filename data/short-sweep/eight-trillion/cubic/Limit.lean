import Growth
/-!
Explicit parity-dependent clocks and areas and an all-times bound.
The last theorem uses only integer inequalities to express convergence.
-/
namespace Cubic
open StripMotion StripGeometry
def extraTime (h : Nat) := 24*h*h-(38*h+2020+12*(h%2))
def sites (h : Nat) := 4*h*h+3-2*(h%2)
def north (h : Nat) : Pose := tip (4-(h:Int)-2*((h%2:Nat):Int)) (h:Int)

structure First (n t : Nat) (hn : 10≤n) (h : Nat) : Prop where
  lower : ∀ i,i<t+extraTime h → (physical n hn i).head.loc.2<(h:Int)
  head : (physical n hn (t+extraTime h)).head=north h
  visited : area n (t+extraTime h)=sites h

variable {n t c : Nat}

theorem at_height (hn : 10≤n) (entrance : done n t c) (h : Nat) (large : 10≤h) :
    First n t hn h := by
  let j:=(h-10)/2
  obtain ⟨e,o⟩:=both hn entrance j
  have halves : (h=10+2*j ∧ h%2=0) ∨ (h=11+2*j ∧ h%2=1) := by unfold j;omega
  rcases halves with ⟨u,v⟩|⟨u,v⟩
  · have time : extraTime h=evenTime j := by
      unfold extraTime evenTime
      rw [v,u]
      have s : 24*(10+2*j)*(10+2*j)=(38*(10+2*j)+2020+12*0)+(96*j*j+884*j) := by grind
      rw [s,Nat.add_sub_cancel_left]
    have x : north h=tip (-6-2*(j:Int)) (10+2*(j:Int)) := by
      unfold north
      rw [v,u]
      congr 1 <;> omega
    have d : sites h=evenSize j+1 := by
      unfold sites evenSize
      rw [v,u];simp;grind
    refine ⟨?_,?_,?_⟩
    · intro i lt
      rw [time] at lt
      rw [heads,show (h:Int)=10+2*(j:Int) by omega]
      exact e.before i lt
    · rw [time,heads,e.pose,x]
    · rw [time,e.total,d]
  · have time : extraTime h=oddTime j := by
      unfold extraTime oddTime
      rw [v,u]
      have s : 24*(11+2*j)*(11+2*j)=(38*(11+2*j)+2020+12*1)+(96*j*j+980*j+454) := by grind
      rw [s,Nat.add_sub_cancel_left]
    have x : north h=tip (-9-2*(j:Int)) (11+2*(j:Int)) := by
      unfold north
      rw [v,u]
      congr 1 <;> omega
    have d : sites h=oddSize j+1 := by
      unfold sites oddSize
      rw [v,u]
      have s : 4*(11+2*j)*(11+2*j)+3=2*1+(16*j*j+176*j+484+1) := by grind
      rw [s,Nat.add_sub_cancel_left]
    refine ⟨?_,?_,?_⟩
    · intro i lt
      rw [time] at lt
      rw [heads,show (h:Int)=11+2*(j:Int) by omega]
      exact o.before i lt
    · rw [time,heads,o.pose,x]
    · rw [time,o.total,d]

def sixth (n : Nat) :=
  ∀ m : Nat, ∃ t,0<t ∧ ∀ i,t≤i →
    m*i < m*(6*area n i)+i ∧ m*(6*area n i) < m*i+i

theorem sides {i : Nat} (hn : 10≤n) (g : done n t c) (later : t≤i) :
    ∃ j,t+evenTime j≤i ∧ i<t+evenTime (j+1) ∧
      evenSize j+1≤area n i ∧ area n i≤evenSize (j+1)+1 := by
  obtain ⟨j,a,b⟩:=(East.witness (compatible n hn)).index 0 0 (i-t)
  rw [even_clock hn] at a b
  have e:=(both hn g j).1.total
  have f:=(both hn g (j+1)).1.total
  refine ⟨j,by omega,by omega,?_,?_⟩
  · rw [←e];exact area_le (by omega)
  · rw [←f];exact area_le (by omega)

theorem increasing {j k : Nat} (le : j≤k) : evenTime j≤evenTime k := by
  unfold evenTime
  exact Nat.add_le_add (Nat.mul_le_mul (Nat.mul_le_mul_left _ le) le)
    (Nat.mul_le_mul_left _ le)

theorem converges (hn : 10≤n) (g : done n t c) : sixth n := by
  intro m
  let k:=t+50*(m+1)
  refine ⟨t+evenTime k,by unfold evenTime k;omega,?_⟩
  intro i hi
  obtain ⟨j,a,b,p,q⟩:=sides hn g (i:=i) (by omega)
  have low : k≤j := by
    by_cases y:k≤j
    · exact y
    have h:=increasing (j:=j+1) (k:=k) (by omega)
    omega
  have r : evenTime (j+1)=96*j*j+1076*j+980 := by unfold evenTime;grind
  have s : evenSize (j+1)=16*j*j+192*j+578 := by unfold evenSize;grind
  rw [r] at b
  rw [s] at q
  have edge : 96*j*j=96*(j*j) := by grind
  have areaEq : 16*j*j=16*(j*j) := by grind
  unfold evenTime at a
  unfold evenSize at p
  rw [edge] at a b
  rw [areaEq] at p q
  unfold k at low
  have d1 : i ≤ 6*area n i+4701*j := by omega
  have d2 : 6*area n i ≤ i+4701*j := by omega
  have r1:=Nat.mul_le_mul_left m d1
  have r2:=Nat.mul_le_mul_left m d2
  rw [Nat.mul_add] at r1 r2
  have r3:=Nat.mul_le_mul_right j (show m*4701≤95*j by omega)
  rw [Nat.mul_assoc,Nat.mul_assoc] at r3
  omega

end Cubic
#print axioms Cubic.at_height
#print axioms Cubic.converges
