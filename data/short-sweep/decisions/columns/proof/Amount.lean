import FiniteExit

/-! A conditional area law under the same exit condition. The tape of
the reference trajectory counts actual departures, without reducing
modulo nineteen and without the omitted interior contributions. -/
namespace Gate.Count
open StripGeometry StripMotion

def rawRule := raw word.cyclic
def real (t : Nat) := run rawRule initial t

theorem projects (t : Nat) : word.project (real t) = actual t := by
  unfold real actual rule rawRule
  rw [Word.run_project]
  rfl

theorem addReal (t j : Nat) : real (t+j)=run rawRule (real t) j :=
  run_add _ _ _ _

def le (s t : State Nat) := ∀ z, s.tape z ≤ t.tape z
theorem leStep (s t : State Nat) (h : s.head=t.head) (l : le s t) :
    le (step rawRule s) (step rawRule t) := by
  intro z
  unfold rawRule
  simp only [step,raw,write,h]
  split
  · exact Nat.succ_le_succ (by rw [←h];exact l _)
  · exact l _

theorem climbMatch {s t : State Nat} {P : Cell → Prop} {n : Nat}
    (h : agree P s t) (l : le s t) (safe : Within rawRule P s n) :
    agree P (run rawRule s n) (run rawRule t n) ∧
    le (run rawRule s n) (run rawRule t n) ∧
    fresh rawRule s n=fresh rawRule t n := by
  induction n generalizing s t with
  | zero => exact ⟨h,l,rfl⟩
  | succ n ih =>
    have eq : s.tape s.head.loc=t.tape t.head.loc := by
      rw [h.2 s.head.loc (safe 0 (by omega)),h.1]
    have same : agree P (step rawRule s) (step rawRule t) := by
      constructor
      · rw [step,step]; dsimp only;rw [eq,h.1]
      · intro z hz
        rw [step,step]; dsimp only [write]; rw [eq,h.1,h.2 z hz]
    have ch : charge s=charge t := by simp only [charge,eq]
    obtain ⟨one,two,three⟩:=ih same (leStep s t h.1 l) safe.tail
    exact ⟨one,two,by rw [fresh,fresh,ch,three]⟩

theorem grow (s : State Nat) (n : Nat) : le s (run rawRule s n) := by
  induction n generalizing s with
  | zero => exact fun _=>Nat.le_refl _
  | succ n ih =>
    intro z
    apply Nat.le_trans _ (ih (step rawRule s) z)
    simp only [step,rawRule,raw,write]
    split
    · rename_i h
      rw [h];omega
    · omega

theorem charged {s : State Nat} {P : Cell → Prop}
    (record : ∀ z, P z → s.tape z ≠ 0) {n : Nat}
    (safe : Within rawRule P s n) : fresh rawRule s n = 0 := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
    have nz : s.tape s.head.loc ≠ 0 :=record _ (safe 0 (by omega))
    have lower : ∀ z, P z → (step rawRule s).tape z ≠ 0 := by
      intro z hz
      have old:=record z hz
      have h : s.tape z ≤ (step rawRule s).tape z := grow s 1 z
      omega
    simp [fresh,charge,nz,ih lower safe.tail]

def U (n : Nat) (s : State Nat) := run rawRule s (lead n)
def L (n : Nat) (s : State Nat) : State Nat := ⟨low n,(U n s).tape⟩
def gain (n : Nat) := 252+2*n+7*(n%2)

/-- Numerical and geometric certificates for the exterior. -/
structure Recipe (e : Exterior) where
  field : Nat → State Nat
  entry : field 0=real 1789227
  ink : ∀ n, word.project (field n)=e.track n
  leadSafe : ∀ n, Within rawRule (top n) (field n) (lead n)
  endSafe : ∀ n, Within rawRule (base n) (L n (field n)) 181
  covered : ∀ n z, pocket n z → (U n (field n)).tape z ≠ 0
  endAt : ∀ n, run rawRule (L n (field n)) 181 = field (n+1)
  volume : ∀ n, fresh rawRule (field n) (lead n)+fresh rawRule (L n (field n)) 181 = gain n
  untouched : ∀ n, (field n).tape (first n).loc = 0
  baseline : fresh rawRule initial 1789227=33837

variable {e : Exterior}
def started (r : Recipe e) (n t : Nat) :=
  agree (firstFree n) (r.field n) (real t) ∧ le (r.field n) (real t)

theorem toReady (r : Recipe e) {n t : Nat} (h : started r n t) : Ready e n t := by
  unfold Ready
  rw [←r.ink,←projects]
  exact ⟨h.1.1,fun z hz=>congrArg (fun k=>k%19) (h.1.2 z hz)⟩

