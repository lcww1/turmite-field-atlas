import Paint
/- One edited digit, identical physical itineraries through two reads.
   The actual visit count and the two clocks are checked by the run ledger. -/
namespace Parallel35
open West Paint Flow
def atTile (row : Int) (p : Pose) := p.1=45 ∧ p.2.1=row
instance (row : Int) (p : Pose) : Decidable (atTile row p) := by unfold atTile;infer_instance
def count (row : Int) (p : Pose) := if atTile row p then 1 else 0
def Matched (row : Int) (a b : Board) (k : Nat) :=
  a 45 row = (9+k)%10 ∧ b 45 row = (7+k)%10 ∧
  ∀ x y, ¬(x=45 ∧ y=row) → a x y=b x y

inductive Walk (row : Int) : Board → Pose → List Pose → Nat → Board → Pose → Prop where
  | stop (a : Board) (p : Pose) : Walk row a p [] 0 a p
  | next {a d : Board} {p q : Pose} {xs : List Pose} {n : Nat} :
    Walk row (update a p) (F a p) xs n d q →
    Walk row a p (p::xs) (count row p+n) d q

variable {row : Int} {a b d : Board} {p q : Pose} {k n : Nat} {xs : List Pose}

theorem one (m : Matched row a b k) (limit : k+count row p ≤ 2) :
    F a p=F b p ∧ Matched row (update a p) (update b p) (k+count row p) := by
  obtain ⟨x,y,diff⟩ := m
  have agree : ∀ u v, ¬(u=45 ∧ v=row) → update a p u v = update b p u v := by
    intro u v ne
    by_cases h : u=p.1 ∧ v=p.2.1
    · rcases h with ⟨rfl,rfl⟩
      have e := diff _ _ ne
      simp [update,put,val,e]
    · simp [update,put,h,diff u v ne]
  by_cases e : atTile row p
  · have i := e.1
    have j := e.2
    simp [count,e] at limit
    refine ⟨?_,?_,?_,agree⟩
    · apply Paint.keep
      have small : k=0 ∨ k=1 := by omega
      rcases small with rfl|rfl <;> simp [left,val,i,j,x,y]
    · simp [update,val,put,i,j,x,count,e];omega
    · simp [update,val,put,i,j,y,count,e];omega
  · have old := diff p.1 p.2.1 e
    have z : ¬((45:Int)=p.1 ∧ row=p.2.1) := fun u => e ⟨u.1.symm,u.2.symm⟩
    exact ⟨by simp [F,val,old],by simp [update,put,z,x,count,e],
      by simp [update,put,z,y,count,e],agree⟩

theorem itinerary (w : Walk row a p xs n d q) (m : Matched row a b k) (limit : k+n≤2) :
    ∃ c, Walk row b p xs n c q ∧ Matched row d c (k+n) := by
  induction w generalizing b k with
  | stop => exact ⟨b,.stop _ _,m⟩
  | @next a d p q xs n _ ih =>
    obtain ⟨e,u⟩ := one (p:=p) m (by omega)
    obtain ⟨c,h,g⟩ := ih u (by omega)
    rw [e] at h
    exact ⟨c,.next h,by rwa [← Nat.add_assoc]⟩

theorem third (m : Matched row a b 2) (v : legal p) (h : atTile row p) :
    (F a p).1 ≠ (F b p).1 ∨ (F a p).2.1 ≠ (F b p).2.1 := by
  rcases p with ⟨u,y,r⟩
  have hr : r=0 ∨ r=1 ∨ r=2 ∨ r=3 := by simp [legal] at v;omega
  obtain ⟨i,j⟩ := h
  simp at i j
  subst u;subst y
  rcases hr with rfl|rfl|rfl|rfl <;> simp [F,val,m.1,m.2.1,nextPose] <;> omega

#print axioms itinerary
#print axioms third
end Parallel35
