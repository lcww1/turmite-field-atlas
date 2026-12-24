import WestReads
/- An as-yet inaccessible high side of a cell cannot supply a second
   visit during a preparatory trip. The levels have to open in sequence. -/
namespace BandTime
open West Flow Paint Axis Bands Shield
variable {p q : Pose} {n j : Nat} {x y : Int} {a b start : Board} {l : List Pose}

theorem adjacent (g : legal p) (num : band p.1 p.2.1=j) (pos : 1≤j) :
    (j:Int) ≤ level p + 1 := by
  obtain ⟨up,e⟩ := oneBand p 5 g (by decide)
  rw [e] at num
  unfold colourBand at num
  split at num <;> omega

theorem uniqueLow (g : legal p) (h : legal q) (shared : same p q)
    (num : band p.1 p.2.1=j) (low : level p < j) (low' : level q < j) (pos : 1 ≤ j) :
    p = q := by
  rcases p with ⟨x,y,u⟩
  rcases q with ⟨v,w,d⟩
  simp only [same] at shared
  obtain ⟨rfl,rfl⟩ := shared
  simp only [legal] at g h
  have xu : u=0 ∨ u=1 ∨ u=2 ∨ u=3 := by omega
  have xd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases xu with rfl|rfl|rfl|rfl <;> rcases xd with rfl|rfl|rfl|rfl <;>
    (try rfl) <;> (try omega) <;>
    simp [band,level,tile,colourBand] at low low' num <;>
      (repeat' first | omega | split at num)

def delay (j : Nat) := 3*j-2
def slow (a : Board) (n : Nat) :=
    ∀ x y, testCell x y → ∀ j : Nat, 1≤j → band x y=j → n<delay j →
      2 ≤ a x y ∧ a x y ≤ 4 ∧ (1<j → a x y ≤ 2+(n-delay (j-1)))
theorem sealed (s : slow a n) (pos : 1≤j) (early : n<delay j) : ¬active a j := by
  rintro ⟨x,y,cell,bnd,right⟩
  obtain ⟨lo,hi,_⟩ := s x y cell j pos bnd early
  exact right ⟨by omega,hi⟩

def covered (a : Board) (l : List Pose) := ∀ i < l.length, inside (orbit a i)

theorem lowLevel (r : Reach a H) (trip : Trip a b H l) (bound : covered a l)
    (s : slow a n) (pos : 1≤j) (early : n<delay j)
    {i : Nat} (lt : i<l.length) (high : 0 ≤ (orbit a i).2.1) : level (orbit a i)<j := by
  have border := staysNorth (atHomeSymmetric r) high
    (fun m u h => (geometry r trip).2.1 m u (by omega))
  exact Int.lt_of_not_ge (fun bad => sealed s pos early (required
    (fun m h => bound m (by omega)) border (by omega) bad))

theorem limit (r : Reach a H) (trip : Trip a b H l) (bound : covered a l)
    (s : slow a n) (num : band x y=j) (above : 0 ≤ y) (pos : 1<j) (early : n<delay j) :
    hits a x y l.length ≤ 1 ∧ (n<delay (j-1) → hits a x y l.length=0) := by
  have low {i : Nat} (hi : i<l.length)
      (eq : x=(orbit a i).1 ∧ y=(orbit a i).2.1) : level (orbit a i)<j :=
    lowLevel r trip bound s (by omega) early hi (by omega)
  have previous {i : Nat} (hi : i<l.length)
      (eq : x=(orbit a i).1 ∧ y=(orbit a i).2.1) (m : Nat) (hm : m≤i) :
      hits a x y m=0 := by
    induction m with
    | zero => rfl
    | succ m ih =>
      have ne : ¬(x=(orbit a m).1 ∧ y=(orbit a m).2.1) := by
        intro also
        have together : same (orbit a m) (orbit a i) := ⟨by omega,by omega⟩
        have sameBand : band (orbit a m).1 (orbit a m).2.1=j := by
          rw [← also.1,← also.2,num]
        have e := uniqueLow (admissible a m) (admissible a i) together sameBand
          (low (by omega) also) (low hi eq) (by omega)
        exact (geometry r trip).2.1 (i-m) (by omega) (by omega) (noCollision a (by omega) e)
      rw [hits,ite_eq_right ne,ih (by omega)]
  have go (i : Nat) (hi : i ≤ l.length) :
      hits a x y i ≤ 1 ∧ (n<delay (j-1) → hits a x y i=0) := by
    induction i with
    | zero => simp [hits]
    | succ i ih =>
      rw [hits]
      split
      · rename_i eq
        rw [previous hi eq i (by omega)]
        refine ⟨by decide,fun earlier => ?_⟩
        have e := lowLevel r trip bound s (by omega) earlier hi (by omega)
        have sameBand : band (orbit a i).1 (orbit a i).2.1=j := by rw [← eq.1,← eq.2,num]
        have := adjacent (admissible a i) sameBand (by omega)
        omega
      · simpa using ih (by omega)
  exact go _ (by omega)

theorem step (r : Reach a H) (trip : Trip a b H l) (bound : covered a l)
    (s : slow a n) : slow b (n+1) := by
  intro x y cell j pos num early
  have big : 1<j := by unfold delay at early;omega
  obtain ⟨lo,hi,old⟩ := s x y cell j pos num (by omega)
  obtain ⟨once,none⟩ := limit r trip bound s num cell.2.2.1 big (by omega)
  have go {d : Board} {z : Pose} {xs} (path : Trip a d z xs) : Reach d z := by
    induction path with
    | beginTrip => exact r
    | next _ _ prev => exact .step prev
  have eq := (geometry r trip).2.2 x y
  rw [Nat.mod_eq_of_lt (smallDigits (go trip) _ _),Nat.mod_eq_of_lt (by omega : a x y + hits a x y l.length<10)] at eq
  have bound0 := old big
  unfold delay at *
  omega

inductive History (start : Board) : Board → Nat → Prop where
  | nil : History start start 0
  | next {a b : Board} {l : List Pose} {n : Nat} : History start a n → Reach a H → Trip a b H l → covered a l → History start b (n+1)

theorem ordered (base : slow start 0) (hist : History start a n) : slow a n := by
  induction hist with
  | nil => exact base
  | next _ r trip cover ih => exact step r trip cover ih

theorem protected76 (base : slow start 0) (hist : History start a n) (early : n<76) :
    barred a := by
  exact ⟨26,by decide,by decide,sealed (ordered base hist) (j:=26) (by decide) early⟩

theorem toWaiting (base : slow start 0) (hist : History start a n) (lim : n ≤ 76) :
    Waiting start a := by
  induction hist with
  | nil => exact .base
  | next prev r t cover ih =>
    exact .more (ih (by omega)) r t cover (protected76 base prev (by omega))

theorem minimum (base : slow start 0) (hist : History start a n) (r : Reach a H)
    {d : Board} {v : Pose} {len : Nat} (trip : Trip a d v l) (h : l.length=len+1)
    (prior : ∀ i ≤ len, inside (orbit a i)) (out : ¬inside v)
    (other : (orbit a len).1 ≠ -55) : 76 ≤ n := by
  apply Classical.byContradiction
  intro bad
  obtain ⟨k,lo,hi,closed⟩ := protected76 base hist (by omega)
  rcases westOrAll r trip h prior out with side|all
  · exact other side
  · exact closed (all k lo hi)
#print axioms minimum
#print axioms protected76
end BandTime
