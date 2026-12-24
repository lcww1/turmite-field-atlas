import Spacing
namespace Spacing
open West Flow Paint Axis TwoRow Window
variable {g : Nat} {a : Options} {b c : Board} {i j k q f : Nat} {l : List Pose}
  {t : Bool} {seen : List Nat} {p : Pose}

def Ready (g k : Nat) (b : Board) (i : Nat) (l : List Pose) (t : Bool) :=
  ∃ f a s, fits a b ∧ contained s l ∧ safe g f k i s t a = true
def Done (g k : Nat) (b : Board) := Ready g (k+1) b 4 [] ((k+1)==g)

theorem init (hg : g ∈ [1,2,4,5]) (r : Reach b H) : Ready g 0 b 4 [] false := by
  refine ⟨130,initial,[],?_,by simp [contained],start g hg⟩
  intro j _
  have h : val b (decode j)<10 := smallDigits r _ _
  simp [initial];omega

theorem remote (r : Ready g k b i l t) (out : Outside p) :
    Ready g k (update b p) i (p::l) t := by
  obtain ⟨n,v,s,h,c,w⟩ := r
  exact ⟨n,v,s,unchanged h out,fun j m => List.mem_cons_of_mem _ (c _ m),w⟩
theorem finishRemote (r : Done g k b) (out : Outside p) : Done g k (update b p) := by
  obtain ⟨n,v,s,h,c,w⟩ := r
  exact ⟨n,v,s,unchanged h out,c,w⟩

theorem finish (s : fits a b) (ok : outcome g k t a (safe g f (k+1)) = true)
    (yes : t=true) : Done g k b := by
  subst t
  exact ⟨f,a,[],s,by simp [contained],by simpa only [outcome,ite_true] using ok⟩

structure OptionsOK (g k : Nat) (b : Board) (l : List Pose) (t : Bool) (q : Nat) : Prop where
  inside : q<16 → Ready g k b q l t
  below : q=16 → t=true → Done g k b
  enter : q=17 → k≠7 → t=false → Ready g k b 11 l true
  left : q=19 → Ready g k b 8 l t ∧ (t=true → Done g k b)
  right : q=20 → k≠7 ∧ Ready g k b 7 l t ∧ (t=true → Done g k b)

theorem casesOK (s : fits a b) (m : contained seen l)
    (ok : branches g k seen t a q (safe g f) = true) : OptionsOK g k b l t q := by
  constructor
  · intro h
    simp only [branches,ite_eq_left h] at ok
    exact ⟨f,a,seen,s,m,ok⟩
  · intro e
    subst q
    exact finish (f:=f) s (by simpa [branches] using ok)
  · intro e
    subst q
    intro hk ht
    exact ⟨f,a,seen,s,m,by simpa [branches,ht,hk] using ok⟩
  · intro e
    subst q
    simp [branches] at ok
    exact ⟨⟨f,a,seen,s,m,ok.2⟩,finish s ok.1⟩
  · intro e
    subst q
    simp [branches] at ok
    exact ⟨ok.1.1,⟨f,a,seen,s,m,ok.2⟩,finish s ok.1.2⟩

theorem jump (r : Ready g k b i l t) (h : i<16) (fresh : decode i ∉ l)
    (small : val b (decode i)<10) :
    ∃ q, expected q (F b (decode i))=true ∧
        OptionsOK g k (update b (decode i)) (decode i::l) t q := by
  obtain ⟨n,a,u,s,m,pass⟩ := r
  cases n with
  | zero => simp [safe] at pass
  | succ n =>
    have ne : i ∉ u := fun e => fresh (m _ e)
    simp [safe,ne] at pass
    have turn : branch g k i u t a (safe g n) (hand (val b (decode i))) = true := by
      cases hand (val b (decode i)) <;> first | exact pass.1 | exact pass.2
    have c := has s h
    have no : (chosen a i b).isEmpty=false := by
      cases hv : chosen a i b with
      | nil => rw [hv] at c;simp at c
      | cons => rfl
    refine ⟨edge i (hand (val b (decode i))),edges i (List.mem_range.mpr h) _ (List.mem_range.mpr small),?_⟩
    apply casesOK (f:=n) (seen:=i::u) (updateOK s h)
    · intro j v
      rcases List.mem_cons.mp v with e|v
      · exact e ▸ List.mem_cons_self
      · exact List.mem_cons_of_mem _ (m _ v)
    · unfold chosen at no ⊢
      simpa only [branch,no,Bool.false_or] using turn
#print axioms jump
end Spacing
