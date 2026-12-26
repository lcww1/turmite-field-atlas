import Read30

/- Liam Welsh. The ordinary walk, with each optional unit square checked
   against the board as it stands on arrival. No blank-start hypothesis. -/
namespace Passage34
open West Paint Read30
variable {a b : Board} {p q w : Pose} {l : List Pose}

/-- Incoming east headings, with the terminal pose included. -/
def east (p : Pose) : Int := if p.2.2 = 1 then 1 else 0
def bit (p : Pose) : Int := ↑(p.2.2 % 2)

theorem unit (p : Pose) (c : Nat) (h : p.2.2 < 4) :
    let q := nextPose p c
    q.2.2 < 4 ∧ 1 = 4 * east q - 2 * (q.1-p.1) - (bit q-bit p) := by
  obtain ⟨x,y,d⟩ := p
  change d < 4 at h
  have cases4 : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases cases4 with rfl|rfl|rfl|rfl <;>
    by_cases u : 1 ≤ c ∧ c ≤ 4 <;> simp [nextPose,bit,east,u] <;> omega

theorem elapsed (e : Steps a p b q l) (h : p.2.2 < 4) :
    q.2.2 < 4 ∧ (l.length : Int) =
        4 * ((l.map east).sum + east q - east p) - 2 * (q.1-p.1) - (bit q-bit p) := by
  induction e with
  | start => simp [h]
  | @more c z m prev ih =>
    obtain ⟨hz,t⟩ := ih
    have f := unit z (val c z) hz
    simp only [F,List.length_cons,List.map_cons,List.sum_cons]
    exact ⟨f.1,by have g := f.2; omega⟩

theorem centreWest (e : Steps a (44,0,2) b (-45,46,3) l) :
    (l.length : Int) = 177 + 4 * (l.map east).sum := by
  have eq := (elapsed e (by decide)).2
  simp [east,bit] at eq ⊢
  omega

/-- True is a left turn. -/
def agreesTurn (c : Nat) (d : Bool) := (1 ≤ c ∧ c ≤ 4) ↔ d = true
def turn (p : Pose) (d : Bool) := nextPose p (if d then 1 else 0)
def one (p : Pose) (d : Bool) := turn p d
def two (p : Pose) (d : Bool) := turn (one p d) (!d)
def three (p : Pose) (d : Bool) := turn (two p d) (!d)
def four (p : Pose) (d : Bool) := turn (three p d) (!d)
def put1 (b : Board) (p : Pose) := update b p
def put2 (b : Board) (p : Pose) (d : Bool) := update (put1 b p) (one p d)
def put3 (b : Board) (p : Pose) (d : Bool) := update (put2 b p d) (two p d)
def put4 (b : Board) (p : Pose) (d : Bool) := update (put3 b p d) (three p d)
def put5 (b : Board) (p : Pose) (d : Bool) := update (put4 b p d) (four p d)

theorem takes {d : Bool} (h : agreesTurn (val b p) d) : F b p = turn p d := by
  unfold agreesTurn at h
  cases d <;> simp [turn,F,nextPose,h]

