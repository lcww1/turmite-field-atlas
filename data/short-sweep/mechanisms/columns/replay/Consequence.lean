import Validity

/-! Conditional non-translation from a sequence of contacts with the eight-cell
box. The entries are exact physical poses. Local lengths, first exits, and
inheritance are proved, not supplied. The exterior reference, the colours at
its first gate, and nondetours/contacts outside the box remain hypotheses. -/
namespace Gate.Ports
open StripGeometry StripMotion

def shift (n : Nat) : Cell := (X n,0)
def away (n : Nat) (y : Cell) := region n y ∧ ¬ inside (shift n) y

theorem inRegion {n : Nat} {y : Cell} (h : inside (shift n) y) : region n y := by
  obtain ⟨z,h,rfl⟩ := h
  simp [Box,region,add,shift,X] at h ⊢
  omega

/-- From each exit, the ant must reach the next *entry* while staying inside the
large region and outside the small box. The antecedents supply the calculated
length and exit to the rest of the script only after actual local verification.
The final call is the already studied lower segment to the bottom gate. -/
def feed (n : Nat) : List Trip → State Nat → Prop
  | [], s => ∃ k, Within rule (away n) s k ∧ (run rule s k).head = low n
  | a::as, s => ∃ k, Within rule (away n) s k ∧
      (run rule s k).head = a.start.shift (shift n) ∧
      let u := run rule s k
      let t := run rule u a.length
      (Within rule (inside (shift n)) u a.length →
       t.head = a.exits.shift (shift n) → ¬inside (shift n) t.head.loc → feed n as t)

theorem follow {n : Nat} {as : List Trip} {s : State Nat} {q : Phase}
    (calls : feed n as s) (localOK : valid (shift n) q as s.tape) :
    ∃ k, Within rule (region n) s k ∧ (run rule s k).head = low n ∧
         valid (shift n) q [] (run rule s k).tape := by
  induction as generalizing s with
  | nil =>
    obtain ⟨k,out,goal⟩ := calls
    refine ⟨k,out.weaken (fun _ a => a.1),goal,?_⟩
    have keep := preserve (v:=shift n) (out.weaken (fun _ h => h.2))
    intro z hz
    have h := localOK z hz
    by_cases r : z.1 = -4
    · simpa only [ite_eq_left r] using h
    have old : Box (add z (1,0)) := by simp [Box,add] at hz ⊢; omega
    have m : add z (add (1,0) (shift n)) = add (add z (1,0)) (shift n) := by
      simp [add,Int.add_assoc]
    rw [ite_eq_right r,m] at h ⊢
    rw [keep _ old]
    exact h
  | cons a as ih =>
    obtain ⟨k,out,entry,cont⟩ := calls
    have keep := preserve (v:=shift n) (out.weaken (fun _ h => h.2))
    have loc := localOK _ keep
    have eq : (⟨a.start.shift (shift n),(run rule s k).tape⟩ : State Nat) = run rule s k := by
      rw [←entry]
    dsimp only at loc cont
    rw [eq] at loc
    obtain ⟨ins,exit,external,rest⟩ := loc
    obtain ⟨l,tail,goal,old⟩ := ih (cont ins exit external) rest
    refine ⟨k+(a.length+l),?_,?_,?_⟩
    · exact (out.weaken (fun _ h => h.1)).concat ((ins.weaken (fun _ h => inRegion h)).concat tail)
    · rw [run_add,run_add]
      exact goal
    · rw [run_add,run_add]
      exact old

/-- Two claims about the computed exterior only. No physical pocket colour at
a later column is supplied. -/
structure Paint (e : Exterior) : Prop where
  first : matchesAt (shift 0) (seed .evenAfter) (inlet 0 (e.track 0)).tape
  refresh : ∀ n z, Box z → z.1= -4 →
    (inlet (n+1) (e.track (n+1))).tape (add z (shift (n+1))) = 4

def poised (e : Exterior) (n t : Nat) (p : Phase) :=
  Ready e n t ∧ matchesAt (shift n) (seed p) (inlet n (actual t)).tape

/-- It suffices to supply the contacts at successive prepared gates.
This dynamical condition has not been proved for all columns. -/
def Supplies (e : Exterior) : Prop :=
  ∀ n t p, poised e n t p → ∃ as q, Protocol p as q ∧ feed n as (inlet n (actual t))

theorem phase0 {e : Exterior} (paint : Paint e) : poised e 0 1789227 .evenAfter := by
  refine ⟨ready0 e,?_⟩
  rw [←e.entered]
  exact paint.first

theorem shift_next (n : Nat) : shift (n+1) = add (1,0) (shift n) := by
  simp [shift,add,X]
  omega

