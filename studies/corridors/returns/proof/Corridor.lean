import Conclusions

/-! A consequence of the published four-edge certificate. The only
    computational premise is the same Direct.test as in Conclusions. -/
namespace TurmiteLean.Highways.Islands.Edge.Corridor
open Memory
open StripMotion (Section Aligned Pose Within Same add run)

def digit (t : Nat) := tape t (head t).loc
def turn (t : Nat) := letter rule (digit t)
def rot (a : Rotor) (d : Cell) : Cell :=
  match a with
  | .left => (-d.2,d.1)
  | .right => (d.2,-d.1)

def shift4 (v : Cell) (a b c d : Rotor) :=
  let u := rot a v
  let w := rot b u
  let z := rot c w
  let k := rot d z
  (add (add (add u w) z) k, k)

def straight (v : Cell) : Prop :=
  v = (0,2) ∨ v = (0,-2) ∨ v = (2,0) ∨ v = (-2,0)
instance (v : Cell) : Decidable (straight v) := by unfold straight; infer_instance

/-- The four turns of any cardinal two-cell translation in four moves
    with unchanged heading form a rotation of LLRR. -/
theorem classify (h : Side) (a b c d : Rotor) :
    let z := shift4 (vector h) a b c d
    straight z.1 → z.2 = vector h → a ≠ c ∧ b ≠ d := by
  cases h <;> cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem tick (t : Nat) : head (t+1) =
    ⟨add (head t).loc (rot (turn t) (head t).dir),rot (turn t) (head t).dir⟩ := by
  unfold head
  rw [time_add t 1]
  rfl

theorem quartet {t : Nat} {v : Cell}
    (p : head (t+4) = (head t).shift v) (s : straight v) :
    turn t ≠ turn (t+2) ∧ turn (t+1) ≠ turn (t+3) := by
  let f := shift4 (head t).dir (turn t) (turn (t+1)) (turn (t+2)) (turn (t+3))
  have q : head (t+4) = ⟨add (head t).loc f.1,f.2⟩ := by
    rw [tick (t+3),tick (t+2),tick (t+1),tick t]
    simp only [f,shift4,add,Int.add_assoc]
  rw [q] at p
  have loc : f.1 = v := StripMotion.cancel_add.mp (congrArg Pose.loc p)
  have dir : f.2 = (head t).dir := congrArg Pose.dir p
  exact classify (walk rule blank t).heading _ _ _ _ (show straight f.1 from loc.symm ▸ s) dir

/-- The same four old digits in each block, beginning in the same phase.
    In particular the opposite-turn constraints apply across block joins. -/
def CorridorAt (t u n : Nat) : Prop :=
  (turn t ≠ turn (t+2) ∧ turn (t+1) ≠ turn (t+3)) ∧
  ∀ i, i ≤ n → ∀ j, j < 4 → digit (u + i*4 + j) = digit (t+j)

theorem copies {f : Lap} (e : f.Evidence) {q : Section} {t u n : Nat}
    (leg : f.Leg q t 4) (lo : f.start ≤ t) (hi : t+4 ≤ f.stop)
    (moving : ∀ c, q ≠ .fixed c)
    (align : Aligned f.p f.Need n n q.first (state t) (state u)) :
    CorridorAt t u n := by
  have join := leg.2
  constructor
  · cases q with
    | fixed c => exact False.elim (moving c rfl)
    | horizontal b a =>
      apply quartet join
      rw [f.unit]
      cases a <;> decide
    | vertical b a =>
      apply quartet join
      rw [f.unit]
      cases a <;> decide
  let A : Cell → Prop := fun z => ∃ i, i<4 ∧ Z (t+i) = z
  have sub : ∀ z, A z → f.Need z := by
    rintro _ ⟨i,lt,rfl⟩
    exact Lap.inMask e (by omega) (by omega)
  have foot : ∀ z, A z → q.Foot f.p z := by
    rintro _ ⟨i,lt,rfl⟩
    exact leg.1 i lt
  have pass : Within move A (state t) 4 := by
    intro i lt
    exact ⟨i,lt,by rw [←time_add];rfl⟩
  let cp := Section.copies foot n n
  have first : head u = (head t).shift (cp.offset 0) := by
    change head u = (head t).shift (q.delta f.p n n 0)
    rw [q.start_delta]; exact align.1
  unfold head at join
  rw [time_add t 4] at join
  have chain : ∀ i, i<cp.last →
      (run move (state t) 4).head.shift (cp.offset i) =
        (head t).shift (cp.offset (i+1)) :=
    fun _ lt => Section.joined join lt
  intro i hi j hj
  have bound : i ≤ cp.last := by
    change i ≤ q.extra n n
    cases q with
    | fixed c => exact False.elim (moving c rfl)
    | _ => exact hi
  obtain ⟨partialBoard,hd,_⟩ := cp.prefix_copies move (state t) (state u) 4
    (Lap.outside e) sub pass align.2 first chain i bound
  have same := cp.aligned move (state t) (state u) 4 sub bound partialBoard hd
  have within : Within move A (state t) j := fun k hk => pass k (by omega)
  have atJ := same.move within
  unfold digit tape head
  rw [time_add (u+i*4) j,time_add u (i*4),time_add t j,atJ.1]
  exact atJ.2 _ (pass j hj)

