import WindowLogic
import Earlier
/- Show that the only unobserved motions are genuine detours, the specified
   passage, and time below the axis. There is no spatial or temporal cap. -/
namespace Window
open West Flow Paint Axis TwoRow
variable {a b c : Board} {p q : Pose} {i j k : Nat} {l : List Pose}
  {t u : Bool}

def enters (p q : Pose) := p.2.1<2 ∧ 2≤q.2.1
structure Rule (k : Nat) (p q : Pose) (t u : Bool) : Prop where
  first : enters p q → k<6 ∧ t=false ∧ u=true ∧ q=(0,2,0)
  other : ¬enters p q → u=t
  back : 2≤p.2.1 → q.2.1<2 → q=(-1,1,2)

def Ending (k : Nat) (b : Board) (t : Bool) := t=true → Done k b
inductive Stage (k : Nat) (b : Board) (p : Pose) (l : List Pose) (t : Bool) : Prop where
  | box (i : Nat) (h : i<16) (pos : p=decode i) (away : p≠H ∨ t=false)
        (go : Ready k b i l t)
  | west (x : p.1< -2) (y : 0≤p.2.1) (z : p.2.1<2)
        (go : Ready k b 8 l t) (endpt : Ending k b t)
  | east (x : p.1>1) (y : 0≤p.2.1) (z : p.2.1<2) (early : k≠6)
        (go : Ready k b 7 l t) (endpt : Ending k b t)
  | above (hi : 2≤p.2.1) (e : t=true) (go : Ready k b 11 l true)
  | below (low : p.2.1<0) (endpt : Ending k b t)
  | home (yes : p=H) (past : l≠[]) (endpt : Ending k b t)

theorem Stage.done (s : Stage k b H l true) : Done k b := by
  cases s with
  | box _ _ _ h => simp at h
  | west h => simp [H] at h
  | east h => simp [H] at h
  | above h => simp [H] at h
  | below h => simp [H] at h
  | home _ _ v => exact v rfl

theorem shift (eq : F b p=q) :
    (q.1=p.1 ∧ q.2.1=p.2.1+1 ∧ q.2.2=0) ∨
    (q.1=p.1+1 ∧ q.2.1=p.2.1 ∧ q.2.2=1) ∨
    (q.1=p.1 ∧ q.2.1=p.2.1-1 ∧ q.2.2=2) ∨
    (q.1=p.1-1 ∧ q.2.1=p.2.1 ∧ q.2.2=3) := by
  subst q
  rcases p with ⟨x,y,h⟩
  simp only [F,nextPose]
  split <;> simp

theorem westBack (x : p.1< -2) (r : Reach b p) (eq : F b p=q)
    (stay : -2 ≤ q.1) (y : 0≤q.2.1) (z : q.2.1<2) : q=decode 8 := by
  have k := shift eq
  have v := valid b p (colours r).1
  rw [eq] at v
  rcases q with ⟨j,m,n⟩
  change (j,m,n)=(-2,1,1)
  simp only [legal, Prod.mk.injEq] at *
  omega

theorem eastBack (x : p.1>1) (r : Reach b p) (eq : F b p=q)
    (stay : q.1≤1) (y : 0≤q.2.1) (z : q.2.1<2) : q=decode 7 := by
  have k := shift eq
  have v := valid b p (colours r).1
  rw [eq] at v
  rcases q with ⟨j,m,n⟩
  change (j,m,n)=(1,0,3)
  simp only [legal,Prod.mk.injEq] at *
  omega

