import FiniteExit

/-! Two explicit remote old reads in one crossing. The formulation uses
the physical step of the triangle proofs. It does not assume equality
between this state type and the TurmiteLean Highway library's state type. -/
namespace Gate
open StripGeometry StripMotion

def old (t : Nat) := (actual t).tape (location t)
def mark (n i : Nat) : Cell := (X n + i - 4, 41-X n)

def markers (e : Exterior) : Prop :=
  ∀ n i : Nat, 3 ≤ i → i ≤ 4 →
    let z := mark n i
    let up := fun j => run rule (e.track n) j
    let down := fun j => run rule (skip n (e.track n)) j
    (up i).head.loc=z ∧ (up i).tape z=1 ∧
    (down (175+i)).head.loc=z ∧ (down (175+i)).tape z=2 ∧
    (∀ j, i < j → j < lead n → (up j).head.loc ≠ z) ∧
    (∀ j, j < 175+i → (down j).head.loc ≠ z)

def pulse (a b : Nat) (z : Cell) : Prop :=
  location a=z ∧ old a=1 ∧ location b=z ∧ old b=2 ∧
  ∀ j, a<j → j<b → location j ≠ z

theorem prefixAgreement {s : State Nat} {P : Cell → Prop} {n t j : Nat}
    (eq : agree P s (actual t)) (safe : Within rule P s n) (lt : j<n) :
    location (t+j)=(run rule s j).head.loc ∧
    old (t+j)=(run rule s j).tape (run rule s j).head.loc := by
  have h:=compare eq (show Within rule P s j from fun i hi=>safe i (by omega))
  unfold old location
  rw [actual_plus,←h.1]
  exact ⟨rfl,(h.2 _ (safe j lt)).symm⟩

theorem pulse_pair (e : Exterior) (hyp : Escape e) (tag : markers e)
    {n t : Nat} (ready : Ready e n t) :
    ∃ d, lead n + 181 ≤ d ∧ Ready e (n+1) (t+d) ∧
      ∀ i, 3 ≤ i → i ≤ 4 → pulse (t+i) (t+d-6+i) (mark n i) := by
  have hc:=transport e ready
  obtain ⟨k,stay,found⟩ := hyp n t ready
  let T := t+lead n+k
  have how : actual T = run rule (inlet n (actual t)) k := by
    unfold T inlet;rw [actual_plus,actual_plus]
  have landed : agree (free n) (skip n (e.track n)) (actual T) := by
    rw [how]
    refine ⟨found.symm,?_⟩
    intro z hz
    exact (hc.2 z (free_before n z hz)).trans (stay.unchanged hz).symm
  have safe := (e.exitPart n).weaken (B:=free n) (fun _ h=>h.2)
  have post:=compare landed safe
  rw [e.lands n,←actual_plus] at post
  refine ⟨lead n+k+181,by omega,?_,?_⟩
  · rw [show t+(lead n+k+181)=T+181 by unfold T;omega]
    exact ⟨post.1,fun z hz => post.2 z (by simpa [firstFree] using hz)⟩
  intro i hi gi
  obtain ⟨a,b,c,d,aa,bb⟩:=tag n i hi gi
  have safe0 := (e.climb n).weaken (top_before n)
  have l : i < lead n := by unfold lead; omega
  have first:=prefixAgreement ready safe0 l
  have last:=prefixAgreement landed safe (show 175+i < 181 by omega)
  rw [show t+(lead n+k+181)-6+i=T+(175+i) by unfold T;omega]
  refine ⟨first.1.trans a,?_,last.1.trans c,?_,?_⟩
  · rw [first.2,a];exact b
  · rw [last.2,c];exact d
  intro j g1 g2
  by_cases before : j<t+lead n
  · have h:=prefixAgreement ready safe0 (show j-t<lead n by omega)
    rw [show j=t+(j-t) by omega,h.1]
    exact aa _ (by omega) (by omega)
  by_cases after : T≤j
  · have h:=prefixAgreement landed safe (show j-T < 181 by omega)
    rw [show j=T+(j-T) by omega,h.1]
    exact bb _ (by omega)
  have bound:=stay (j-(t+lead n)) (by unfold T at after;omega)
  unfold inlet at bound
  rw [←actual_plus,←actual_plus,show t+lead n+(j-(t+lead n))=j by omega] at bound
  intro hit
  unfold location at hit
  rw [hit] at bound
  have q:=bound.1
  unfold mark at q
  dsimp only at q
  omega

def farRead (D b : Nat) : Prop :=
  old b ≠ 0 ∧ ∀ j, j < b → b ≤ j + D → location j ≠ location b

theorem long_lived {a b D : Nat} {z : Cell} (r : pulse a b z) (large : a+D < b) :
    farRead D b := by
  obtain ⟨_,_,p,h,q⟩:=r
  exact ⟨by omega,fun j h1 h2=>by rw [p]; apply q <;> omega⟩

theorem far (e : Exterior) (out : ExitAtBottom e) (tag : markers e) (D N R : Nat) :
    ∃ n t d, N ≤ t ∧ Ready e (n+1) (t+d) ∧
      ∀ i, 3 ≤ i → i ≤ 4 → (R : Int) < (mark n i).1 ∧
        t+i+D < t+d-6+i ∧ pulse (t+i) (t+d-6+i) (mark n i) ∧
        farRead D (t+d-6+i) := by
  have hyp:=exitImpliesEscape out
  obtain ⟨t,ht,r⟩:=later e hyp (N+D+R)
  obtain ⟨d,hd,ready,q⟩:=pulse_pair e hyp tag r
  unfold lead at hd
  refine ⟨N+D+R,t,d,by omega,ready,?_⟩
  intro i a b
  have signal:=q i a b
  refine ⟨?_,by omega,signal,long_lived signal (by omega)⟩
  simp only [mark,X]
  omega

#print axioms pulse_pair
#print axioms far
end Gate

