import PairMoves
/- Physical consequences of the two-digit bound. This uses no strip,
   perimeter, timing, initial size or trip length cut-off. -/
namespace PairBounds
open West Flow Paint Axis
variable {a b : Board} {l : List Pose} {n : Nat}
def C : Pose := (1,-1,2)
def D : Pose := (0,-1,3)
def live (a : Board) := active (val a H) (val a E)
def room (a : Board) := budget (val a H) (val a E)
def past (a : Board) := age (val a H) (val a E)

theorem bounds (r : Reach a H) : past a + room a ≤ 12 ∧
    (past a=12 → high (val a H) (val a E)) ∧ (room a=0 ↔ ¬live a) := by
  have v := table (val a H) (List.mem_range.mpr (smallDigits r _ _))
    (val a E) (List.mem_range.mpr (smallDigits r _ _))
  exact ⟨v.1,v.2.1,v.2.2.1⟩

theorem dec (r : Reach a H) (tr : Trip a b H l) (ne : l≠[]) (t : live a) :
    past a < past b ∧ room b < room a := by
  have lim (p q : Pose) : visits l p q ∈ List.range 3 := by
    apply List.mem_range.mpr
    unfold visits;split <;> split <;> decide
  have v := table (val a H) (List.mem_range.mpr (smallDigits r _ _))
    (val a E) (List.mem_range.mpr (smallDigits r _ _))
  have h := counting (p:=H) (q:=S) r tr (by unfold legal H;decide)
    (by unfold legal S;decide) ⟨rfl,rfl⟩ (by decide)
  have e := counting (p:=E) (q:=W) r tr (by unfold legal E;decide)
    (by unfold legal W;decide) ⟨rfl,rfl⟩ (by decide)
  unfold past room;rw [h,e]
  exact v.2.2.2 _ (lim H S) _ (lim E W) t (choices r tr ne)

theorem four (r : Reach a H) (stop : ¬live a) :
    F a H=E ∧ F a E=C ∧ F a C=D ∧ F a D=H := by
  have m := atHomeSymmetric r
  have u : a 0 (-1) = a 0 0 := m 0 0
  have v : a 1 (-1) = a 1 0 := m 1 0
  have no : ¬(1≤a 0 0 ∧ a 0 0≤4) := fun t => stop (.inl t)
  have no' : ¬(1≤a 1 0 ∧ a 1 0≤4) := fun t => stop (.inr t)
  simp [F,val,nextPose,H,E,C,D,u,v,no,no']

theorem short (r : Reach a H) (stop : ¬live a) :
    ∃ b, Trip a b H [D,C,E,H] ∧ val b H=(val a H+1)%10 ∧ val b E=(val a E+1)%10 := by
  obtain ⟨h,e,c,d⟩ := four r stop
  have first : Trip a (update a H) E [H] := h ▸
    (show Trip a (update a H) (F a H) [H] from .next .beginTrip (.inr rfl))
  have moreE : E≠H ∨ [H]=[] := .inl (by decide)
  have second := Trip.next first moreE
  rw [frozenStep r first moreE,e] at second
  have moreC : C≠H ∨ [E,H]=[] := .inl (by decide)
  have third := Trip.next second moreC
  rw [frozenStep r second moreC,c] at third
  have moreD : D≠H ∨ [C,E,H]=[] := .inl (by decide)
  have last := Trip.next third moreD
  rw [frozenStep r third moreD,d] at last
  exact ⟨_,last,counting (p:=H) (q:=S) r last (by unfold legal H;decide)
      (by unfold legal S;decide) ⟨rfl,rfl⟩ (by decide),
    counting (p:=E) (q:=W) r last (by unfold legal E;decide)
      (by unfold legal W;decide) ⟨rfl,rfl⟩ (by decide)⟩

theorem longLive (r : Reach a H) (tr : Trip a b H l) (long : 4<l.length) :
    live a := by
  apply Classical.byContradiction;intro t
  obtain ⟨h,e,c,d⟩ := four r t
  have no := (geometry r tr).2.1 4 (by decide) long
  exact no (by simp [orbit,h,e,c,d])

/-- Start anywhere reachable at home. Every counted trip is a first return
    longer than four physical moves. -/
inductive Run : Nat → Board → Prop where
  | start {a : Board} : Reach a H → Run 0 a
  | next {a b : Board} {l : List Pose} {k : Nat} :
    Run k a → Trip a b H l → 4 < l.length → Run (k+1) b

theorem accumulated (run : Run n a) : Reach a H ∧ n≤past a := by
  induction run with
  | start r => exact ⟨r,Nat.zero_le _⟩
  | @next a b l k _ tr long ih =>
    have v := dec ih.1 tr (by intro h;rw [h] at long;contradiction) (longLive ih.1 tr long)
    exact ⟨Earlier.realAt ih.1 tr, Nat.lt_of_le_of_lt ih.2 v.1⟩

theorem limit (run : Run n a) : n + room a ≤ 12 := by
  obtain ⟨r,v⟩ := accumulated run
  exact Nat.le_trans (Nat.add_le_add_right v _) (bounds r).1

theorem afterTwelve (run : Run 12 a) : high (val a H) (val a E) ∧
    ∃ b c, Trip a b H [D,C,E,H] ∧ Trip b c H [D,C,E,H] := by
  obtain ⟨r,v⟩ := accumulated run
  obtain ⟨sum,hi,zero⟩ := bounds r
  have u := hi (by omega)
  refine ⟨u,?_⟩
  obtain ⟨b,first,h,e⟩ := short r (zero.mp (by omega))
  have small : val a E<10 := smallDigits r _ _
  have no : ¬live b := by
    unfold live active left
    unfold high at u
    rw [h,e];omega
  obtain ⟨c,second,_⟩ := short (Earlier.realAt r first) no
  exact ⟨_,_,first,second⟩
#print axioms dec
#print axioms limit
#print axioms afterTwelve
end PairBounds
