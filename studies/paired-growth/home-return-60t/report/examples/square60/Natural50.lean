import Excursion
import Forward

/- Liam Welsh (lcww1). A natural trip cannot first replace a prefix by
   a different route if its remaining trip lies beyond the target.
   Paths list departures, without the terminal pose. -/
namespace Natural50
open West Flow Paint Survival

variable {a b : Board} {p x Z : Pose} {l D L : List Pose}

/-- All departures up to the first return use the same exits both before
and after the write at p. Here D is read on the board *before* the write. -/
theorem tailStable (r : Reach a H) (t : Trip a b p l) (ok : p ≠ H ∨ l = [])
    (tail : Path (F b) (F b p) D H) (nh : H ∉ D) :
    Path (F (update b p)) (F b p) D H := by
  obtain ⟨i,linkage⟩ := atHome r
  have old := track linkage t
  have new := track linkage (Trip.next t ok)
  let c := update b p
  suffices aux : ∀ {u : Pose} {ys : List Pose}, Path (F b) u ys H →
      H ∉ ys → legal u → i u = i H → (u ∉ p::l ∨ u = H) → Path (F c) u ys H by
    exact aux tail nh new.current new.colour new.fresh
  intro u ys path
  generalize eh : H = finish at path
  induction path with
  | nil =>
    intro _ _ _ _
    exact .nil _
  | @step u v ys _ ih =>
    subst v
    intro no legalU col outside
    have ne : u ≠ H := fun e => no (e ▸ List.mem_cons_self ..)
    have fresh := outside.resolve_right ne
    have prior := old.frozen u legalU col (fun h => fresh (List.mem_cons_of_mem _ h))
    have now := new.frozen u legalU col fresh
    apply Path.step
    rw [show F c u = F b u from now.trans prior.symm]
    apply ih rfl (fun h => no (List.mem_cons_of_mem _ h)) (valid b u legalU)
    · rw [prior, ← linkage.1 _ legalU, col]
    · by_cases e : F b u = H
      · exact .inr e
      left
      intro bad
      obtain ⟨q,hq,eq⟩ := new.previous _ (List.mem_cons_of_mem _ bad) e
      have ident := Paint.inject a (new.earlier q hq).1 legalU (eq.trans prior)
      exact fresh (ident ▸ hq)

/-- The first modified exit either does not occur along L or takes us
to the old physical successor of p, followed by its unchanged tail. -/
private theorem splitPath (validX : legal x) (validP : legal p)
    (route : Path (F b) x L Z) (outside : p ∉ L) (early : Z ∉ L)
    (tail : Path (F (update b p)) (F b p) D H) (miss : Z ∉ D) :
    Path (F (update b p)) x L Z ∨
      ∃ R, Path (F (update b p)) x R H ∧ R ≠ [] ∧ Z ∉ R := by
  induction route with
  | nil => exact .inl (.nil _)
  | @step u v ys _ ih =>
    by_cases eq : F (update b p) u = F b u
    · rcases ih (valid b u validX) (fun m => outside (List.mem_cons_of_mem _ m))
          (fun m => early (List.mem_cons_of_mem _ m)) miss with left|⟨R,w,_,m⟩
      · left
        apply Path.step
        rw [eq]
        exact left
      · right
        refine ⟨u :: R, .step ?_, by simp, ?_⟩
        · rw [eq]
          exact w
        · exact fun h => (List.mem_cons.mp h).elim
            (fun e => early (List.mem_cons.mpr (.inl e))) m
    · have atSite : same u p := by
        apply Classical.byContradiction
        intro no
        apply eq
        unfold F
        rw [away b no]
      have moved : F (update b p) u = F b p := by
        apply Paint.swap validX validP atSite
        · intro e
          exact outside (List.mem_cons.mpr (.inl e.symm))
        · intro iff
          apply eq
          unfold F
          rw [atCell (b:=b) atSite]
          exact Paint.keep _ iff
      right
      refine ⟨u :: D, .step ?_, by simp, ?_⟩
      · rw [moved]
        exact tail
      · exact fun h => (List.mem_cons.mp h).elim
          (fun e => early (List.mem_cons.mpr (.inl e))) miss

/-- No first detour. Neither future switches nor any later orbit membership
are hypotheses. The suffix and prefix are both measured before this write. -/
theorem cutOrSame (r : Reach a H) (t : Trip a b p l) (ok : p ≠ H ∨ l = [])
    (route : Path (F b) H L Z) (outside : p ∉ L) (early : Z ∉ L)
    (tail : Path (F b) (F b p) D H) (nh : H ∉ D) (miss : Z ∉ D) :
    Path (F (update b p)) H L Z ∨ ¬ Reaches (F (update b p)) H Z := by
  obtain ⟨_,k⟩ := atHome r
  have legalH : legal H := by simp [legal,H]
  rcases splitPath legalH (track k t).current route outside early
      (tailStable r t ok tail nh) miss with sameRoute|⟨_,closed,nz,none⟩
  · exact .inl sameRoute
  · exact .inr (misses closed nz none)


