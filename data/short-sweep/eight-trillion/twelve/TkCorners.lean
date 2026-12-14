import TkLaps
/-!
Every height at least forty is covered. The preceding arrival is an
explicit boundary check. The area limit applies at all integer times.
-/
namespace Blank12

def clock (y : Nat) := 17553028+16*y*y-(26*y+4*(y%2))
def sites (y : Nat) := 4*y*y-19
def north (y : Nat) := tip (4-(y:Int)-2*((y%2:Nat):Int)) (y:Int)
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

theorem at_height (y : Nat) (large : 40≤y) : First y := by
  by_cases small:y<44
  · have q : y=40 ∨ y=41 ∨ y=42 ∨ y=43 := by omega
    rcases q with q|q|q|q <;> subst y
    · exact simple rfl rfl rfl h.row40
    · exact simple rfl rfl rfl h.row41
    · exact simple rfl rfl rfl h.row42
    · exact simple rfl rfl rfl h.row43
  let j:=(y-44)/2
  obtain ⟨e,o⟩:=h.both j
  have halves : (y=44+2*j ∧ y%2=0) ∨ (y=45+2*j ∧ y%2=1) := by unfold j;omega
  rcases halves with ⟨u,v⟩|⟨u,v⟩
  · have time : clock y=arrival+evenTime j := by
      unfold clock evenTime arrival
      rw [v,u]
      have s : 17553028+16*(44+2*j)*(44+2*j)=(26*(44+2*j)+4*0)+
          (17582860+(64*j*j+2764*j)) := by grind
      rw [s,Nat.add_sub_cancel_left]
    have x : north y=tip (-40-2*(j:Int)) (44+2*(j:Int)) := by
      unfold north
      rw [v,u]
      congr 1 <;> omega
    have d : sites y=evenSize j+1 := by
      unfold sites evenSize
      rw [u]
      have s : 4*(44+2*j)*(44+2*j)=19+(16*j*j+704*j+7724+1) := by grind
      rw [s,Nat.add_sub_cancel_left]
    refine ⟨?_,?_,?_⟩
    · intro i lt
      rw [time] at lt
      rw [heads,show (y:Int)=44+2*(j:Int) by omega]
      exact e.lower i lt
    · rw [time,heads,e.pose,x]
    · rw [time,e.total,d]
  · have time : clock y=arrival+oddTime j := by
      unfold clock oddTime arrival
      rw [v,u]
      have s : 17553028+16*(45+2*j)*(45+2*j)=(26*(45+2*j)+4*1)+
          (17582860+(64*j*j+2828*j+1394)) := by grind
      rw [s,Nat.add_sub_cancel_left]
    have x : north y=tip (-43-2*(j:Int)) (45+2*(j:Int)) := by
      unfold north
      rw [v,u]
      congr 1 <;> omega
    have d : sites y=oddSize j+1 := by
      unfold sites oddSize
      rw [u]
      have s : 4*(45+2*j)*(45+2*j)=19+(16*j*j+720*j+8080+1) := by grind
      rw [s,Nat.add_sub_cancel_left]
    refine ⟨?_,?_,?_⟩
    · intro i lt
      rw [time] at lt
      rw [heads,show (y:Int)=45+2*(j:Int) by omega]
      exact o.lower i lt
    · rw [time,heads,o.pose,x]
    · rw [time,o.total,d]

theorem previous_row :
    (∀ i,i<17576338→(physical i).head.loc.2<39) ∧
    (physical 17576338).head=tip (-37) 39 ∧ area 17576338=6061 ∧
    clock 39=17576338+8 ∧ sites 39=6061+4 := by
  refine ⟨?_,by rw [heads,h.row39.pose],h.row39.total,rfl,rfl⟩
  intro i lt
  rw [heads]
  exact h.row39.lower i lt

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
  have r : evenTime (j+1)=64*j*j+2892*j+2828 := by unfold evenTime;grind
  have s : evenSize (j+1)=16*j*j+736*j+8444 := by unfold evenSize;grind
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
end Blank12
#print axioms Blank12.Input.at_height
#print axioms Blank12.Input.limit
