import Square60

/- Liam Welsh (lcww1). Extend the closing-board rule to simple excursions
   that revisit a cell in different headings. The two paths are frozen.
   Neither input includes the outcomes of the subsequent physical walk. -/
namespace Count60
open West Flow Paint Survival Square60
variable {a b : Board} {U L : List Pose} {z : Pose}

def quota (b : Board) (U : List Pose) (z : Pose) :=
  (val b z + (U.map site).count (site z)) % 10

def next (b : Board) (U : List Pose) (z : Pose) :=
  nextPose z (quota b U z)

/-- The digit after writing the whole list depends on the number of
   occurrences of the cell. No assumption of distinct sites is needed. -/
theorem counted (h : val b z < 10) (U : List Pose) :
    val (write b U) z = quota b U z := by
  induction U generalizing b with
  | nil => simpa [write,quota] using (Nat.mod_eq_of_lt h).symm
  | cons p ps ih =>
    change val (write (update b p) ps) z = _
    by_cases e : same z p
    · have eq : site p = site z := by symm; exact Prod.ext e.1 e.2
      have changed : val (update b p) z = (val b z+1)%10 := by
        rw [atCell e,change,atCell (b:=b) e]
      rw [ih (by rw [changed]; omega)]
      simp only [quota,changed,List.map_cons,eq,List.count_cons_self]
      omega
    · have neq : site p ≠ site z := Ne.symm (by simpa only [Ne,same,site,Prod.mk.injEq] using e)
      rw [ih (by rw [away b e]; exact h)]
      simp [quota,away b e,neq]

theorem nextMap (r : Reach a H) (U : List Pose) :
    F (write a U) = next a U := by
  obtain ⟨_,k⟩ := atHome r
  funext p
  unfold next F
  rw [counted (k.2.2 p)]

/-- Predict the full next trip from the starting board and counts on the
   initial frozen return. Both paths must be nonempty simple home returns. -/
theorem consecutive (r : Reach a H)
    (old : Path (F a) H U H) (u : U.Nodup) (moving : U ≠ [])
    (new : Path (next a U) H L H) (d : L.Nodup) (again : L ≠ []) :
    (play a H U.length).1.map Prod.fst = U ∧
    (play a H U.length).2 = H ∧
    (play (write a U) H L.length).1.map Prod.fst = L ∧
    (play (write a U) H L.length).2 = H ∧
    (∀ p, Reaches (F (write a U)) H p ↔ p ∈ L) ∧
    H ∉ U.tail ∧ H ∉ L.tail ∧ Reach (write (write a U) L) H := by
  have starts : ∀ {f : Pose → Pose} {A : List Pose},
      Path f H A H → A.Nodup → A ≠ [] → H ∈ A ∧ H ∉ A.tail := by
    intro f A path nd n
    cases path with
    | nil => contradiction
    | step => exact ⟨List.mem_cons_self ..,(List.nodup_cons.mp nd).1⟩
  have member : ∀ {f : Pose → Pose} {x y w : Pose} {A : List Pose},
      Path f x A y → w ∈ A → Reaches f x w := by
    intro f x y w A path m
    induction path with
    | nil => simp at m
    | @step v y ys _ ih =>
      rcases List.mem_cons.mp m with e|e
      · subst w; exact ⟨[],.nil _⟩
      · obtain ⟨l,k⟩ := ih e
        exact ⟨v::l,.step k⟩
  rw [←nextMap r U] at new
  obtain ⟨⟨p,h⟩,rr⟩ := literal r old u
  obtain ⟨⟨q,k⟩,fin⟩ := literal rr new d
  refine ⟨p,h,q,k,?_,(starts old u moving).2,(starts new d again).2,fin⟩
  intro w
  exact ⟨fun e => Classical.byContradiction (fun n => misses new again n e),member new⟩

#print axioms counted
#print axioms nextMap
#print axioms consecutive
end Count60
