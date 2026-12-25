import Flow
/- A local edge-label proof of the contour property for RLLLLRRRRR.
   See Gale, Propp, Sutherland and Troubetzkoy, Further Travels with My Ant.
   Incoming labels toggle on departure. Outgoing labels differ on the two
   pending edges, which cancel on a return home. -/
namespace Paint
open West Flow
abbrev Label := Pose → Bool
def H : Pose := (0,0,0)
def val (b : Board) (p : Pose) := b p.1 p.2.1
def F (b : Board) (p : Pose) := nextPose p (val b p)
def update (b : Board) (p : Pose) := put b p (val b p)
def same (p q : Pose) : Prop := p.1=q.1 ∧ p.2.1=q.2.1
def flip (i : Label) (p q : Pose) := if q=p then !(i q) else i q
def pendingOut (i : Label) (p : Pose) := flip (flip i p) H
def linked (b : Board) (i o : Label) :=
  (∀ z, legal z → i z = o (F b z)) ∧
  (∀ p q, legal p → legal q → same p q → p ≠ q →
    (i p = i q ↔ val b p % 2 = 1)) ∧ (∀ p, val b p < 10)

def paint (p : Pose) : Bool :=
  decide ((p.1 + if p.2.2 = 1 ∨ p.2.2 = 2 then 1 else 0)%2 = 0)

theorem start : linked (fun _ _ => 0) paint (pendingOut paint H) := by
  have b : pendingOut paint H = paint := by
    funext v
    by_cases e : v=H <;> simp [pendingOut,flip,e]
  rw [b]
  refine ⟨?_,?_,by intro p;exact Nat.zero_lt_succ _⟩
  · rintro ⟨x,y,d⟩ l
    have s : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by simp [legal] at l;omega
    rcases s with rfl|rfl|rfl|rfl <;> simp [paint,F,val,nextPose] <;> omega
  · rintro ⟨x,y,d⟩ ⟨a,c,e⟩ l k h ne
    simp [legal,same] at l k h ne
    simp [paint,val]
    repeat' first | omega | split