theorem remoteStep (r : Reach b p) (step : F b p=q) (word : Rule k p q t u)
    (more : p≠H ∨ l=[]) (s : Stage k b p l t) (ex : Outside p) :
    Stage k (update b p) q (p::l) u := by
  have change := shift step
  have keep : ¬enters p q := by
    intro hit
    have eq := (word.first hit).2.2.2
    simp only [enters] at hit
    rw [eq] at change
    unfold Outside at ex
    simp only at change
    rw [eq] at hit
    simp only at hit
    omega
  have sameU := word.other keep
  subst u
  cases s with
  | box i h e =>
    have co := coordinates i h
    rw [e] at ex;unfold Outside at ex;omega
  | west x y z go last =>
    have lo : q.2.1<2 := by unfold enters at keep;omega
    have out : Ending k (update b p) t := fun a => finishRemote (last a) ex
    by_cases below : q.2.1<0
    · exact .below below out
    by_cases left : q.1< -2
    · exact .west left (by omega) lo (remote go ex) out
    have w := westBack x r step (by omega) (by omega) lo
    exact .box 8 (by decide) w (.inl (by rw [w];decide)) (remote go ex)
  | east x y z early go last =>
    have lo : q.2.1<2 := by unfold enters at keep;omega
    have out : Ending k (update b p) t := fun a => finishRemote (last a) ex
    by_cases below : q.2.1<0
    · exact .below below out
    by_cases right : q.1>1
    · exact .east right (by omega) lo early (remote go ex) out
    have w := eastBack x r step (by omega) (by omega) lo
    exact .box 7 (by decide) w (.inl (by rw [w];decide)) (remote go ex)
  | above hi yes go =>
    subst t
    by_cases top : 2≤q.2.1
    · exact .above top rfl (remote go ex)
    have w := word.back hi (by omega)
    exact .box 11 (by decide) w (.inl (by rw [w];decide)) (remote go ex)
  | below low last =>
    have out : Ending k (update b p) t := fun a => finishRemote (last a) ex
    by_cases below : q.2.1<0
    · exact .below below out
    subst q
    exact .home (onlyHome r low (by omega)) (by simp) out
  | home yes past => exact False.elim (past (more.resolve_left (fun h => h yes)))

theorem localStep (r : Reach b p) (h : i<16) (pos : p=decode i)
    (go : Ready k b i l t) (word : Rule k p (F b p) t u) (fresh : p ∉ l) :
    Stage k (update b p) (F b p) (p::l) u := by
  subst p
  have co := coordinates i h
  have ne : F b (decode i) ≠ H := fun e => by
    have := prior (colours r).1 (val b (decode i)) (x:=0) e
    omega
  obtain ⟨j,v,opts⟩ := jump go h fresh (smallDigits r _ _)
  have sameU (low : (F b (decode i)).2.1 < 2) : u=t :=
    word.other (by unfold enters;omega)
  by_cases inner : j<16
  · have eq : F b (decode i)=decode j := by simpa [expected,inner] using v
    have y := (coordinates j inner).2.2.2
    rw [←eq] at y
    rw [sameU y]
    exact .box j inner eq (.inl ne) (opts.inside inner)
  by_cases down : j=16
  · subst j
    simp [expected] at v
    rw [sameU (by omega)]
    exact .below (by omega) (opts.below rfl)
  by_cases top : j=17
  · subst j
    have eq : F b (decode i)=(0,2,0) := by simpa [expected] using v
    obtain ⟨_,initial,yes,_⟩ := word.first ⟨co.2.2.2,by rw [eq];decide⟩
    exact .above (by rw [eq];decide) yes ((opts.enter rfl).2 initial)
  by_cases wrong : j=18
  · subst j
    have eq : F b (decode i)=(-2,2,0) := by simpa [expected] using v
    have same := (word.first ⟨co.2.2.2,by rw [eq];decide⟩).2.2.2
    rw [eq] at same;cases same
  by_cases lft : j=19
  · subst j
    have eq : F b (decode i)=(-3,0,3) := by simpa [expected] using v
    rw [sameU (by rw [eq];decide)]
    exact .west (by rw [eq];decide) (by rw [eq];decide) (by rw [eq];decide)
      (opts.left rfl).1 (opts.left rfl).2
  simp [expected,inner,down,top,wrong,lft] at v
  obtain ⟨num,eq⟩ := v
  rw [sameU (by rw [eq];decide)]
  exact .east (by rw [eq];decide) (by rw [eq];decide) (by rw [eq];decide)
    (opts.right num).1 (opts.right num).2.1 (opts.right num).2.2
end Window