/-- The tail and next lead leave all of the old box unchanged. The two
new cells are part of the exterior at the next entrance. -/
theorem inheritBox {e : Exterior} {n t' : Nat} {u : State Nat} {q : Phase}
    (paint : Paint e) (done : valid (shift n) q [] u.tape)
    (old : Within rule (base n) u 181)
    (eq : actual t' = run rule u 181) (ready : Ready e (n+1) t') :
    matchesAt (shift (n+1)) (seed q) (inlet (n+1) (actual t')).tape := by
  have climb := compareWithin ready (e.climb _) (top_before _)
  rw [shift_next]
  apply nextPhase done
  · intro z hz
    have prev : ¬base n (add z (shift n)) := by
      have h := inRegion (n:=n) (y:=add z (shift n)) ⟨z,hz,rfl⟩
      exact fun g => g.2 h
    have next : ¬top (n+1) (add z (shift n)) := by
      simp [top,add,shift,X,Box] at hz ⊢
      omega
    unfold inlet
    rw [climb.unchanged next,eq,old.unchanged prev]
  · intro z hz right
    have new : firstFree (n+1) (add z (shift (n+1))) := by
      right
      simp [free,region,X,shift,add,right]; omega
    rw [←shift_next,←(transport e ready).2 _ new]
    exact paint.refresh n z hz right

theorem advance {e : Exterior} (paint : Paint e) (calls : Supplies e) {n t : Nat} {p : Phase}
    (here : poised e n t p) :
    ∃ u q, t+(n+1) ≤ u ∧ poised e (n+1) u q ∧
      ∀ i, t ≤ i → i < u → (actual i).head.loc.1 ≤ X n := by
  obtain ⟨as,q,paths,gaps⟩ := calls n t p here
  obtain ⟨k,stay,found,saved⟩ := follow gaps (physical paths here.2)
  have hc := transport e here.1
  let a := run rule (inlet n (actual t)) k
  have arrived : agree (free n) (skip n (e.track n)) a := by
    refine ⟨found.symm,?_⟩
    intro z hz
    exact (hc.2 z (free_before n z hz)).trans (stay.unchanged hz).symm
  have post := compare arrived ((e.exitPart n).weaken (fun _ h=>h.2))
  rw [e.lands n] at post
  have finish : actual (t + (lead n+k+181)) = run rule a 181 := by
    unfold a inlet actual
    rw [run_add,run_add,run_add]
  have ready : Ready e (n+1) (t + (lead n+k+181)) := by
    unfold Ready
    rw [finish]
    refine ⟨post.1,fun z hz => post.2 z ?_⟩
    simpa [firstFree] using hz
  have tail := compareWithin arrived (e.exitPart n) (fun _ h=>h.2)
  have fresh := inheritBox paint saved tail finish ready
  refine ⟨t+(lead n+k+181),q,by unfold lead; omega,⟨ready,fresh⟩,?_⟩
  have pre := compareWithin here.1 (e.climb n) (top_before n)
  let F := fun z : Cell => z.1 ≤ X n
  have p1 : Within rule F (actual t) (lead n) := pre.weaken (fun _ h=>h.1)
  have p2 : Within rule F (inlet n (actual t)) k := stay.weaken (by
    intro z hz; unfold F; have := hz.1; omega)
  have p3 : Within rule F a 181 := tail.weaken (fun _ h=>h.1)
  have small : Within rule F (actual t) (lead n+k+181) := by
    apply (p1.concat p2).concat
    rw [run_add]
    exact p3
  intro s h1 h2
  rw [show s=t+(s-t) by omega]
  unfold actual
  rw [run_add]
  exact small _ (by omega)

theorem laterPort {e : Exterior} (paint : Paint e) (calls : Supplies e) (n : Nat) :
    ∃ t p, n ≤ t ∧ poised e n t p := by
  induction n with
  | zero => exact ⟨1789227,.evenAfter,by decide,phase0 paint⟩
  | succ n ih =>
    obtain ⟨t,p,_,s⟩ := ih
    obtain ⟨u,q,small,g,_⟩ := advance paint calls s
    exact ⟨u,q,by omega,g⟩

/-- The local port condition and a reference exterior force unbounded fresh
maxima separated by intervals of unbounded length. This precludes every
eventual translation, for any fixed lag and displacement. -/
theorem noHighwayOfContacts {e : Exterior} (paint : Paint e) (calls : Supplies e)
    (period start : Nat) (hp : 0 < period) (drift : Cell) :
    ¬ ∀ t, start ≤ t → (actual (t+period)).head.loc = add (actual t).head.loc drift := by
  intro h
  obtain ⟨t,p,ht,r⟩ := laterPort paint calls (period+start)
  obtain ⟨u,q,hu,g,bound⟩ := advance paint calls r
  have a := congrArg Prod.fst (h t (by omega))
  have b := congrArg Prod.fst (h (u-period) (by omega))
  rw [Nat.sub_add_cancel (by omega: period ≤ u)] at b
  have c := bound (t+period) (by omega) (by omega)
  have d := bound (u-period) (by omega) (by omega)
  have f := marked r.1
  have l := marked g.1
  simp only [add] at a b
  rw [f] at a
  rw [l] at b
  unfold X at b c d a
  omega

#print axioms follow
#print axioms inheritBox
#print axioms advance
#print axioms noHighwayOfContacts
end Gate.Ports
