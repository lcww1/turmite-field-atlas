import Laps
/-!
Every height at least thirty is covered. The preceding arrival is an
explicit boundary check. The area limit applies at all integer times.
-/
namespace Blank16

def clock (y : Nat) := 124241156+16*y*y-(50*y+8*(y%2))
def sites (y : Nat) := 4*y*y-(6*y+20+6*(y%2))
def north (y : Nat) := tip (4-(y:Int)+2*((y%2:Nat):Int)) (y:Int)
def quarter :=
  ∀ m : Nat, ∃ t,0<t ∧ ∀ i,t≤i →
    m*i < m*(4*area i)+i ∧ m*(4*area i)<m*i+i

structure First (y : Nat) : Prop where
  lower : ∀ i,i<clock y → (physical i).head.loc.2<(y:Int)
  head : (physical (clock y)).head=north y
  visited : area (clock y)=sites y

theorem simple {y t d : Nat} {x : Int} (time : clock y=t)
    (pose : north y=tip x y) (size : sites y=d+1)
    (e : Rise t x y d) : First y := by
  refine ⟨?_,?_,?_⟩
  · intro i lt
    rw [time] at lt
    rw [heads]
    exact e.lower i lt
  · rw [time,heads,e.pose,pose]
  · rw [time,e.total,size]

theorem increasing_clock {j k : Nat} (le : j≤k) : evenTime j≤evenTime k := by
  unfold evenTime
  exact Nat.add_le_add (Nat.mul_le_mul (Nat.mul_le_mul_left _ le) le) (Nat.mul_le_mul_left _ le)

namespace Input
variable (h : Input)
include h

theorem at_height (y : Nat) (large : 30≤y) : First y := by
  by_cases small:y<32
  · have q : y=30 ∨ y=31 := by omega
    rcases q with q|q
    · subst y
      exact simple rfl rfl rfl h.thirty
    · subst y
      exact simple rfl rfl rfl h.thirtyOne
  let j:=(y-32)/2
  obtain ⟨e,o⟩:=h.both j
  have halves : (y=32+2*j ∧ y%2=0) ∨ (y=33+2*j ∧ y%2=1) := by unfold j;omega
  rcases halves with ⟨u,v⟩|⟨u,v⟩
  · have time : clock y=arrival+evenTime j := by
      unfold clock evenTime arrival
      rw [v,u]
      have s : 124241156+16*(32+2*j)*(32+2*j)=(50*(32+2*j)+8*0)+
          (124255940+(64*j*j+1948*j)) := by grind
      rw [s,Nat.add_sub_cancel_left]
    have x : north y=tip (-28-2*(j:Int)) (32+2*(j:Int)) := by
      unfold north
      rw [v,u]
      congr 1 <;> omega
    have d : sites y=evenSize j+1 := by
      unfold sites evenSize
      rw [v,u]
      have s : 4*(32+2*j)*(32+2*j)=(6*(32+2*j)+20+6*0)+(16*j*j+500*j+3883+1) := by grind
      rw [s,Nat.add_sub_cancel_left]
    refine ⟨?_,?_,?_⟩
    · intro i lt
      rw [time] at lt
      rw [heads,show (y:Int)=32+2*(j:Int) by omega]
      exact e.lower i lt
    · rw [time,heads,e.pose,x]
    · rw [time,e.total,d]
  · have time : clock y=arrival+oddTime j := by
      unfold clock oddTime arrival
      rw [v,u]
      have s : 124241156+16*(33+2*j)*(33+2*j)=(50*(33+2*j)+8*1)+
          (124255940+(64*j*j+2012*j+982)) := by grind
      rw [s,Nat.add_sub_cancel_left]
    have x : north y=tip (-27-2*(j:Int)) (33+2*(j:Int)) := by
      unfold north
      rw [v,u]
      congr 1 <;> omega
    have d : sites y=oddSize j+1 := by
      unfold sites oddSize
      rw [v,u]
      have s : 4*(33+2*j)*(33+2*j)=(6*(33+2*j)+20+6*1)+(16*j*j+516*j+4131+1) := by grind
      rw [s,Nat.add_sub_cancel_left]
    refine ⟨?_,?_,?_⟩
    · intro i lt
      rw [time] at lt
      rw [heads,show (y:Int)=33+2*(j:Int) by omega]
      exact o.lower i lt
    · rw [time,heads,o.pose,x]
    · rw [time,o.total,d]

theorem previous_row :
    (∀ i,i<124253146→(physical i).head.loc.2<29) ∧
    (physical 124253146).head=tip (-23) 29 ∧ area 124253146=3160 ∧
    clock 29=124253146+8 ∧ sites 29=3160+4 := by
  refine ⟨?_,by rw [heads,h.before.pose],h.before.total,rfl,rfl⟩
  intro i lt
  rw [heads]
  exact h.before.lower i lt

theorem bracket {i : Nat} (later : arrival≤i) :
    ∃ j,arrival+evenTime j≤i ∧ i<arrival+evenTime (j+1) ∧
      evenSize j+1≤area i ∧ area i≤evenSize (j+1)+1 := by
  obtain ⟨j,a,b⟩:=witness.index 0 0 (i-arrival)
  rw [elapsed] at a b
  have e:=(h.both j).1.total
  have f:=(h.both (j+1)).1.total
  refine ⟨j,by omega,by omega,?_,?_⟩
  · rw [←e];exact monotonic (by omega)
  · rw [←f];exact monotonic (by omega)

theorem limit : quarter := by
  intro m
  let k:=arrival+50*(m+1)
  refine ⟨arrival+evenTime k,by unfold arrival;omega,?_⟩
  intro i hi
  obtain ⟨j,a,b,p,q⟩:=h.bracket (i:=i) (by omega)
  have low : k≤j := by
    by_cases y:k≤j
    · exact y
    have h:=increasing_clock (j:=j+1) (k:=k) (by omega)
    omega
  have r : evenTime (j+1)=64*j*j+2076*j+2012 := by unfold evenTime;grind
  have s : evenSize (j+1)=16*j*j+532*j+4399 := by unfold evenSize;grind
  rw [r] at b
  rw [s] at q
  have edge : 64*j*j=64*(j*j) := by grind
  have areaEq : 16*j*j=16*(j*j) := by grind
  unfold evenTime at a
  unfold evenSize at p
  rw [edge] at a b
  rw [areaEq] at p q
  unfold k arrival at *
  have d1 : i ≤ 4*area i+3000*j := by omega
  have d2 : 4*area i ≤ i+3000*j := by omega
  have r1:=Nat.mul_le_mul_left m d1
  have r2:=Nat.mul_le_mul_left m d2
  rw [Nat.mul_add] at r1 r2
  have r3:=Nat.mul_le_mul_right j (show m*3000≤60*j by omega)
  rw [Nat.mul_assoc,Nat.mul_assoc] at r3
  omega

end Input
end Blank16
#print axioms Blank16.Input.at_height
#print axioms Blank16.Input.limit
