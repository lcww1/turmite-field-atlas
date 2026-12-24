import Window
/- Connect digit sets and the abstract step to actual turns and writes. -/
namespace Window
open West Flow Paint Axis TwoRow
variable {a : Options} {b c : Board} {i j k q f : Nat} {l : List Pose}
  {t : Bool} {seen : List Nat} {p : Pose}

def fits (a : Options) (b : Board) :=
  ∀ j, j<16 → val b (decode j) ∈ a (j/2)
def contained (s : List Nat) (l : List Pose) :=
  ∀ j∈s, decode j ∈ l
def Ready (k : Nat) (b : Board) (i : Nat) (l : List Pose) (t : Bool) :=
  ∃ f a s, fits a b ∧ contained s l ∧ safe f k i s t a = true
def Done (k : Nat) (b : Board) :=
  (k=5 → correct (val b H) = true) ∧ Ready (k+1) b 4 [] false

theorem init (r : Reach b H) : Ready 0 b 4 [] false := by
  refine ⟨114,initial,[],?_,by simp [contained],start⟩
  intro j _
  have h : val b (decode j)<10 := smallDigits r _ _
  simp [initial];omega

theorem coordinates (n : Nat) (h : n<16) :
    -2≤(decode n).1 ∧ (decode n).1≤1 ∧ 0≤(decode n).2.1 ∧ (decode n).2.1<2 := by
  simp only [decode];omega
theorem cell (i j : Nat) : same (decode i) (decode j) ↔ i/2=j/2 := by
  simp only [same,decode]
  omega

def chosen (a : Options) (i : Nat) (b : Board) :=
  remain (a (i/2)) (hand (val b (decode i)))
theorem has (s : fits a b) (h : i<16) :
    (val b (decode i)+1)%10 ∈ chosen a i b := by
  apply List.mem_map.mpr
  exact ⟨_,List.mem_filter.mpr ⟨s _ h,by simp⟩,rfl⟩

theorem updateOK (s : fits a b) (h : i<16) :
    fits (replace a (i/2) (chosen a i b)) (update b (decode i)) := by
  intro j small
  unfold replace
  by_cases eq : i/2=j/2
  · rw [ite_eq_left eq, ←atCell ((cell i j).mpr eq), change]
    exact has s h
  · rw [ite_eq_right eq,away b (show ¬same (decode j) (decode i) by rw [cell];omega)]
    exact s _ small

def Outside (p : Pose) := p.1< -2 ∨ 1<p.1 ∨ p.2.1<0 ∨ 2≤p.2.1
theorem unchanged (s : fits a b) (out : Outside p) : fits a (update b p) := by
  intro j small
  have h := coordinates j small
  unfold Outside at out
  rw [away b (show ¬same (decode j) p by unfold same;omega)]
  exact s _ small

theorem remote (r : Ready k b i l t) (out : Outside p) :
    Ready k (update b p) i (p::l) t := by
  obtain ⟨n,v,s,h,c,w⟩ := r
  exact ⟨n,v,s,unchanged h out,fun j m => List.mem_cons_of_mem _ (c _ m),w⟩
theorem finishRemote (r : Done k b) (out : Outside p) : Done k (update b p) := by
  obtain ⟨u,n,v,s,h,c,w⟩ := r
  have e : ¬same H p := by simp only [same,H];unfold Outside at out;omega
  exact ⟨fun x => by rw [away b e];exact u x,n,v,s,unchanged h out,c,w⟩

theorem finish (s : fits a b) (ok : outcome k t a (safe f (k+1)) = true)
    (yes : t=true) : Done k b := by
  subst t
  simp only [outcome,ite_true,Bool.and_eq_true] at ok
  refine ⟨?_,f,a,[],s,by simp [contained],ok.2⟩
  intro e
  have all : (a 2).all correct = true := by simpa [e] using ok.1
  exact List.all_eq_true.mp all _ (s 4 (by decide))

structure OptionsOK (k : Nat) (b : Board) (l : List Pose) (t : Bool) (q : Nat) : Prop where
  inside : q<16 → Ready k b q l t
  below : q=16 → t=true → Done k b
  enter : q=17 → k≠6 ∧ (t=false → Ready k b 11 l true)
  left : q=19 → Ready k b 8 l t ∧ (t=true → Done k b)
  right : q=20 → k≠6 ∧ Ready k b 7 l t ∧ (t=true → Done k b)

theorem casesOK (s : fits a b) (m : contained seen l)
    (ok : branches k seen t a q (safe f) = true) : OptionsOK k b l t q := by
  constructor
  · intro h
    simp only [branches,ite_eq_left h] at ok
    exact ⟨f,a,seen,s,m,ok⟩
  · intro e
    subst q
    exact finish (f:=f) s (by simpa [branches] using ok)
  · intro e
    subst q
    simp [branches] at ok
    refine ⟨ok.1,?_⟩
    intro ht
    exact ⟨f,a,seen,s,m,by simpa [ht] using ok.2⟩
  · intro e
    subst q
    simp [branches] at ok
    exact ⟨⟨f,a,seen,s,m,ok.2⟩,finish s ok.1⟩
  · intro e
    subst q
    simp [branches] at ok
    exact ⟨ok.1.1,⟨f,a,seen,s,m,ok.2⟩,finish s ok.1.2⟩

theorem jump (r : Ready k b i l t) (h : i<16) (fresh : decode i ∉ l)
    (small : val b (decode i)<10) :
    ∃ q, expected q (F b (decode i))=true ∧
        OptionsOK k (update b (decode i)) (decode i::l) t q := by
  obtain ⟨n,a,u,s,m,g⟩ := r
  cases n with
  | zero => simp [safe] at g
  | succ n =>
    have ne : i ∉ u := fun e => fresh (m _ e)
    simp [safe,ne] at g
    have turn : branch k i u t a (safe n) (hand (val b (decode i))) = true := by
      cases hand (val b (decode i)) <;> first | exact g.1 | exact g.2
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
end Window