theorem advance {f : Lap} (e : f.Evidence) {q : Section} {t u n k : Nat}
    (leg : f.Leg q t k) (lo : f.start ≤ t) (hi : t+k ≤ f.stop)
    (align : Aligned f.p f.Need n n q.first (state t) (state u)) :
    Aligned f.p f.Need n n q.last (state (t+k)) (state (u+(q.extra n n+1)*k)) := by
  rw [time_add u]
  exact ((Lap.validLeg e leg lo hi).transport (Lap.outside e) align).1

namespace Starts
variable (f : Lap) (n : Nat)
def east := f.clock n + f.se
def north := east f n + (n+1)*4 + f.ne
def west := north f n + (n+1)*4 + f.nw
def south := west f n + (n+1)*4 + f.sw
end Starts

open Starts

/-- In each stretched lap all four moving sections really read copies of
    their reference digits in order, in the literal blank orbit. -/
theorem four {f : Lap} (e : f.Evidence) (n : Nat) :
    CorridorAt f.t1 (east f n) n ∧ CorridorAt f.t3 (north f n) n ∧
    CorridorAt f.t5 (west f n) n ∧ CorridorAt f.t7 (south f n) n := by
  have h := (Lap.stage e n).1
  have a := advance e e.first (by omega)
    (by unfold Lap.stop Lap.t8 Lap.t7 Lap.t6 Lap.t5 Lap.half Lap.t3 Lap.t2 Lap.t1;omega) h
  simp [Section.extra] at a
  have b := advance e e.east (by unfold Lap.t1;omega)
    (by unfold Lap.stop Lap.t8 Lap.t7 Lap.t6 Lap.t5 Lap.half Lap.t3 Lap.t2;omega) a
  have c := advance e e.second (by unfold Lap.t2 Lap.t1;omega)
    (by unfold Lap.stop Lap.t8 Lap.t7 Lap.t6 Lap.t5 Lap.half Lap.t3;omega) b
  simp [Section.extra] at c
  have d := advance e e.north (by unfold Lap.t3 Lap.t2 Lap.t1;omega)
    (by unfold Lap.stop Lap.t8 Lap.t7 Lap.t6 Lap.t5 Lap.half;omega) c
  have g := advance e e.third (by unfold Lap.half Lap.t3 Lap.t2 Lap.t1;omega)
    (by unfold Lap.stop Lap.t8 Lap.t7 Lap.t6 Lap.t5;omega) d
  simp [Section.extra] at g
  have j := advance e e.west (by unfold Lap.t5 Lap.half Lap.t3 Lap.t2 Lap.t1;omega)
    (by unfold Lap.stop Lap.t8 Lap.t7 Lap.t6;omega) g
  have k := advance e e.fourth (by unfold Lap.t6 Lap.t5 Lap.half Lap.t3 Lap.t2 Lap.t1;omega)
    (by unfold Lap.stop Lap.t8 Lap.t7;omega) j
  simp [Section.extra] at k
  refine ⟨copies e e.east ?_ ?_ (by simp) a, copies e e.north ?_ ?_ (by simp) c,
          copies e e.west ?_ ?_ (by simp) g, copies e e.south ?_ ?_ (by simp) k⟩
  all_goals simp only [Lap.stop,Lap.t8,Lap.t7,Lap.t6,Lap.t5,Lap.half,Lap.t3,Lap.t2,Lap.t1]; omega