theorem freeAt (n : Nat) : firstFree n (first n).loc := by
  apply free_before
  unfold free region first
  dsimp only
  omega

theorem new (r : Recipe e) {n t : Nat} (h : started r n t) :
    fresh rawRule initial (t+1) = fresh rawRule initial t + 1 := by
  have p : (real t).head = first n := by
    have q := (toReady r h).1.symm.trans (e.pose n)
    rw [←projects] at q
    exact q
  rw [fresh_next]
  change _ + charge (real t) = _
  rw [charge,p,←h.1.2 _ (freeAt n),r.untouched]
  rfl

theorem projectAt (s : State Nat) (k : Nat) :
    (run rawRule s k).head = (run rule (word.project s) k).head :=
  by have h:=congrArg State.head (word.run_project s k);exact h

theorem advance (r : Recipe e) (exit : ExitAtBottom e)
    {n t : Nat} (h : started r n t) :
    ∃ d, lead n+181 ≤ d ∧ started r (n+1) (t+d) ∧
      fresh rawRule initial (t+d+1)=fresh rawRule initial (t+1)+gain n := by
  have pre:=climbMatch h.1 h.2 ((r.leadSafe n).weaken (top_before n))
  obtain ⟨k,inside,atEnd⟩:=firstExit n (t+lead n)
  rw [actual_plus] at inside atEnd
  have gate:=exit _ _ (toReady r h) k inside atEnd
  have convert (j : Nat) :
      (run rawRule (U n (real t)) j).head =
      (run rule (inlet n (actual t)) j).head := by
    rw [projectAt]
    have project_upper : word.project (U n (real t)) = inlet n (actual t) := by
      unfold U rawRule inlet rule
      rw [word.run_project,projects]
    rw [project_upper]
  have body : Within rawRule (pocket n) (U n (real t)) k := by
    intro j lt
    rw [convert]
    exact inside j lt
  have area : fresh rawRule (U n (real t)) k=0 := by
    apply charged _ body
    intro z hz
    have old := r.covered n z hz
    have q : (U n (r.field n)).tape z ≤ (U n (real t)).tape z := pre.2.1 z
    omega
  let target:=run rawRule (U n (real t)) k
  have agrees : agree (free n) (L n (r.field n)) target := by
    refine ⟨((convert _).trans gate).symm,?_⟩
    intro z hz
    exact (pre.1.2 z (free_before n z hz)).trans
      (body.unchanged (fun a => hz a.1)).symm
  have mono : le (L n (r.field n)) target :=
    fun z=>Nat.le_trans (pre.2.1 z) (grow _ k z)
  have post:=climbMatch agrees mono ((r.endSafe n).weaken (fun _ g=>g.2))
  let d := lead n+k+181
  have after : started r (n+1) (t+d) := by
    have eq : real (t+d)=run rawRule target 181 := by
      unfold d target U
      rw [addReal,run_add,run_add]
    unfold started
    rw [eq,←r.endAt n]
    exact ⟨⟨post.1.1,fun z hz=>post.1.2 z (by simpa [firstFree] using hz)⟩,post.2.1⟩
  refine ⟨d,by unfold d;omega,after,?_⟩
  rw [new r after,new r h,fresh_append]
  have cost : fresh rawRule (real t) d=gain n := by
    unfold d
    rw [fresh_append,fresh_append,run_add]
    change fresh rawRule (real t) (lead n)+fresh rawRule (U n (real t)) k+
      fresh rawRule target 181 = _
    rw [area,Nat.add_zero,←pre.2.2,←post.2.2,r.volume]
  change fresh rawRule initial t+fresh rawRule (real t) d+1=_
  omega

def predicted : Nat → Nat
 | 0 => 33838
 | n+1 => predicted n+gain n

theorem exact (r : Recipe e) (exit : ExitAtBottom e) (n : Nat) :
    ∃ t, n ≤ t ∧ started r n t ∧ fresh rawRule initial (t+1)=predicted n := by
  induction n with
  | zero =>
    have init : started r 0 1789227 := by
      unfold started
      rw [r.entry]
      exact ⟨⟨rfl,fun _ _=>rfl⟩,fun _=>Nat.le_refl _⟩
    exact ⟨1789227,by decide,init,by rw [new r init,r.baseline];rfl⟩
  | succ n ih =>
    obtain ⟨t,ht,h,vol⟩ := ih
    obtain ⟨d,hd,g,c⟩ := advance r exit h
    refine ⟨t+d,by omega,g,?_⟩
    rw [predicted,c,vol]

theorem formula (n : Nat) : predicted n = 33838+251*n+n*n+7*(n/2) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [predicted,ih,gain]
    have p : (n+1)/2=n/2+n%2 := by omega
    rw [p]
    grind

#print axioms advance
#print axioms exact
#print axioms formula


