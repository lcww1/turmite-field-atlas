import Closure

/-!
Reduce the transition and seam conditions to explicit finite tests.
In particular no assumption is made about agreement beyond a window.
-/
namespace StripMotion.Triangle
open StripGeometry
set_option maxHeartbeats 2000000

theorem verified (c : Cut) (q : Part) (s t : Point) (d b : Nat)
    (ok : replay (fun z=>decide (tile c q z)) d s.i s.d s.u s.gain = some t)
    (ready : q.fits (inflate s).head (inflate t).head)
    (cost : t.gain=s.gain+b) :
    Piece c q.fromCorner (inflate s) (inflate t)
      (fun n => (q.last n+1)*d) (fun n => (q.last n+1)*b) q.toCorner := by
  obtain ⟨eq,g,within⟩:=valid ok
  change run w (inflate s) d = inflate t at eq
  change fresh w (inflate s) d + s.gain=t.gain at g
  change Within w (fun z=>decide (tile c q z)=true) (inflate s) d at within
  simp only [decide_eq_true_eq] at within
  have h:=travel within (by rw [eq];exact ready)
  rw [eq,show fresh w (inflate s) d=b by omega] at h
  exact h

def Check (l r : Nat) (p : Nat → Bool) := (List.range (r-l)).all (fun k=>p (l+k))
theorem tested {l r : Nat} {p : Nat → Bool} (good : Check l r p=true)
    {k : Nat} (hk : l≤k) (hi : k<r) : p k=true := by
  have b:=List.all_eq_true.mp good (k-l) (List.mem_range.mpr (by omega))
  simpa [Nat.add_sub_of_le hk] using b

def Vtest (s : Point) (x y : Int) : Bool :=
  let f := decode s.u
  decide (f (x,y+12)=f (x,y))
def Ttest (s : Point) (x : Int) : Bool :=
  let f := decode s.u
  !decide (usable (x,-2)) || decide (f (x+2,4)=f (x,-2))
def Dtest (s : Point) (x y : Int) : Bool :=
  let f := decode s.u
  !decide (usable (x,y)) || decide (f (x-2,y+6)=f (x,y))

def SeamCheck (s : Point) :=
  Check 220 252 (fun i => Vtest s i (-72) && Vtest s i (-71)) &&
  Check 142 220 (fun i => Ttest s i && Dtest s i (-126) && Dtest s i (-125))

theorem periodic (s : Point) (good : SeamCheck s = true) : Periodic (inflate s) := by
  unfold SeamCheck at good
  obtain ⟨v,p⟩:=Bool.and_eq_true _ _ |>.mp good
  constructor
  · rintro ⟨x,y⟩ hx hy lt
    simp only at hx hy lt
    by_cases out : x≥252
    · have a: ¬field.Inside (x,y+12) := by simp [Panel.Inside,field];omega
      have b: ¬field.Inside (x,y) := by simp [Panel.Inside,field];omega
      simp [inflate,decode,a,b]
    have q:=tested v (k:=x.toNat) (by omega) (by omega)
    simp only [Vtest,show (x.toNat:Int)=x by omega,Bool.and_eq_true,decide_eq_true_eq] at q
    rcases show y= -72 ∨ y= -71 by omega with rfl|rfl
    · exact q.1
    · exact q.2
  · rintro ⟨x,y⟩ hz hx hy
    simp only at hx hy
    subst y
    have low : 142 ≤ x := by unfold usable at hz;simp only at hz;omega
    have q:=tested p (k:=x.toNat) (by omega) (by omega)
    simp only [Ttest,show (x.toNat:Int)=x by omega,Bool.and_eq_true,hz,decide_true,Bool.not_true,
      Bool.false_or,decide_eq_true_eq] at q
    exact q.1.1
  · rintro ⟨x,y⟩ hz hx hy lt
    simp only at hx hy lt
    have low : 142 ≤ x := by unfold usable at hz;simp only at hz;omega
    have q:=tested p (k:=x.toNat) (by omega) (by omega)
    simp only [Dtest,show (x.toNat:Int)=x by omega,Bool.and_eq_true] at q
    rcases show y= -126 ∨ y= -125 by omega with rfl|rfl
    · have r:=q.1.2
      simp only [hz,decide_true,Bool.not_true,Bool.false_or,decide_eq_true_eq] at r
      exact r
    · have r:=q.2
      simp only [hz,decide_true,Bool.not_true,Bool.false_or,decide_eq_true_eq] at r
      exact r

def atSite (s t : Point) (x y : Int) : Bool :=
  let a:=decode s.u (x,y)
  let b:=decode t.u (x,y)
  let below := if x≥220 then y< -58 else y< -120
  let above := if x≥220 then -70≤y else -1≤y
  let middle := x<220 ∧ -126≤y ∧ y<5
  (!decide (gap 0 (x,y)) || (decide (a=4) && decide (b=4))) &&
  (!decide (gap 1 (x,y)) || decide (b=4)) &&
  (!decide (usable (x,y)) ||
    ((!decide below || decide (decode t.u (x+6,y-6) = a)) &&
      (!decide above || decide (decode t.u (x+6,y+6) = a)) &&
      (!decide middle || decide (decode t.u (x+4,y) = a))))

