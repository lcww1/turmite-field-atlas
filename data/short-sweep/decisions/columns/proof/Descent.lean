import GateBridge

/-!
Integer geometry for the six-phase schedule. The labels may include
virgin markers. The result identifies entire ordered lists, rather than
only cardinalities. Finite lists and their endpoint checks come from
source/exterior.py.
-/
namespace Gate.Shift
structure Event where
  dx : Int
  dy : Int
  read : Nat

def select (es : List Event) (x y : Int) : List Nat :=
  es.filterMap (fun e => if x=e.dx ∧ y=e.dy then some e.read else none)

theorem empty {es : List Event} {x y : Int}
    (outside : ∀ e ∈ es, y ≠ e.dy) : select es x y = [] := by
  induction es with
  | nil => rfl
  | cons e es ih =>
    have h := outside e (by simp)
    have r := ih (by intro f hf;exact outside f (by simp [hf]))
    simp [select] at r ⊢
    simp [h]
    exact r

def layers (es : List Event) : Nat → Int → Int → List Nat
  | 0, _, _ => []
  | k+1, x, y => select es x y ++ layers es k x (y-4)

theorem concatenate (es : List Event) (n m : Nat) (x y : Int) :
    layers es (n+m) x y = layers es n x y ++ layers es m x (y-4*n) := by
  induction n generalizing y with
  | zero => simp [layers]
  | succ n ih =>
    rw [Nat.succ_add,layers,layers,ih,List.append_assoc]
    rw [show (y-4-4*(n:Int))=y-4*((n+1:Nat):Int) by omega]

theorem three {es : List Event} (x y : Int)
    (bound : ∀ e ∈ es, 189 ≤ e.dy ∧ e.dy ≤ 196)
    (off : y < 189 ∨ 204 < y) : layers es 3 x y = [] := by
  have nil (z : Int) (hz : y-8≤z ∧ z≤y) : select es x z=[] := by
    apply empty
    intro e he
    obtain ⟨_,_⟩:=bound e he
    omega
  rw [layers,layers,layers,layers,nil y (by omega),
      nil (y-4) (by omega),nil (y-4-4) (by omega)]
  rfl

structure Row where
  start : List Event
  climb : List Event
  top : List Event
  base : List Event
  low1 : ∀ e ∈ start, e.dy ≤ 196
  low2 : ∀ e ∈ base, e.dy ≤ 196
  high : ∀ e ∈ top, -92 ≤ e.dy
  band : ∀ e ∈ climb, 189 ≤ e.dy ∧ e.dy ≤ 196

def height (v : Int) := if 0 ≤ v then v-6 else v+6

/-- Each argument is a physical coordinate. Fixed pieces use the two
ends as their local origins. The repeating piece climbs four sites. -/
def visits (a : Row) (j u v : Int) : List Nat :=
  select a.start (u-j) (v+j) ++ layers a.climb ((j-140).toNat/2) (u-j) (v+j) ++
  select a.top (u-j) (v-j) ++ select a.base (u-j) (v+j)

theorem slide (a : Row) (j u v : Int) (large : 257 ≤ j) :
    visits a j u v = visits a (j-6) (u-6) (height v) := by
  let n := (j-6-140).toNat/2
  have dec : (j-140).toNat/2=n+3 := by unfold n; omega
  have h : u-6-(j-6)=u-j := by omega
  unfold visits height
  rw [h,dec]
  split
  · have g := three (es:=a.climb) (u-j) (v+j) a.band (by omega)
    have e1 : select a.start (u-j) (v+j) = [] := by
      apply empty;intro e he;have := a.low1 e he; omega
    have e2 : select a.start (u-j) (v-6+(j-6))=[] := by
      apply empty;intro e he;have := a.low1 e he; omega
    have e3 : select a.base (u-j) (v+j)=[] := by
      apply empty;intro e he;have := a.low2 e he; omega
    have e4 : select a.base (u-j) (v-6+(j-6))=[] := by
      apply empty;intro e he;have := a.low2 e he; omega
    rw [e1,e2,e3,e4,show v-6-(j-6) = v-j by omega,
        Nat.add_comm n 3,concatenate,g,List.nil_append,
        show v+j-4*((3:Nat):Int)=v-6+(j-6) by omega]
  · have g := three (es:=a.climb) (u-j) (v+j-4*n) a.band (by unfold n;omega)
    have e1 : select a.top (u-j) (v-j) = [] := by
      apply empty;intro e he;have := a.high e he; omega
    have e2 : select a.top (u-j) (v+6-(j-6))=[] := by
      apply empty;intro e he;have := a.high e he; omega
    rw [e1,e2,show v+6+(j-6) = v+j by omega, concatenate,g]
    simp only [List.append_nil,n]

