import Axis
import Histories37
namespace Quartet37
open West Paint Flow Axis
abbrev T : Pose := (43,1,2)
abbrev G : Pose := (45,1,2)
abbrev W : Pose := (-45,46,3)
abbrev M : Pose := (-43,-1,2)

variable {a b : Board} {l : List Pose} {p q : Pose} {n i j : Nat}

structure Closed (a : Board) (n : Nat) : Prop where
  reachable : Reach a H
  close : orbit a n = H
  first : ∀ i, 0 < i → i < n → orbit a i ≠ H
  real : ∀ i, i ≤ n → ∃ c, Reach c (orbit a i)

theorem realised (r : Reach a H) (t : Trip a b p l) :
    Reach b p ∧ ∀ i, i ≤ l.length → ∃ c, Reach c (orbit a i) := by
  induction t with
  | beginTrip =>
    refine ⟨r,?_⟩
    intro i h
    simp at h
    exact h.symm ▸ ⟨a,r⟩
  | @next b p l t ok ih =>
    refine ⟨.step ih.1,?_⟩
    intro i le
    rcases Nat.eq_or_lt_of_le le with e|lt
    · rw [e,(geometry r (.next t ok)).1]
      exact ⟨_,.step ih.1⟩
    exact ih.2 i (by simp at lt;omega)

theorem closed (r : Reach a H) (t : Trip a b H l) : Closed a l.length :=
  ⟨r,(geometry r t).1,(geometry r t).2.1,(realised r t).2⟩

theorem predecessor (v : legal p) (e : F a p=q) (h : q ≠ H) (k : orbit a i=q) :
    0<i ∧ orbit a (i-1)=p := by
  cases i with
  | zero => exact False.elim (h k.symm)
  | succ i => exact ⟨by omega,inject a (admissible a i) v (k.trans e.symm)⟩

theorem block (d : Closed a n) (lt : i<n)
    {x : Int} (x0 : x≠0) (e : F a (x,0,0)=p) (f : F a p=q)
    (v : legal (x,0,0)) (ph : p≠H) (qh : q≠H) : orbit a i≠q := by
  intro eq
  have vp : legal p := e ▸ valid a _ v
  have one := predecessor vp f qh eq
  have two := predecessor v e ph one.2
  obtain ⟨_,s⟩ := d.real (i-1-1) (by omega)
  exact x0 (northAt s two.2)

def left (c : Nat) : Prop := 1 ≤ c ∧ c ≤ 4

structure Local (a : Board) : Prop where
  r42 : ¬left (a 42 0)
  l43 : left (a 43 0)
  r45 : ¬left (a 45 0)
  l46 : left (a 46 0)
  t : left (a 43 1)
  u : left (a 44 1)
  v : ¬left (a 44 2)
  w : ¬left (a 45 2)

theorem northBlocked (d : Closed a n) (lt : i<n) (c : Local a) :
    orbit a i ≠ (43,1,0) ∧ orbit a i ≠ (45,1,0) := by
  rcases c with ⟨r,l,s,m,_⟩
  unfold left at r l s m
  constructor
  · exact block d lt (x:=42) (p:=(43,0,1)) (by decide)
      (by simp [F,val,nextPose,r]) (by simp [F,val,nextPose,l])
      (by unfold legal;decide) (by decide) (by decide)
  · exact block d lt (x:=46) (p:=(45,0,3)) (by decide)
      (by simp [F,val,nextPose,m]) (by simp [F,val,nextPose,s])
      (by unfold legal;decide) (by decide) (by decide)

theorem corner (c : Local a) :
    F a T=(44,1,1) ∧ F a (44,1,1)=(44,2,0) ∧
    F a (44,2,0)=(45,2,1) ∧ F a (45,2,1)=G := by
  rcases c with ⟨_,_,_,_,r,l,s,m⟩
  unfold left at r l s m
  simp [G,F,val,nextPose,r,l,s,m]

theorem upper (d : Closed a n) (lt : i<n) (c : Local a)
    (y : (orbit a i).2.1=1) (x : (orbit a i).1=43 ∨ (orbit a i).1=45) :
    orbit a i=T ∨ orbit a i=G := by
  have b := northBlocked d lt c
  have h := admissible a i
  generalize orbit a i=z at *
  rcases z with ⟨u,v,w⟩
  simp [legal,T,G] at x y b h ⊢
  omega

theorem beforeG (c : Local a) (eq : orbit a i=G) :
    4 ≤ i ∧ orbit a (i-4)=T := by
  obtain ⟨p,q,r,s⟩ := corner c
  have one := predecessor (by unfold legal;decide) s (by decide) eq
  have two := predecessor (by unfold legal;decide) r (by decide) one.2
  have three := predecessor (by unfold legal;decide) q (by decide) two.2
  have four := predecessor (by unfold legal;decide) p (by decide) three.2
  exact ⟨by omega,four.2⟩