def col (s t : Point) (i : Nat) := Check 0 480 (fun j=>atSite s t i ((j:Int)-248))

def RangeOK (s t : Point) (a b : Nat) := ∀ i, a≤i → i<b → col s t i=true
namespace RangeOK
variable {s t : Point} {a b d : Nat}
theorem verify (check : Check a b (col s t) = true) : RangeOK s t a b :=
  fun _ low hi => tested check low hi
theorem join (left : RangeOK s t a b) (right : RangeOK s t b d) : RangeOK s t a d := by
  intro i hi hj
  by_cases e : i<b
  · exact left _ hi e
  · exact right _ (by omega) hj
end RangeOK

structure Anchor (s t : State Nat) : Prop where
  initial : ∀ z, gap 0 z → s.tape z=4
  kept : ∀ z, gap 0 z → t.tape z=4
  next : Matches std 1 s t

theorem covered {s t : Point} (full : RangeOK s t 142 252)
    (x y : Int) (lo : 142≤x) (right : x<252) (bot : -248≤y) (top : y<232) :
    atSite s t x y=true := by
  have q:=full x.toNat (by omega) (by omega)
  have r:=tested q (k:=(y+248).toNat) (by omega) (by omega)
  simpa only [show (x.toNat:Int)=x by omega,show ((y+248).toNat:Int)-248=y by omega] using r

theorem anchored {s t : Point} (full : RangeOK s t 142 252) :
    Anchor (inflate s) (inflate t) := by
  have wedge (x y : Int) (hz : gap 0 (x,y) ∨ gap 1 (x,y)) : atSite s t x y=true := by
    simp only [gap,slope] at hz
    apply covered full <;> split at hz <;> omega
  constructor
  · rintro ⟨x,y⟩ hz
    have q:=wedge x y (Or.inl hz)
    simp only [atSite,hz,decide_true,Bool.not_true,Bool.false_or,Bool.and_eq_true,decide_eq_true_eq] at q
    exact q.1.1.1
  · rintro ⟨x,y⟩ hz
    have q:=wedge x y (Or.inl hz)
    simp only [atSite,hz,decide_true,Bool.not_true,Bool.false_or,Bool.and_eq_true,decide_eq_true_eq] at q
    exact q.1.1.2
  constructor
  · rintro ⟨x,y⟩ hz p hp
    by_cases inside : x<252 ∧ -248≤y ∧ y<232
    · have left : 142≤x := by unfold usable at hz;simp only at hz;omega
      have q:=covered full x y left inside.1 inside.2.1 inside.2.2
      simp only [atSite,hz,decide_true,Bool.not_true,Bool.false_or,Bool.and_eq_true,
        Bool.or_eq_true,Bool.not_eq_true',decide_eq_false_iff_not,decide_eq_true_eq] at q
      obtain ⟨⟨q1,q2⟩,q3⟩:=q.2
      cases hp with
      | low h =>
        simp only [Part.has,std] at h
        exact q1.resolve_left (by split <;> omega)
      | high h =>
        simp only [Part.has,std] at h
        exact q2.resolve_left (by split <;> omega)
      | inner h =>
        simp only [Part.has,std] at h
        exact q3.resolve_left (by omega)
      | vert h i hi =>
        simp only [Part.has,std] at h
        rcases show i=0 ∨ i=1 by omega with rfl|rfl
        · have e:=q1.resolve_left (by split <;> omega)
          simpa [inflate,Int.add_assoc] using e
        · have e:=q2.resolve_left (by split <;> omega)
          change decode t.u (x+6*1,y-6*1+12*1)=decode s.u _
          rw [show y-6*1+12*1=y+6 by omega]
          exact e
      | up h i hi | dn h i hi =>
        simp only [Part.has,std] at h
        rcases show i=0 ∨ i=1 by omega with rfl|rfl
        · have e:=q3.resolve_left (by omega)
          simpa [inflate,Int.add_assoc] using e
        · first
          | have e:=q1.resolve_left (by split <;> omega)
            simpa [inflate,Int.add_assoc] using e
          | have e:=q2.resolve_left (by split <;> omega)
            simpa [inflate,Int.add_assoc] using e
    · have here : ¬field.Inside (x,y) := by simp [Panel.Inside,field];omega
      have there : ¬field.Inside p := by
        cases hp <;> simp only [std,Part.has,Panel.Inside,field] at * <;> omega
      simp [inflate,decode,here,there]
  · rintro ⟨x,y⟩ hz
    have q:=wedge x y (Or.inr hz)
    simp only [atSite,hz,decide_true,Bool.not_true,Bool.false_or,Bool.and_eq_true,decide_eq_true_eq] at q
    exact q.1.2
end StripMotion.Triangle