/-- This is an assertion about the writing trajectory up to the first
loss or the return home. Later reconnections are left unconstrained. -/
def protectedUntilLoss (L : List Pose) (Z : Pose) : Nat → Board → Pose → Prop
  | 0, _, _ => True
  | n+1, b, p =>
    let g := update b p
    (¬ Reaches (F g) H Z) ∨ (Path (F g) H L Z ∧ protectedUntilLoss L Z n g (F b p))

/-- The only route hypotheses are on the initial field b, which may be
mid-trip. The old remaining walk S cannot leave its original trajectory
before home. If the target is behind the head on a simple circuit, every
write keeps the identical route up to the first loss. -/
theorem noFirstDetour {S : List Pose}
    (r : Reach a H) (t : Trip a b p l)
    (route : Path (F b) H L Z) (early : Z ∉ L)
    (future : Path (F b) p S H) (nh : H ∉ S) (miss : Z ∉ S)
    (split : ∀ u ∈ S, u ∉ L) :
    protectedUntilLoss L Z S.length b p := by
  induction S generalizing b p l with
  | nil => trivial
  | cons u xs ih =>
    cases future with
    | step rest =>
      have ok : u ≠ H ∨ l = [] :=
        .inl (fun e => nh (List.mem_cons.mpr (.inl e.symm)))
      have noH : H ∉ xs := fun h => nh (List.mem_cons_of_mem _ h)
      have noZ : Z ∉ xs := fun h => miss (List.mem_cons_of_mem _ h)
      have out := split u (List.mem_cons_self ..)
      rw [List.length_cons,protectedUntilLoss]
      rcases cutOrSame r t ok route out early rest noH noZ with path|cut
      · exact .inr ⟨path,ih (.next t ok) path (tailStable r t ok rest noH) noH noZ
          (fun v h => split v (List.mem_cons_of_mem _ h))⟩
      · exact .inl cut


/-- Test the opening board itself. Initial trip labels still agree on the
entire untravelled tail. No departure from that tail has occurred yet. -/
private theorem futureColour {i : Label} (k : linked a i i) (t : Trip a b p l)
    (tail : Path (F b) p D H) (nh : H ∉ D) :
    ∀ z ∈ D, legal z ∧ i z = i H ∧ z ∉ l := by
  have good := track k t
  suffices aux : ∀ {u : Pose} {ys : List Pose}, Path (F b) u ys H →
      H ∉ ys → legal u → i u = i H → (u ∉ l ∨ u = H) →
      ∀ z ∈ ys, legal z ∧ i z = i H ∧ z ∉ l by
    exact aux tail nh good.current good.colour good.fresh
  intro u ys path
  generalize eh : H = finish at path
  induction path with
  | nil => simp
  | @step u v ys _ ih =>
    subst v
    intro no validU col fresh z mem
    have ne : u ≠ H := fun e => no (e ▸ List.mem_cons_self ..)
    have now := fresh.resolve_right ne
    rcases List.mem_cons.mp mem with eq|later
    · subst z
      exact ⟨validU,col,now⟩
    have prior := good.frozen u validU col now
    apply ih rfl (fun h => no (List.mem_cons_of_mem _ h)) (valid b u validU) _ _ z later
    · rw [prior, ← k.1 _ validU, col]
    · by_cases e : F b u = H
      · exact .inr e
      left
      intro bad
      obtain ⟨q,hq,eq⟩ := good.previous _ (List.mem_cons_of_mem _ bad) e
      exact now (Paint.inject a (good.earlier q hq).1 validU (eq.trans prior) ▸ hq)

/-- A cell with both legal departures still ahead must have an odd digit.
This is a necessary test on any natural partial trip, not a converse. -/
theorem oddAhead {u v : Pose} (r : Reach a H) (t : Trip a b p l)
    (tail : Path (F b) p D H) (nh : H ∉ D)
    (m : u ∈ D) (n : v ∈ D) (site : same u v) (diff : u ≠ v) :
    val b u % 2 = 1 := by
  obtain ⟨i,k⟩ := atHome r
  have g := track k t
  obtain ⟨lu,cu,fu⟩ := futureColour k t tail nh u m
  obtain ⟨lv,cv,fv⟩ := futureColour k t tail nh v n
  have never : ∀ w ∈ l, ¬ same u w := by
    intro w h s
    have ne : u ≠ w := fun e => fu (e.symm ▸ h)
    have eq := triple lu lv (g.earlier w h).1 site s diff ne
    exact fv (eq.symm ▸ h)
  rw [g.untouched _ never]
  exact (k.2.1 u v lu lv site diff).mp (cu.trans cv.symm)

#print axioms oddAhead

#print axioms noFirstDetour

#print axioms tailStable
#print axioms cutOrSame
end Natural50
