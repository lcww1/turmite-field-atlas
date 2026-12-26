import Stable32

/- Every legal pose on a board reached from the blank board lies on a
   finite frozen circuit. No finite torus or fixed support bound is assumed.
   Invalid headings are outside the physical problem and are fixed by G. -/
namespace Cycles32
open West Flow Paint Survival
noncomputable def G (a : Board) (p : Pose) :=
  open scoped Classical in if legal p then F a p else p
theorem onLegal {p : Pose} (a : Board) (ok : legal p) : G a p = F a p := by
  simp [G,ok]

variable {a b : Board} {p z : Pose} {l : List Pose}

def Closed (f : Pose → Pose) (us : List Pose) := ∀ u ∈ us, f u ∈ us
def Covered (f : Pose → Pose) := ∀ p, ∃ us, p ∈ us ∧ Closed f us

theorem blank : Covered (G (fun _ _ => 0)) := by
  intro u
  let b : Board := fun _ _ => 0
  by_cases ok : legal u
  · have full : F b (F b (F b (F b u))) = u := by
      obtain ⟨x,y,h⟩ := u
      have lim : h < 4 := ok.1
      rcases show h=0 ∨ h=1 ∨ h=2 ∨ h=3 by omega with rfl|rfl|rfl|rfl <;>
        simp [F,b,val,nextPose] <;> omega
    refine ⟨[u,F b u,F b (F b u),F b (F b (F b u))],by simp,?_⟩
    intro v hv
    have o1 := valid b u ok
    have o2 := valid b _ o1
    have o3 := valid b _ o2
    simp only [List.mem_cons,List.not_mem_nil,or_false] at hv
    change G b v ∈ _
    rcases hv with rfl|rfl|rfl|rfl <;> simp [G,ok,o1,o2,o3,full]
  · refine ⟨[u],by simp,?_⟩
    intro v hv
    simp only [List.mem_singleton] at hv
    subst v
    simp [G,ok]

theorem union {f : Pose → Pose} {s t : List Pose}
    (one : Closed f s) (two : Closed f t) : Closed f (s++t) := by
  intro u hu
  exact List.mem_append.mpr ((List.mem_append.mp hu).imp (one u) (two u))

theorem covered (r : Reach a p) : Covered (G a) := by
  induction r with
  | origin => exact blank
  | @step a p _ ih =>
    intro z
    let b := update a p
    let atDir (h : Nat) := G b (p.1,p.2.1,h)
    obtain ⟨s,m,c⟩ := ih z
    obtain ⟨s0,m0,c0⟩ := ih (atDir 0)
    obtain ⟨s1,m1,c1⟩ := ih (atDir 1)
    obtain ⟨s2,m2,c2⟩ := ih (atDir 2)
    obtain ⟨s3,m3,c3⟩ := ih (atDir 3)
    let us := s ++ (s0 ++ (s1 ++ (s2 ++ s3)))
    have closed : Closed (G a) us := union c (union c0 (union c1 (union c2 c3)))
    refine ⟨us,List.mem_append.mpr (.inl m),?_⟩
    intro u hu
    by_cases ok : legal u
    · by_cases here : same u p
      · obtain ⟨x,y,h⟩ := u
        obtain ⟨e,w⟩ : x=p.1 ∧ y=p.2.1 := here
        subst x; subst y
        have lim : h<4 := ok.1
        change atDir h ∈ us
        rcases show h=0 ∨ h=1 ∨ h=2 ∨ h=3 by omega with rfl|rfl|rfl|rfl <;>
          simp [us,m0,m1,m2,m3]
      · have e := closed u hu
        rwa [onLegal _ ok,F,away _ here,←F,←onLegal a ok]
    · simpa [G,ok] using hu

theorem inject (a : Board) {u v : Pose} (e : G a u = G a v) : u=v := by
  by_cases l : legal u <;> by_cases k : legal v
  · simp only [onLegal _ l,onLegal _ k] at e
    exact Paint.inject a l k e
  · simp [G,l,k] at e
    exact False.elim (k (e ▸ valid a u l))
  · simp [G,l,k] at e
    exact False.elim (l (e.symm ▸ valid a v k))
  · simpa [G,l,k] using e

/-- Generalised in the 36 trillion study so that a finite locally edited
    field can reuse the same proof without a blank-start hypothesis. -/
theorem cyclicOfCover (h : Covered (G a)) : Cyclic (G a) := by
  intro u
  obtain ⟨s,m,c⟩ := h u
  apply Classical.byContradiction
  intro missing
  have long : ∀ n : Nat, ∀ v ∈ s, Reaches (G a) u v →
      ∃ xs t, Path (G a) v xs t ∧ xs.Nodup ∧ xs ⊆ s ∧ xs.length=n := by
    intro n
    induction n with
    | zero => exact fun v _ _ => ⟨[],v,.nil _,by simp,by simp,rfl⟩
    | succ n ih =>
      intro v hv toV
      obtain ⟨xs,t,walk,nd,sub,len⟩ :=
        ih _ (c v hv) (link toV ⟨[v],.step (.nil _)⟩)
      have fresh : v ∉ xs := by
        intro mem
        have back : Reaches (G a) (G a v) v := by
          generalize G a v = w at walk ⊢
          clear nd sub len
          induction walk with
          | nil => simp at mem
          | @step y z ys _ prev =>
            rcases List.mem_cons.mp mem with h|h
            · subst y;exact ⟨[],.nil _⟩
            · obtain ⟨_,q⟩ := prev h
              exact ⟨_,.step q⟩
        have loop : ∀ w, Reaches (G a) w v → Reaches (G a) (G a v) v → Reaches (G a) (G a w) w := by
          clear hv toV walk mem back
          intro w reach
          obtain ⟨l,tour⟩ := reach
          induction tour with
          | nil => exact id
          | @step y z ys _ prev =>
            intro back0
            obtain ⟨route,path⟩ := prev back0
            have peel : ∀ w xs q, Path (G a) w xs q → q=G a y → Reaches (G a) w y ∨ w=G a y := by
              intro w xs z q
              induction q with
              | nil => exact fun eq => .inr eq
              | @step t u vs _ ih =>
                intro eq
                rcases ih eq with alt | alt
                · obtain ⟨_,g⟩ := alt
                  exact .inl ⟨_,.step g⟩
                · rw [inject a alt]
                  exact .inl ⟨[],.nil _⟩
            rcases peel _ _ _ path rfl with good|eq
            · exact link ⟨_,.step (.nil _)⟩ good
            · rw [inject a eq]
              exact ⟨[],.nil _⟩
        exact missing (loop _ toV back)
      exact ⟨_,_,.step walk,List.nodup_cons.mpr ⟨fresh,nd⟩,
        List.cons_subset.mpr ⟨hv,sub⟩,by simp [len]⟩
  obtain ⟨_,_,_,nd,sub,len⟩ := long (s.length+1) _ m ⟨[],.nil _⟩
  have le := nd.length_le_of_subset sub
  omega
theorem cyclic (r : Reach a p) : Cyclic (G a) := cyclicOfCover (covered r)
#print axioms cyclic
end Cycles32