/-- The test itself is evaluated externally. The implication uses no extra
    observations of the stretched orbits. -/
theorem from_blank (ok : Direct.test Direct.bytes = true) (n : Nat) :
    CorridorAt proposal.t1 (east proposal n) n ∧
    CorridorAt proposal.t3 (north proposal n) n ∧
    CorridorAt proposal.t5 (west proposal n) n ∧
    CorridorAt proposal.t7 (south proposal n) n :=
  four (toEvidence (Direct.sound ok).1) n

#print axioms from_blank

/- A maximal LLRR run is an interval of true lag-two inequalities bounded
   by failures. If the last tested index is b-1, the last turn is b+1. -/
def Good (t : Nat) := turn t ≠ turn (t+2)
def Maximal (a b : Nat) :=
  a+2 ≤ b ∧ (∀ t, a ≤ t → t < b → Good t) ∧
  (∀ t, t+1 = a → ¬ Good t) ∧ ¬ Good b

theorem uninterrupted {t u n : Nat} (h : CorridorAt t u n) :
    ∀ k, k < n*4+2 → Good (u+k) := by
  have reads (i j : Nat) (hi : i≤n) (hj : j<4) :
      turn (u+i*4+j) = turn (t+j) := congrArg (letter rule) (h.2 i hi j hj)
  have halves (i j : Nat) (hi : i≤n) (hj : j<2) :
      Good (u+i*4+j) := by
    unfold Good
    rw [Nat.add_assoc (u+i*4) j 2, reads _ _ hi (by omega),
        reads _ _ hi (by omega)]
    rcases (show j=0 ∨ j=1 by omega) with rfl|rfl
    · exact h.1.1
    · exact h.1.2
  intro k hk
  let i := k/4
  let j := k%4
  by_cases a : j<2
  · rw [show u+k=u+i*4+j by unfold i j; omega]
    exact halves i j (by unfold i; omega) a
  have h1 : i+1≤n := by unfold j at a; unfold i; omega
  have h2 : j<4 := by unfold j;omega
  unfold Good
  rw [show u+k+2=u+(i+1)*4+(j-2) by unfold i j;omega,
      show u+k=u+i*4+j by unfold i j;omega,
      reads _ _ (by omega) h2,reads _ _ h1 (by omega)]
  rcases (show j=2 ∨ j=3 by omega) with he|he <;> rw [he]
  · exact Ne.symm h.1.1
  · exact Ne.symm h.1.2

theorem converse (h : Side) (a b c d : Rotor) :
    a ≠ c → b ≠ d →
    let z := shift4 (vector h) a b c d
    z.1 ≠ (0,0) ∧ z.2 = vector h := by
  cases h <;> cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem impossible_tail (t : Nat) (all : ∀ i, t ≤ i → Good i) : Highway rule blank := by
  let f := shift4 (head t).dir (turn t) (turn (t+1)) (turn (t+2)) (turn (t+3))
  have k : f.1 ≠ (0,0) ∧ f.2 = (head t).dir :=
    converse (walk rule blank t).heading _ _ _ _ (all t (by omega)) (all (t+1) (by omega))
  have initial : head (t+4) = (head t).shift f.1 := by
    conv => rhs; unfold Pose.shift; rw [←k.2]
    rw [tick (t+3),tick (t+2),tick (t+1),tick t]
    simp only [f,shift4,add,Int.add_assoc]
  have follows (i : Nat) (hi : t≤i) : turn (i+4) = turn i := by
    have a := all i hi
    have b := all (i+2) (by omega)
    unfold Good at *
    cases h : turn (i+2) <;> cases l : turn i <;> cases r : turn (i+4) <;>
      first | rfl | exact False.elim (a (l.trans h.symm)) | exact False.elim (b (h.trans r.symm))
  have march (m : Nat) : head (t+m+4) = (head (t+m)).shift f.1 := by
    induction m with
    | zero => exact initial
    | succ m ih =>
      rw [show t+m.succ+4=t+m+4+1 by omega,tick (t+m+4),ih,
          follows _ (by omega),show t+m.succ=t+m+1 by omega,tick (t+m)]
      simp only [Pose.shift,add,Int.add_left_comm,Int.add_assoc,Int.add_comm]
  refine ⟨t,4,f.1,by decide,k.1,?_⟩
  intro i hi
  obtain ⟨m,rfl⟩ := Nat.exists_eq_add_of_le hi
  exact congrArg Pose.loc (march m)