#print axioms slide

structure Rows where
  atColumn : Int → Row
  periodic : ∀ j, 257 ≤ j → atColumn j=atColumn (j-6)

def ledger (a : Rows) : Nat → Int → Int → Int → List Nat
  | 0,_,_,_ => []
  | k+1,j,u,v => ledger a k (j-1) u v ++ visits (a.atColumn j) j u v

theorem ledgers (a : Rows) (k : Nat) (j u v : Int)
    (hj : 256 + (k:Int) ≤ j) :
    ledger a k j u v = ledger a k (j-6) (u-6) (height v) := by
  induction k generalizing j with
  | zero => rfl
  | succ k ih =>
    rw [ledger,ledger,ih _ (by omega),slide _ j u v (by omega),
        a.periodic j (by omega),show j-1-6=j-6-1 by omega]

/-- Before column u no fixed departure can yet be on longitude u. -/
def historyAt (a : Rows) (n u v : Int) :=
  ledger a (n-u+1).toNat n u v

theorem previous (a : Rows) (n u v : Int) (lo : 257 ≤ u) (hi : u ≤ n) :
    historyAt a n u v = historyAt a (n-6) (u-6) (height v) := by
  unfold historyAt
  rw [show n-6-(u-6)+1=n-u+1 by omega,ledgers _ _ n u v (by omega)]

/-- A predicate on the *whole ordered label list* through a column can
be checked on a finite panel. In particular take the predicate that each
label equals its zero-based index, reduced modulo 19 with the virgin marker.
The caller supplies the band bound and the six finite base checks. -/
theorem transfer (a : Rows) (Good : List Nat → Prop)
    (small : ∀ n u v : Int, 294 ≤ n → n ≤ 299 → n-43 ≤ u → u ≤ n →
      Good (historyAt a n u v))
    (i : Nat) (u v : Int) (lo : 294 ≤ i) (hu : (i:Int)-43 ≤ u) (hi : u ≤ i) :
    Good (historyAt a i u v) := by
  induction i using Nat.strongRecOn generalizing u v with
  | ind i ih =>
    by_cases b : i≤299
    · exact small _ _ _ (by omega) (by omega) hu hi
    · rw [previous a i u v (by omega) hi,
          show (i:Int)-6=((i-6:Nat):Int) by omega]
      exact ih (i-6) (by omega) (u-6) (height v) (by omega) (by omega) (by omega)

def window (n u v : Int) : Prop :=
  u ≤ n-4 ∧ 17-n ≤ v ∧ v ≤ n-92 ∧ 55 ≤ u-v ∧ 0 ≤ u+v

theorem reduces {n u v : Int} (_hn : 300 ≤ n) (hu : 257 ≤ u) (h : window n u v) :
    window (n-6) (u-6) (height v) := by
  unfold window height at *
  split <;> omega

/-- Cover the additional wedge, using the finite core and a six-column
step. Bottom lies outside the window so coverage is already available
at entry to the unmeasured passage. -/
theorem covered (a : Rows) (seen : Int → Int → Int → Prop)
    (new : ∀ n u v, 140 ≤ u → u ≤ n → (seen n u v ↔ historyAt a n u v ≠ []))
    (finite : ∀ n u v, 140 ≤ n → n ≤ 299 → window n u v → seen n u v)
    (core : ∀ n u v, 300 ≤ n → 28 ≤ u → u ≤ 256 → -u ≤ v → v ≤ u-55 → seen n u v)
    (i : Nat) (u v : Int) (lo : 140 ≤ i) (h : window i u v) :
    seen i u v := by
  induction i using Nat.strongRecOn generalizing u v with
  | ind i ih =>
    by_cases b : i≤299
    · exact finite _ _ _ (by omega) (by omega) h
    by_cases z : u ≤ 256
    · unfold window at h
      exact core _ _ _ (by omega) (by omega) z (by omega) (by omega)
    have hu : 257 ≤ u := by omega
    have hi : u ≤ i := by have := h.1;omega
    have w := reduces (by omega : (300:Int) ≤ i) hu h
    rw [new _ _ _ (by omega) hi, previous a _ _ _ hu hi,
      ←new _ _ _ (by omega) (by omega)]
    rw [show (i:Int)-6=((i-6:Nat):Int) by omega] at w ⊢
    exact ih (i-6) (by omega) (u-6) (height v) (by omega) w

#print axioms transfer
#print axioms covered
end Gate.Shift