theorem moved (i : Label) (p z : Pose) :
    pendingOut (flip i p) z = flip (pendingOut i p) z := by
  funext q
  simp only [pendingOut,flip]
  (repeat' first | rfl | split | simp_all)

theorem valid (b : Board) (p : Pose) (a : legal p) : legal (F b p) :=
  (balance p (val b p) 0 0 a).1

theorem source {p q : Pose} {c d : Nat} (k : nextPose p c = nextPose q d) :
    same p q := by
  rcases p with ⟨x,y,h⟩
  rcases q with ⟨u,v,r⟩
  simp only [nextPose] at k
  simp only [same]
  split at k <;> split at k <;> simp at k <;> omega

theorem triple {p q r : Pose} (a : legal p) (b : legal q) (c : legal r)
    (u : same p q) (v : same p r) (w : p ≠ q) (z : p ≠ r) : q = r := by
  rcases p with ⟨x,y,h⟩
  rcases q with ⟨i,j,d⟩
  rcases r with ⟨k,l,e⟩
  simp [legal,same] at *
  omega

theorem inject (b : Board) {p q : Pose} (a : legal p) (k : legal q) (e : F b p = F b q) : p = q := by
  have s := source e
  rcases p with ⟨x,y,h⟩
  rcases q with ⟨u,v,r⟩
  simp only [same] at s
  obtain ⟨rfl,rfl⟩ := s
  simp only [legal] at a k
  have hd (w : Pose) (d : Nat) : (nextPose w d).2.2 =
      (w.2.2 + if 1 ≤ d ∧ d ≤ 4 then 3 else 1) % 4 := by
    rcases w with ⟨x,y,j⟩
    simp only [nextPose];split <;> simp_all <;> omega
  have e' := congrArg (fun z : Pose => z.2.2) e
  simp only [F,hd,val] at e'
  simp;omega

theorem atCell {p q : Pose} {b : Board} (h : same p q) :
    val b p = val b q := by simp [val,h.1,h.2]
theorem change (b : Board) (p : Pose) : val (update b p) p = (val b p+1)%10 := by
  simp [val,update,put]
theorem away (b : Board) {p q : Pose} (e : ¬same q p) :
    val (update b p) q = val b q := by
  unfold val update put
  split
  · exact False.elim (e (by assumption))
  · rfl

def left (c : Nat) := 1 ≤ c ∧ c ≤ 4
instance (c : Nat) : Decidable (left c) := by unfold left;infer_instance
theorem stays {d : Nat} (h : d < 10) (odd : d%2 = 1) :
    left ((d+1)%10) ↔ left d := by unfold left;omega

theorem keep {c d : Nat} (p : Pose) (a : left d ↔ left c) :
    nextPose p d = nextPose p c := by
  rcases p with ⟨x,y,h⟩
  unfold left at a
  simp only [nextPose,a]

theorem swap {p q : Pose} {c d : Nat} (a : legal p) (l : legal q)
    (e : same p q) (w : p ≠ q) (h : ¬(left d ↔ left c)) :
    nextPose p d = nextPose q c := by
  rcases p with ⟨x,y,k⟩
  rcases q with ⟨u,v,r⟩
  simp [same,legal] at e a l w
  unfold left at h
  have turns : ((k+if 1 ≤ d ∧ d ≤ 4 then 3 else 1) % 4 : Nat) = (r+if 1 ≤ c ∧ c ≤ 4 then 3 else 1)%4 := by
    split <;> split <;> omega
  simp only [nextPose,turns,e.1,e.2]

theorem relink {b : Board} {i o : Label} {p : Pose} (a : legal p)
    (k : linked b i o) :
    linked (update b p) (flip i p) (flip o (F b p)) := by
  have unchanged (q : Pose) (h : ¬same q p) :
      F (update b p) q = F b q := by unfold F;rw [away _ h]
  have localTurn (q : Pose) (l : legal q) (e : same q p) :
      flip i p q = flip o (F b p) (F (update b p) q) := by
    have v : val (update b p) q = (val b q+1)%10 := by
      rw [atCell e,change,atCell (b:=b) e]
    by_cases stay : left ((val b q+1)%10) ↔ left (val b q)
    · have eq : F (update b p) q = F b q := by
        unfold F;rw [v];exact keep q stay
      rw [eq]
      by_cases hq : q=p
      · subst q;simp [flip,k.1 p a]
      · have diff : F b q ≠ F b p := fun h => hq (inject b l a h)
        simp [flip,hq,diff,k.1 q l]
    have par : val b q%2 ≠ 1 := fun w => stay (stays (k.2.2 q) w)
    by_cases hq : q=p
    · subst q
      obtain ⟨r,lr,eq,ne⟩ : ∃ r, legal r ∧ same p r ∧ p ≠ r := by
        refine ⟨(p.1,p.2.1,(p.2.2+2)%4),?_,⟨rfl,rfl⟩,?_⟩
        · simp only [legal] at *;omega
        · intro w
          have := congrArg (fun r : Pose => r.2.2) w
          simp only [legal] at *;omega
      have h : F (update b p) p = F b r := by
        unfold F;rw [v,← atCell (b:=b) eq];exact swap a lr eq ne stay
      have diff : F b r ≠ F b p := fun h => ne (inject b a lr h.symm)
      have w := mt (k.2.1 p r a lr eq ne).mp par
      rw [h];simp [flip,diff,← k.1 r lr]
      revert w;cases i p <;> cases i r <;> decide
    · have h : F (update b p) q = F b p := by
        unfold F;rw [v,← atCell (b:=b) e];exact swap l a e hq stay
      have w := mt (k.2.1 q p l a e hq).mp par
      rw [h];simp [flip,hq,← k.1 p a]
      revert w;cases i p <;> cases i q <;> decide
  refine ⟨?_,?_,?_⟩
  · intro q l
    by_cases s : same q p
    · exact localTurn q l s
    have e : q ≠ p := fun w => s (by subst q;exact ⟨rfl,rfl⟩)
    have diff : F b q ≠ F b p := fun h => e (inject b l a h)
    simp [unchanged q s,flip,e,diff,k.1 q l]
  · intro x y lx ly e ne
    have base := k.2.1 x y lx ly e ne
    by_cases s : same x p
    · have h : val (update b p) x = (val b x+1)%10 := by
        rw [atCell s,change,atCell (b:=b) s]
      rw [h]
      by_cases w : x=p
      · subst x;simp [flip,Ne.symm ne];revert base
        cases i p <;> cases i y <;> simp <;> omega
      · have r := triple lx ly a e s ne w
        subst y;simp [flip,w];revert base
        cases i x <;> cases i p <;> simp <;> omega
    · have u : x ≠ p := fun h => s (by subst x;exact ⟨rfl,rfl⟩)
      have v : y ≠ p := fun h => s (h ▸ e)
      simp [flip,u,v,away _ s,base]
  · intro q
    by_cases s : same q p
    · rw [atCell s,change];omega
    · rw [away b s];exact k.2.2 q

inductive Reach : Board → Pose → Prop where
  | origin : Reach (fun _ _ => 0) H
  | step {b p} : Reach b p → Reach (update b p) (F b p)

theorem colours {b : Board} {p : Pose} (r : Reach b p) :
    legal p ∧ ∃ i, linked b i (pendingOut i p) := by
  induction r with
  | origin => exact ⟨by simp [legal,H],_,start⟩
  | @step b p _ ih =>
    obtain ⟨a,i,h⟩ := ih
    refine ⟨valid b p a,flip i p,?_⟩
    rw [moved]
    exact relink a h

theorem atHome {b : Board} (s : Reach b H) : ∃ i, linked b i i := by
  obtain ⟨i,v⟩ := (colours s).2
  have eq : pendingOut i H = i := by
    funext z;by_cases e : z=H <;> simp [pendingOut,flip,e]
  rw [eq] at v
  exact ⟨i,v⟩
#print axioms atHome
end Paint