theorem left_end (s : Nat) : ∃ a, a ≤ s ∧ (∀ i,i+1=a → ¬Good i) ∧
    ∀ i,a≤i → i<s → Good i := by
  induction s with
  | zero => exact ⟨0,by omega,by intros;omega,by intros;omega⟩
  | succ s ih =>
    by_cases b : Good s
    · obtain ⟨a,v,x,y⟩ := ih
      refine ⟨a,by omega,x,?_⟩
      intro i hi hj
      by_cases w : i=s
      · exact w.symm ▸ b
      · exact y i hi (by omega)
    · exact ⟨s+1,by omega,by intro i hi;rw [show i=s by omega];exact b,by intros;omega⟩

theorem right_end (no : ¬Highway rule blank) (s : Nat) :
    ∃ b, s≤b ∧ ¬Good b ∧ ∀ i, s≤i → i<b → Good i := by
  apply Classical.byContradiction
  intro miss
  apply no
  apply impossible_tail s
  intro i
  induction i using Nat.strongRecOn with
  | ind i ih =>
    intro hi
    exact Classical.byContradiction fun bad =>
      miss ⟨i,hi,bad,fun j hj hj' => ih j hj' hj⟩

def Long (P : Nat → Prop) := ∀ N : Nat, ∃ a b, P a ∧ Maximal a b ∧ a+N ≤ b+2

theorem long_blank (ok : Direct.test Direct.bytes = true) : Long (fun _ => True) := by
  intro N
  let s := east proposal N
  obtain ⟨a,l,left,old⟩ := left_end s
  obtain ⟨b,r,right,new⟩ := right_end (Direct.no_highway ok).1 (s+N*4+2)
  refine ⟨a,b,trivial,⟨by omega,?_,left,right⟩,by omega⟩
  intro i li ri
  by_cases v : i<s
  · exact old i li v
  by_cases u : i<s+N*4+2
  · rw [show i=s+(i-s) by omega]
    exact uninterrupted (from_blank ok N).1 _ (by omega)
  exact new i (by omega) ri

/-- A finite-valued measurement cannot bound all maximal runs separately. -/
theorem select {P : Nat → Prop} (h : Long P) (m : Nat) (f : Nat → Nat)
    (small : ∀ t, P t → f t < m) : ∃ c, Long (fun t => P t ∧ f t = c) := by
  induction m generalizing P with
  | zero =>
    obtain ⟨t,_,hp,_⟩ := h 1
    have := small t hp
    omega
  | succ m ih =>
    by_cases v : Long (fun t => P t ∧ f t=m)
    · exact ⟨m,v⟩
    have bounded : ∃ N, ¬∃ a b, (P a ∧ f a=m) ∧ Maximal a b ∧ a+N ≤ b+2 := by
      apply Classical.byContradiction
      exact fun w => v fun N => Classical.byContradiction fun u => w ⟨N,u⟩
    obtain ⟨N,stop⟩ := bounded
    have rest : Long (fun t => P t ∧ f t ≠ m) := by
      intro n
      obtain ⟨a,b,ha,hb,hc⟩ := h (N+n)
      exact ⟨a,b,⟨ha,fun eq => stop ⟨a,b,⟨ha,eq⟩,hb,by omega⟩⟩,hb,by omega⟩
    obtain ⟨c,hc⟩ := ih rest (by intro t ht; have := small t ht.1; have := ht.2;omega)
    refine ⟨c,?_⟩
    intro n
    obtain ⟨a,b,⟨⟨hp,_⟩,eq⟩,j,k⟩ := hc n
    exact ⟨a,b,⟨hp,eq⟩,j,k⟩