/-- The literal first entry, not merely a visit to the recorded pose. -/
def firstTime (n t : Nat) : Prop := ∀ j, j<t → (location j).1 < X n

theorem stepBound (r : Recipe e) (exit : ExitAtBottom e)
    {n t : Nat} (h : started r n t) (atFirst : firstTime n t)
    {d : Nat} (next : started r (n+1) (t+d)) :
    firstTime (n+1) (t+d) := by
  obtain ⟨u,h1,g,bd⟩:=one e (exitImpliesEscape exit) (toReady r h)
  have y := marked (toReady r next)
  have ux := marked g
  have least : firstTime (n+1) u := by
    intro j hj
    have lt : X n < X (n+1) := by unfold X;omega
    by_cases early : j<t
    · exact Int.lt_trans (atFirst j early) lt
    exact Int.lt_of_le_of_lt (bd j (by omega) hj) lt
  have l : u ≤ t+d := by
    apply Nat.le_of_not_lt
    intro earlier
    exact (Int.ne_of_lt (least (t+d) earlier)) y
  -- The one-step upper bound already gives a first entry at u. Show
  -- that the motion cannot return to the same full virgin pose later.
  by_cases late : u<t+d
  · have virgin : (real (t+d)).tape (first (n+1)).loc=0 := by
      rw [←next.1.2 _ (freeAt _),r.untouched]
    have hloc : (real u).head=first (n+1) := by
      have a:=g.1.symm.trans (e.pose _)
      rw [←projects] at a
      exact a
    have nz : (real (u+1)).tape (first (n+1)).loc ≠ 0 := by
      rw [addReal]
      change (step (raw word.cyclic) (real u)).tape _ ≠ 0
      exact (seen_step _ _ _).mpr (Or.inl (congrArg Pose.loc hloc.symm))
    have lower:=grow (real (u+1)) (t+d-(u+1)) (first (n+1)).loc
    rw [←addReal, show u+1+(t+d-(u+1))=t+d by omega,virgin] at lower
    omega
  · rw [show t+d=u by omega];exact least

theorem counted (n : Nat) :
    HasSize (fun z=>(real n).tape z≠0) (fresh rawRule initial n) := by
  induction n with
  | zero => exact ⟨[],by simp,rfl,by simp [real,run,initial]⟩
  | succ n ih =>
    rw [fresh_next,addReal]
    exact support_step _ _ _ ih

theorem earlier (t : Nat) (z : Cell) :
    (real t).tape z≠0 ↔ ∃ j, j<t ∧ location j=z := by
  induction t with
  | zero => simp [real,run,initial]
  | succ n ih =>
    rw [addReal]
    change (step (raw word.cyclic) (real n)).tape z ≠ 0 ↔ _
    rw [seen_step,ih]
    have e : (real n).head.loc=location n := by
      unfold location;rw [←projects];rfl
    rw [e]
    constructor
    · rintro (f|⟨j,jl,f⟩)
      · exact ⟨n,by omega,f.symm⟩
      · exact ⟨j,by omega,f⟩
    · rintro ⟨j,jl,f⟩
      by_cases q : j=n
      · exact Or.inl (by rw [←q,f])
      · exact Or.inr ⟨j,by omega,f⟩

theorem cardinality (r : Recipe e) (exit : ExitAtBottom e)
    (arrival : firstTime 0 1789227) (n : Nat) :
    ∃ t, firstTime n t ∧ (actual t).head=first n ∧
      HasSize (fun z=>∃ i, i≤t ∧ location i=z) (33838+251*n+n*n+7*(n/2)) := by
  have aux (m : Nat) : ∃ t, firstTime m t ∧ started r m t ∧
      fresh rawRule initial (t+1)=predicted m := by
    induction m with
    | zero =>
      have init : started r 0 1789227 := by
        unfold started
        rw [r.entry]
        exact ⟨⟨rfl,fun _ _=>rfl⟩,fun _=>Nat.le_refl _⟩
      exact ⟨1789227,arrival,init,by rw [new r init,r.baseline];rfl⟩
    | succ k ih =>
      obtain ⟨t,atFirst,h,vol⟩ := ih
      obtain ⟨d,hd,g,c⟩ := advance r exit h
      exact ⟨t+d,stepBound r exit h atFirst g,g,by rw [predicted,c,vol]⟩
  obtain ⟨t,h,g,c⟩:=aux n
  refine ⟨t,h,(toReady r g).1.symm.trans (e.pose _),?_⟩
  rw [←formula,←c]
  obtain ⟨sites,nd,len,seen⟩:=counted (t+1)
  exact ⟨sites,nd,len,fun z=>by simp only [seen,earlier,Nat.lt_succ_iff]⟩

#print axioms cardinality
end Gate.Count

