import Survival
/- Transport of a frozen circuit through edits at arbitrary many contacts.
   The first return lemma applies to any deterministic successor map.
   The anti-cyclic order is a separate geometric hypothesis. -/
namespace Contacts36
open Survival
variable {X I : Type} {f g : X → X} {r : I → I} {a : I → X}
  {x y z : X} {xs ys : List X} {i j : I}

theorem here (g : X → X) (x : X) : Reaches g x x := ⟨[],.nil _⟩

theorem visit (h : Path g x xs y) (e : z ∈ xs) : Reaches g x z ∧ Reaches g z y := by
  induction h with
  | nil => contradiction
  | @step x y xs u ih =>
    rcases List.mem_cons.mp e with rfl | m
    · exact ⟨here _ _,_,.step u⟩
    · obtain ⟨⟨l,p⟩,v⟩ := ih m
      exact ⟨⟨_,.step p⟩,v⟩

theorem remove (first : Path g x xs y) (away : z ∉ xs) (second : Path g x ys z) :
    ∃ rest, Path g y rest z ∧ rest.length ≤ ys.length := by
  induction first generalizing ys with
  | nil => exact ⟨_,second,Nat.le_refl _⟩
  | @step x y xs _ ih =>
    cases second with
    | nil => exact False.elim (away (List.mem_cons_self ..))
    | step t =>
      obtain ⟨l,w,len⟩ := ih (fun m => away (List.mem_cons_of_mem _ m)) t
      exact ⟨l,w,Nat.le_succ_of_le len⟩

/-- The return through the retained ports is complete in both directions. -/
theorem compress (inj : ∀ i j, a i=a j → i=j)
    (arc : ∀ k, ∃ l, Path g (g (a k)) l (a (r k)) ∧ ∀ t, a t ∉ l) :
    Reaches g (a i) (a j) ↔ Reaches r i j := by
  constructor
  · rintro ⟨l,w⟩
    generalize hn : l.length=n
    induction n using Nat.strongRecOn generalizing l i with
    | ind n ih =>
      cases l with
      | nil =>
        have ep : ∀ {p q : X}, Path g p [] q → p=q := by intro p q h;cases h;rfl
        rw [inj _ _ (ep w)]
        exact here _ _
      | cons x l =>
        cases w with
        | step v =>
          obtain ⟨p,first,ne⟩ := arc i
          obtain ⟨b,s,le⟩ := remove first (ne j) v
          have lower : b.length<n := by simp only [List.length_cons] at hn;omega
          obtain ⟨q,t⟩ := ih b.length lower b s rfl
          exact ⟨_,.step t⟩
  · rintro ⟨l,t⟩
    induction t with
    | nil => exact here _ _
    | @step u v l p ih =>
      obtain ⟨xs,q,_⟩ := arc u
      exact link ⟨_,.step q⟩ ih

/-- Old A and B circuits meet only at the edited sites for purposes of
    this contraction. All unchanged interiors may have arbitrary length. -/
structure Two (f g : X → X) (a b : I → X) (s t : I → I)
    (A B : I → List X) : Prop where
  inj : ∀ i j, a i=a j → i=j
  apart : ∀ i j, a i ≠ b j
  outA : ∀ i, g (a i) = f (b i)
  outB : ∀ i, g (b i) = f (a i)
  arcA : ∀ i, Path f (f (a i)) (A i) (a (s i))
  arcB : ∀ i, Path f (f (b i)) (B i) (b (t i))
  steadyA : ∀ i, SameOn f g (A i)
  steadyB : ∀ i, SameOn f g (B i)
  clearA : ∀ i j, a j ∉ A i
  clearB : ∀ i j, a j ∉ B i

variable {b : I → X} {s t : I → I} {A B : I → List X}
theorem firstReturn (h : Two f g a b s t A B) (u : I) :
    Path g (g (a u)) (B u ++ b (t u) :: A (t u)) (a (s (t u))) := by
  rw [h.outA]
  refine concat (keep (h.arcB u) (h.steadyB u)) (.step ?_)
  rw [h.outB]
  exact keep (h.arcA _) (h.steadyA _)

theorem order (h : Two f g a b s t A B) :
    Reaches g (a i) (a j) ↔ Reaches (fun z => s (t z)) i j := by
  apply compress h.inj
  intro u
  refine ⟨_,firstReturn h u,?_⟩
  intro v
  simp [h.clearA,h.clearB,h.apart]

theorem separatePorts (h : Two f g a b s t A B) (rev : ∀ k, s (t k)=k) :
    Reaches g (a i) (a j) ↔ i=j := by
  rw [order h]
  have funId : (fun z => s (t z)) = id := funext rev
  rw [funId]
  constructor
  · rintro ⟨_,w⟩
    induction w with
    | nil => rfl
    | step _ ih => exact ih
  · rintro rfl;exact here _ _

/-- For reverse orders each new circuit runs along B_i and A_(t i).
    Its exact return length includes the two departures at the ports. -/
theorem stitched (h : Two f g a b s t A B) (rev : ∀ k, s (t k)=k) (u : I) :
    ∃ xs, Path g (a u) xs (a u) ∧ xs.length = (B u).length + (A (t u)).length + 2
      ∧ ∀ z, z∈xs ↔ z=a u ∨ z∈B u ∨ z=b (t u) ∨ z∈A (t u) := by
  have p := firstReturn h u
  rw [rev] at p
  exact ⟨_,.step p,by simp;omega,by intro z;simp⟩

theorem marked (h : Two f g a b s t A B) (rev : ∀ k, s (t k)=k)
    (ha : x ∈ A (t i)) (hb : y ∈ B j) :
    Reaches g x y ↔ i=j := by
  obtain ⟨l,cl,_,mx⟩ := stitched h rev i
  obtain ⟨m,cm,_,my⟩ := stitched h rev j
  obtain ⟨a₁,a₂⟩ := visit cl ((mx x).mpr (.inr (.inr (.inr ha))))
  obtain ⟨b₁,b₂⟩ := visit cm ((my y).mpr (.inr (.inl hb)))
  constructor
  · intro xy;exact (separatePorts h rev).mp (link a₁ (link xy b₂))
  · intro e;subst j;exact link a₂ b₁

#print axioms compress
#print axioms order
#print axioms stitched
#print axioms separatePorts
#print axioms marked
end Contacts36