def localInk (t : Nat) (v : Cell) := tape t (add (Z t) v)
def facing : Side → Nat
  | .north => 0 | .east => 1 | .south => 2 | .west => 3

theorem refineView (ok : Direct.test Direct.bytes = true) (xs : List Cell) :
    ∃ P, Long P ∧ ∀ a b, P a → P b →
      D a = D b ∧ turn a = turn b ∧ turn (a+1) = turn (b+1) ∧
      ∀ v, v ∈ xs → localInk a v = localInk b v := by
  induction xs with
  | nil =>
    obtain ⟨_,p⟩ := select (long_blank ok) 4 (fun t => facing (D t))
      (by intro t _;cases D t <;> decide)
    obtain ⟨_,q⟩ := select p 16 digit (fun t _ => read_valid (valid_blank rule) t)
    obtain ⟨_,r⟩ := select q 16 (fun t => digit (t+1))
      (fun t _ => read_valid (valid_blank rule) (t+1))
    refine ⟨_,r,?_⟩
    rintro a b ⟨⟨⟨_,l⟩,m⟩,n⟩ ⟨⟨⟨_,x⟩,y⟩,z⟩
    refine ⟨?_,congrArg (letter rule) (m.trans y.symm),congrArg (letter rule) (n.trans z.symm),by simp⟩
    have same := l.trans x.symm
    cases i : D a <;> cases j : D b <;> simp [i,j,facing] at same ⊢
  | cons v xs ih =>
    obtain ⟨P,h,agree⟩ := ih
    obtain ⟨_,r⟩ := select h 16 (fun t => localInk t v)
      (fun t _ => valid_walk (valid_blank rule) t _)
    refine ⟨_,r,?_⟩
    rintro a b ⟨u,m⟩ ⟨w,n⟩
    obtain ⟨d,i,j,k⟩ := agree a b u w
    refine ⟨d,i,j,?_⟩
    intro z hz
    rcases List.mem_cons.mp hz with rfl | g
    · exact m.trans n.symm
    · exact k z g

def square (r : Nat) : List Cell :=
  let axis := List.range (2*r+1)
  axis.flatMap fun (x : Nat) => axis.map fun (y : Nat) => ((x:Int)-r,(y:Int)-r)

theorem contained (r : Nat) (x y : Int) (a : -(r:Int) ≤ x) (b : x ≤ r)
    (c : -(r:Int) ≤ y) (d : y ≤ r) : (x,y) ∈ square r := by
  apply List.mem_flatMap.mpr
  refine ⟨(x+r).toNat,List.mem_range.mpr (by omega),List.mem_map.mpr ?_⟩
  exact ⟨(y+r).toNat,List.mem_range.mpr (by omega),Prod.ext (by simp;omega) (by simp;omega)⟩

/-- For every radius there is one actual maximal entrance whose entire
    heading, phase and square recur with unbounded finite run lengths. -/
theorem indistinguishable (ok : Direct.test Direct.bytes = true) (r : Nat) :
    ∃ s e, Maximal s e ∧ ∀ N : Nat, ∃ a b,
      Maximal a b ∧ a+N ≤ b+2 ∧ D a = D s ∧ turn a = turn s ∧
      turn (a+1) = turn (s+1) ∧
      ∀ x y : Int, -(r:Int) ≤ x → x ≤ r → -(r:Int) ≤ y → y ≤ r →
        localInk a (x,y) = localInk s (x,y) := by
  obtain ⟨_,h,k⟩ := refineView ok (square r)
  obtain ⟨s,e,g,z,_⟩ := h 4
  refine ⟨s,e,z,?_⟩
  intro N
  obtain ⟨a,b,u,v,w⟩ := h N
  obtain ⟨d,i,j,m⟩ := k a s u g
  exact ⟨a,b,v,w,d,i,j,fun x y l t o p => m _ (contained r x y l t o p)⟩

#print axioms long_blank
#print axioms indistinguishable
end TurmiteLean.Highways.Islands.Edge.Corridor