theorem geometry (b : Board) (p : Pose) (d : Bool) (h : p.2.2 < 4) :
    val (put4 b p d) (four p d) = (val b p + 1)%10 ∧
    turn (four p d) d = turn p (!d) := by
  obtain ⟨x,y,k⟩ := p
  change k < 4 at h
  have cases4 : k=0 ∨ k=1 ∨ k=2 ∨ k=3 := by omega
  rcases cases4 with rfl|rfl|rfl|rfl <;> cases d <;>
    simp [val,put4,put3,put2,put1,update,put,four,three,two,one,turn,nextPose] <;>
    (repeat' first | rfl | omega | split)

theorem colours (c : Nat) (d : Bool) (hc : c<10) :
    (agreesTurn c d ∧ agreesTurn ((c+1)%10) d) ↔
      (if d then 1 ≤ c ∧ c ≤ 3 else 5 ≤ c ∧ c ≤ 9) := by
  cases d <;> simp [agreesTurn] <;> omega

structure Square (b : Board) (p : Pose) (d : Bool) (w : Pose) : Prop where
  facing : p.2.2 < 4
  enter : agreesTurn (val b p) d
  back : agreesTurn ((val b p+1)%10) d
  first : agreesTurn (val (put1 b p) (one p d)) (!d)
  second : agreesTurn (val (put2 b p d) (two p d)) (!d)
  third : agreesTurn (val (put3 b p d) (three p d)) (!d)
  avoid : p ≠ w ∧ one p d ≠ w ∧ two p d ≠ w ∧ three p d ≠ w ∧ four p d ≠ w

/-- Each arc ends at the same pose as a direct turn. All five writes remain. -/
theorem insertSquare {d : Bool} (s : Square b q d w) (t : Steps a p b q l) :
    Steps a p (put5 b q d) (turn q (!d))
      (four q d :: three q d :: two q d :: one q d :: q :: l) := by
  have t1 : Steps a p (put1 b q) (one q d) (q::l) := by
    unfold one
    rw [← takes s.enter]
    exact .more t
  have t2 : Steps a p (put2 b q d) (two q d) (one q d::q::l) := by
    unfold two
    rw [← takes s.first]
    exact .more t1
  have t3 : Steps a p (put3 b q d) (three q d) (two q d::one q d::q::l) := by
    unfold three
    rw [← takes s.second]
    exact .more t2
  have t4 : Steps a p (put4 b q d) (four q d) (three q d::two q d::one q d::q::l) := by
    unfold four
    rw [← takes s.third]
    exact .more t3
  obtain ⟨z,u⟩ := geometry b q d s.facing
  have g := s.back
  rw [← z] at g
  rw [← u,← takes g]
  exact .more t4

inductive Route (a : Board) (p w : Pose) : Board → Pose → Nat → Nat → Prop where
  | start : Route a p w a p 0 0
  | direct {b q n k d} (prev : Route a p w b q n k)
      (avoid : q ≠ w) (ok : agreesTurn (val b q) d) :
      Route a p w (update b q) (turn q d) (n+1) k
  | square {b q n k d} (prev : Route a p w b q n k) (s : Square b q d w) :
      Route a p w (put5 b q d) (turn q (!d)) (n+1) (k+1)

theorem sound {n k : Nat} (r : Route a p w b q n k) :
    ∃ m, Steps a p b q m ∧ w ∉ m ∧ m.length = n + 4*k := by
  induction r with
  | start => exact ⟨[],.start,by simp,by simp⟩
  | @direct b q n k d prev avoid ok ih =>
    obtain ⟨m,t,off,len⟩ := ih
    rw [← takes ok]
    exact ⟨q::m,.more t,by simp [Ne.symm avoid,off],by simp;omega⟩
  | @square b q n k d prev s ih =>
    obtain ⟨m,t,off,len⟩ := ih
    obtain ⟨aa,bb,cc,dd,ee⟩ := s.avoid
    exact ⟨_,insertSquare s t,
      by simp [Ne.symm aa,Ne.symm bb,Ne.symm cc,Ne.symm dd,Ne.symm ee,off],by simp;omega⟩

theorem firstWest (r : Route a (44,0,2) (-45,46,3) b (-45,46,3) 289 3) :
    ∃ m, Steps a (44,0,2) b (-45,46,3) m ∧ (-45,46,3) ∉ m ∧ m.length = 301 :=
  sound r

/-- Coupled replays record the equal colour *before* each update. -/
inductive Together (a f : Board) (p : Pose) : Board → Board → Pose → List Pose → Prop where
  | start : Together a f p a f p []
  | more {b g q m} (prev : Together a f p b g q m)
      (eq : val b q = val g q) :
      Together a f p (update b q) (update g q) (F b q) (q::m)

theorem preserve {g : Board} (eq : val b p = val g p) (z : Pose)
    (old : val b z = val g z) : val (update b p) z = val (update g p) z := by
  unfold val at eq old
  simp [update,put,val,eq,old]

/-- Intervening work away from the new departure footprint may be ignored.
    The terminal colour is not asserted unless it too was preserved. -/
theorem transfer {f : Board} (t : Steps a p b q l)
    (matchAt : ∀ z ∈ l, val a z = val f z) :
    ∃ g, Steps f p g q l ∧ Together a f p b g q l ∧
      ∀ z, val a z = val f z → val b z = val g z := by
  induction t with
  | start => exact ⟨f,.start,.start,fun _ h => h⟩
  | @more b q l prev ih =>
    obtain ⟨g,copy,coupled,agree⟩ := ih (fun z hz => matchAt z (List.mem_cons_of_mem q hz))
    have eq := agree q (matchAt q (by simp))
    have move : F b q = F g q := by unfold F;rw [eq]
    refine ⟨update g q,?_,.more coupled eq,fun z h => preserve eq z (agree z h)⟩
    rw [move]
    exact .more copy

#print axioms transfer
#print axioms firstWest
#print axioms centreWest
#print axioms colours
end Passage34
