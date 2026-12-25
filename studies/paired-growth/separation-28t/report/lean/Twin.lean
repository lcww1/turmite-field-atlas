import Splice
/- A three-square trigger shared by the centre and marker. The three
   digits are the west, home and east cells of row zero, in that order. -/
namespace Twin
open West Flow Paint Axis PairBounds Bridge
open Survival (Path SameOn)
variable {a b c : Board} {xs : List Pose}
def A : Pose := (-1,0,3)
def U : Pose := (-1,-1,2)
def V : Pose := (-1,0,1)
def B : Pose := (-1,-1,0)

def paint4 (a : Board) (x y z : Pose) :=
  update (update (update (update a H) x) y) z

def east4 (a : Board) := paint4 a E C D
def west4 (a : Board) := paint4 a A U T
def digits (a : Board) (w h e : Nat) := a (-1) 0=w ∧ a 0 0=h ∧ a 1 0=e

theorem square {x y z : Pose} (r : Reach a H)
    (dx : x ≠ H) (dy : y ≠ H) (dz : z ≠ H)
    (p : F a H=x) (q : F a x=y) (s : F a y=z) (t : F a z=H) :
    Trip a (paint4 a x y z) H [z,y,x,H] := by
  have one : Trip a (update a H) x [H] := p ▸
    (show Trip a (update a H) (F a H) [H] from .next .beginTrip (.inr rfl))
  have two := Trip.next one (.inl dx)
  rw [frozenStep r one (.inl dx),q] at two
  have three := Trip.next two (.inl dy)
  rw [frozenStep r two (.inl dy),s] at three
  have four := Trip.next three (.inl dz)
  rw [frozenStep r three (.inl dz),t] at four
  exact four

theorem eastSquare (r : Reach a H) (v : digits a 3 0 0) :
    Trip a (east4 a) H [D,C,E,H] ∧ digits (east4 a) 3 1 1 := by
  obtain ⟨w,h,e⟩ := v
  have stop : ¬live a := by simp [live,active,PairBounds.left,val,H,E,h,e]
  obtain ⟨p,q,s,t⟩ := four r stop
  refine ⟨square r (by decide) (by decide) (by decide) p q s t,?_⟩
  simp [digits,east4,paint4,update,val,H,E,C,D,put,w,h,e]

theorem westSquare {w h : Nat} (r : Reach a H) (v : digits a w h 1)
    (hw : 1≤w ∧ w≤4) (hh : 1≤h ∧ h≤4) :
    Trip a (west4 a) H [T,U,A,H] ∧ digits (west4 a) (w+1) (h+1) 1 := by
  obtain ⟨w0,h0,e⟩ := v
  have u : a 0 (-1)=a 0 0 := atHomeSymmetric r 0 0
  have v : a (-1) (-1)=a (-1) 0 := atHomeSymmetric r (-1) 0
  have eq : F a H=A ∧ F a A=U ∧ F a U=T ∧ F a T=H := by
    simp [F,H,A,U,T,nextPose,val,u,v,h0,w0,hw,hh]
  obtain ⟨p,q,s,t⟩ := eq
  refine ⟨square r (by decide) (by decide) (by decide) p q s t,?_⟩
  simp [digits,west4,paint4,update,val,H,A,U,T,put,w0,h0,e]
  omega

theorem triple (r : Reach a H) (v : digits a 3 0 0) :
    let b := east4 a
    let c := west4 b
    let d := west4 c
    Trip a b H [D,C,E,H] ∧ digits b 3 1 1 ∧
    Trip b c H [T,U,A,H] ∧ digits c 4 2 1 ∧
    Trip c d H [T,U,A,H] ∧ digits d 5 3 1 ∧ Reach d H := by
  obtain ⟨p,b⟩ := eastSquare r v
  have rb := Earlier.realAt r p
  obtain ⟨q,c⟩ := westSquare rb b (by decide) (by decide)
  have rc := Earlier.realAt rb q
  obtain ⟨s,d⟩ := westSquare rc c (by decide) (by decide)
  exact ⟨p,b,q,c,s,d,Earlier.realAt rc s⟩

def outside (p : Pose) := ¬same p H ∧ ¬same p A ∧ ¬same p U ∧ ¬same p T

theorem unaffected {p : Pose} (a : Board) (e : outside p) : val (west4 a) p = val a p := by
  unfold west4 paint4
  rw [away _ e.2.2.2,away _ e.2.2.1,away _ e.2.1,away _ e.1]

/-- At 311 take the old arc between V and B, excluding the two endpoints.
    Provided the interior avoids both western sites and H, it is the
    exact interior of the excursion two trips later. -/
theorem launch (r : Reach a H) (v : digits a 3 0 0)
    (path : Path (F (east4 a)) (F (east4 a) V) xs B)
    (clean : ∀ p ∈ xs, ¬same p A ∧ ¬same p U) (clear : H ∉ xs) :
    Exact (west4 (west4 (east4 a))) (H :: A :: (xs ++ [B,T])) := by
  obtain ⟨firstTrip,eb,_,_,_,ed,rd⟩ := triple r v
  let b := east4 a
  let d := west4 (west4 b)
  have e0 : b (-1) 0=3 := eb.1
  have h0 : d 0 0=3 := ed.2.1
  have w0 : d (-1) 0=5 := ed.1
  have u : d 0 (-1)=d 0 0 := atHomeSymmetric rd 0 0
  have v0 : d (-1) (-1)=d (-1) 0 := atHomeSymmetric rd (-1) 0
  have eq : F d H=A ∧ F d A=F b V ∧ F d B=T ∧ F d T=H := by
    simp [F,H,A,V,B,T,val,nextPose,u,v0,h0,w0,e0]
  have keep : SameOn (F b) (F d) xs := by
    intro p m
    have hb : b 0 0=1 := eb.2.1
    have ub : b 0 (-1)=b 0 0 := atHomeSymmetric (Earlier.realAt r firstTrip) 0 0
    by_cases g : same p H
    · apply Paint.keep
      rw [atCell (b:=d) g,atCell (b:=b) g]
      simp [val,H,hb,h0,Paint.left]
    by_cases k : same p T
    · apply Paint.keep
      rw [atCell (b:=d) k,atCell (b:=b) k]
      simp [val,T,ub,u,hb,h0,Paint.left]
    have free : outside p := ⟨g,(clean p m).1,(clean p m).2,k⟩
    unfold d F
    rw [unaffected _ free,unaffected _ free]
  obtain ⟨h,e,n,t⟩ := eq
  apply Bridge.first rd
  · change Path (F d) (F d H) _ H
    rw [h];apply Path.step;rw [e]
    apply Survival.concat (Survival.keep path keep)
    apply Path.step;rw [n];apply Path.step;rw [t];exact .nil _
  · simp [H,A,B,T]
    exact clear

#print axioms triple
#print axioms launch
end Twin