theorem afterT (d : Closed a n) (lt : i<n) (c : Local a) (eq : orbit a i=T) :
    i+4<n ∧ orbit a (i+4)=G := by
  obtain ⟨p,q,r,s⟩ := corner c
  have step {k : Nat} {z : Pose} (h : k<n) (u : orbit a (k+1) = z)
      (ne : z≠H) : k+1<n := by
    apply Nat.lt_of_not_ge
    intro e
    rw [show k+1=n by omega,d.close] at u
    exact ne u.symm
  have e1 : orbit a (i+1)=(44,1,1) := by rw [orbit,eq,p]
  have e2 : orbit a (i+2)=(44,2,0) := by rw [orbit,e1,q]
  have e3 : orbit a (i+3)=(45,2,1) := by rw [orbit,e2,r]
  have e4 : orbit a (i+4)=G := by rw [orbit,e3,s]
  exact ⟨step (step (step (step lt e1 (by decide)) e2 (by decide)) e3 (by decide)) e4 (by decide), e4⟩
theorem southStays (d : Closed a n) (le : i≤j) (lt : j<n)
    (low : (orbit a i).2.1<0) : (orbit a j).2.1<0 := by
  obtain ⟨k,pos,bound,fixed⟩ := crossed low
  induction j with
  | zero => exact (show i = 0 by omega) ▸ low
  | succ j ih =>
    by_cases same : i=j+1
    · exact same ▸ low
    have y := ih (by omega) (by omega)
    apply Int.lt_of_not_ge
    intro hi
    have up : rev (orbit a (j+1))=orbit a (j+1) := by
      rw [orbit]
      exact ascent (admissible _ j) (val a (orbit a j)) y hi
    have e := secondFixed (atHomeSymmetric d.reachable) (n:=j+1)
      (fun m u v => d.first _ u (by omega)) pos (by omega) fixed up
    exact d.first _ (by omega) lt e

def reflIdx (n i : Nat) := n-1-i
theorem partner (d : Closed a n) (lt : i<n) :
    (orbit a (reflIdx n i)).1=(orbit a i).1 ∧
    (orbit a (reflIdx n i)).2.1= -1-(orbit a i).2.1 := by
  have s := atHomeSymmetric d.reachable
  have f := reflect s d.close (reflIdx n i) (by unfold reflIdx;omega)
  rw [show n-reflIdx n i=i+1 by unfold reflIdx;omega,orbit] at f
  rw [← f]
  exact (backwards s (admissible _ i)).2

theorem unique (d : Closed a n) (lt : i<n) (jt : j<n) (e : orbit a i=orbit a j) :
    i=j := by
  rcases Nat.lt_trichotomy i j with x|x|x
  · exact False.elim (d.first _ (by omega) (by omega) (noCollision a x e))
  · exact x
  exact False.elim (d.first _ (by omega) (by omega) (noCollision a x e.symm))

def site (p : Pose) (x y : Int) := p.1=x ∧ p.2.1=y
def deciding (p : Pose) := (p.1=43 ∨ p.1=45) ∧ (p.2.1=1 ∨ p.2.1= -2)

theorem starts (d : Closed a n) (c : Local a) (lt : j<n) (v : deciding (orbit a j)) :
    ∃ k, k<n ∧ orbit a k=T := by
  have u : ∃ t, t<n ∧ (orbit a t).2.1=1 ∧ ((orbit a t).1=43 ∨ (orbit a t).1=45) := by
    rcases v with ⟨x,y|y⟩
    · exact ⟨_,lt,y,x⟩
    have r := partner d lt
    exact ⟨reflIdx n j,by unfold reflIdx;omega,by omega,by omega⟩
  obtain ⟨k,l,y,x⟩ := u
  rcases upper d l c y x with e|e
  · exact ⟨k,l,e⟩
  exact ⟨k-4,by omega,(beforeG c e).2⟩

theorem allUpper (d : Closed a n) (c : Local a) (lt : i<n) (eq : orbit a i=T) (jt : j<n) :
    (site (orbit a j) 43 1 ↔ j=i) ∧ (site (orbit a j) 45 1 ↔ j=i+4) := by
  have g := afterT d lt c eq
  constructor
  · constructor
    · rintro ⟨x,y⟩
      rcases upper d jt c y (.inl x) with e|e
      · exact unique d jt lt (e.trans eq.symm)
      simp [e,G] at x
    rintro rfl
    rw [eq]
    exact ⟨rfl,rfl⟩
  constructor
  · rintro ⟨x,y⟩
    rcases upper d jt c y (.inr x) with e|e
    · simp [e,T] at x
    exact unique d jt g.1 (e.trans g.2.symm)
  rintro rfl
  rw [g.2]
  exact ⟨rfl,rfl⟩

/-- All four departures, their order, the two gaps of four and the absence
    of any other reads of these sites, without a west-route assumption. -/
theorem quartet (r : Reach a H) (t : Trip a b H l) (c : Local a)
    (lt : j<l.length) (v : deciding (orbit a j)) :
    ∃ i, orbit a i=T ∧ orbit a (i+4)=G ∧ i+4<l.length-1-(i+4) ∧
    ∀ k, k<l.length →
      (site (orbit a k) 43 1 ↔ k=i) ∧ (site (orbit a k) 45 1 ↔ k=i+4) ∧
      (site (orbit a k) 45 (-2) ↔ k=l.length-1-(i+4)) ∧
      (site (orbit a k) 43 (-2) ↔ k=l.length-1-i) := by
  have d := closed r t
  obtain ⟨i,h,e⟩ := starts d c lt v
  have g := afterT d h c e
  refine ⟨i,e,g.2,?_,?_⟩
  · have z := partner d g.1
    rw [g.2] at z
    apply Nat.lt_of_not_ge
    intro le
    have low := southStays d (i:=reflIdx l.length (i+4)) le g.1 (by rw [z.2]; decide)
    rw [g.2] at low
    exact (by decide : ¬ G.2.1<0) low
  intro k kt
  have u := allUpper d c h e kt
  have x := allUpper d c h e (j:=reflIdx l.length k) (by unfold reflIdx;omega)
  have y := partner d kt
  refine ⟨u.1,u.2,?_⟩
  unfold site at x ⊢
  unfold reflIdx at x y
  omega

def walk (a : Board) (p : Pose) : Nat → Pose
  | 0 => p
  | k+1 => F a (walk a p k)

theorem shift (eq : orbit a i=T) (k : Nat) :
    orbit a (i+k) = walk a T k := by
  induction k with
  | zero => exact eq
  | succ k ih => rw [← Nat.add_assoc,orbit,ih,walk]

/-- Conditional on the finite prefix. Compare the clock of the fixed
    crossing with the clock of the first return, without unrolling the
    reflected half of the field. -/
theorem crossing (d : Closed a n) (k : Nat) (pos : 0<k) (lt : k<n)
    (fix : rev (orbit a k)=orbit a k) : n=k+k := by
  have s := atHomeSymmetric d.reachable
  have endpt : orbit a (k+k)=H := by
    rw [midpoint s fix k (by omega),Nat.sub_self]
    rfl
  rcases Nat.lt_trichotomy n (k+k) with h|h|h
  · have eq := midpoint s fix (n-k) (by omega)
    rw [show k+(n-k)=n by omega,d.close] at eq
    have home : ∀ z : Pose, rev z=H → legal z → z=H := by
      rintro ⟨x,y,t⟩ e v
      simp only [legal] at v
      have cases' : t=0 ∨ t=1 ∨ t=2 ∨ t=3 := by omega
      rcases cases' with rfl|rfl|rfl|rfl <;> simp [rev,H] at e ⊢ <;> omega
    exact False.elim (d.first _ (by omega) (by omega) (home _ eq.symm (admissible _ _)))
  · exact h
  exact False.elim (d.first _ (by omega) h endpt)

structure Arc (a : Board) : Prop where
  avoids : ∀ k, k≤416 → walk a T k ≠ H
  west : walk a T 315=W
  cross : walk a T 416=M

theorem spacing (d : Closed a n) (lt : i<n) (eq : orbit a i=T) (arc : Arc a) :
    orbit a (i+315)=W ∧ n-1-(i+4)=i+827 ∧ n-1-i=i+831 := by
  have l : i+416<n := by
    apply Nat.lt_of_not_ge
    intro early
    have r := shift eq (n-i)
    rw [show i+(n-i)=n by omega,d.close] at r
    exact arc.avoids _ (by omega) r.symm
  have t := crossing d (i+416) (by omega) l (by rw [shift eq,arc.cross];rfl)
  exact ⟨(shift eq 315).trans arc.west,by omega,by omega⟩

open Histories37
theorem counts :
    count ⟨false,false,false,false⟩=10 ∧ count ⟨true,false,false,false⟩=6 ∧
    count ⟨true,false,true,false⟩=4 ∧ count ⟨true,false,true,true⟩=2 ∧
    count ⟨true,true,true,true⟩=1 := by decide +kernel

#print axioms quartet
#print axioms spacing
#print axioms counts
end Quartet37
