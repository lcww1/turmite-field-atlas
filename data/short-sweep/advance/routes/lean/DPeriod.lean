import DRows

/-!
# From an ordered period certificate to a physical cyclic-palette walk

The leastness witness used here is local. One period begins at horizontal
coordinate zero on the ground line and never departs from minus one on that
line. A hypothetical shorter translation would need just that missing site.
-/
namespace Diagonal
open Dir

structure Witness (f : Policy) (p : Nat) (s : Trace) : Prop where
  pos : p>0
  count : s.length=p
  path : joins origin s endpoint=true
  plays : compatible f s
  floor : line 0 s = [(0,false),(0,false),(1,false)]

theorem Witness.live {f : Policy} {p : Nat} {s : Trace} (w : Witness f p s) :
    FiniteStart (initial s) ∧ Highway f (initial s) p := by
  refine ⟨seed_finite _,?_⟩
  rw [←w.count]
  exact highway (by rw [w.count]; exact w.pos) w.path w.plays

theorem in_line {s : Trace} {h : Int} {z : Int × Bool} :
    z ∈ line h s ↔ ∃ i < s.length, (point endpoint s i).h = h ∧
        (point endpoint s i).x = z.1 ∧ (s[i]?).map Prod.snd = some z.2 := by
  induction s with
  | nil => simp [line]
  | cons e s ih =>
    rw [line,List.length_cons]
    constructor
    · intro hz
      have lift (h' : z ∈ line h s) :
          ∃ i < (e::s).length, (point endpoint (e::s) i).h = h ∧
           (point endpoint (e::s) i).x = z.1 ∧ ((e::s)[i]?).map Prod.snd = some z.2 := by
        obtain ⟨i,hi,a,b,c⟩ := ih.mp h'
        exact ⟨i+1,Nat.succ_lt_succ hi,a,b,c⟩
      split at hz
      · rcases List.mem_cons.mp hz with rfl|hx
        · exact ⟨0,by omega,by assumption,rfl,rfl⟩
        · exact lift hx
      · exact lift hz
    · rintro ⟨i,hi,a,b,c⟩
      cases i with
      | zero =>
        simp only [point] at a b
        simp only [List.getElem?_cons_zero,Option.map_some,Option.some.injEq] at c
        rw [ite_eq_left a]
        exact List.mem_cons.mpr (.inl (Prod.ext b.symm c.symm))
      | succ i =>
        have hx := ih.mpr ⟨i,by omega,a,b,c⟩
        split
        · exact List.mem_cons_of_mem _ hx
        · exact hx

theorem at_low {s : Trace} {i : Nat} (hi : i<s.length) :
    ∃ d, ((point endpoint s i).x,d) ∈ line (point endpoint s i).h s := by
  refine ⟨s[i].2,in_line.mpr ⟨i,hi,rfl,rfl,?_⟩⟩
  simp [hi]

/-- Arbitrary eventual positional translation in (height,east) coordinates. -/
def Travels (f : Policy) (s : Walk) (T d : Nat) (dh dx : Int) :=
  ∀ t ≥ T, (run f s (t+d)).pose.h = (run f s t).pose.h + dh ∧
            (run f s (t+d)).pose.x = (run f s t).pose.x + dx

theorem times {f : Policy} {s : Walk} {T d : Nat} {dh dx : Int}
    (h : Travels f s T d dh dx) (j t : Nat) (ht : t ≥ T) :
    (run f s (t+j*d)).pose.h = (run f s t).pose.h + (j:Int)*dh ∧
    (run f s (t+j*d)).pose.x = (run f s t).pose.x + (j:Int)*dx := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [Nat.succ_mul,← Nat.add_assoc]
    have h' := h (t+j*d) (by omega)
    rw [h'.1,h'.2,ih.1,ih.2,Int.natCast_succ,Int.add_mul,Int.add_mul]
    simp [Int.add_assoc]


theorem Witness.travel {f : Policy} {p : Nat} {s : Trace} (w : Witness f p s) :
    Travels f (launch s) 0 p 0 (-2) := by
  intro t _
  have q := w.live.2.2 t
  change (run f (launch s) (t+p)).pose = (run f (launch s) t).pose.shift 0 (-2) at q
  rw [q]
  exact ⟨rfl,rfl⟩

/-- The velocity constrains any shorter displacement to exactly (0,−1)
in diagonal coordinates. Returning that early would visit a missing site. -/
theorem Witness.least {f : Policy} {p : Nat} {s : Trace} (w : Witness f p s)
    (T d : Nat) (dh dx : Int) (hd : d>0) (claim : Travels f (launch s) T d dh dx) :
    p ≤ d := by
  have hp : 0<p := w.pos
  have a := times w.travel d T (by omega)
  have b := times claim p T (by omega)
  rw [Nat.mul_comm d] at a
  have flat : (p:Int)*dh=0 := by omega
  have HH : dh=0 := (Int.mul_eq_zero.mp flat).resolve_left (by omega)
  have drift : (p:Int)*dx = -2*(d:Int) := by omega
  by_cases h : p ≤ d
  · exact h
  exfalso
  have hneg : dx < 0 := by
    by_cases h₁ : 0 ≤ dx
    · have := Int.mul_nonneg (show (0:Int)≤p by omega) h₁
      omega
    · omega
  have hs : -2 < dx := by
    by_cases h₂ : dx ≤ -2
    · have := Int.mul_le_mul_of_nonneg_left h₂ (show (0:Int) ≤ p by omega)
      omega
    · omega
  have reached : 0+T*p ≥ T := by
    have := Nat.mul_le_mul_left T hp
    omega
  have start := times w.travel T 0 (by omega)
  have finish := times w.travel T d (by omega)
  have alt := claim _ reached
  rw [show 0+T*p+d=d+T*p by omega] at alt
  have z : (run f (launch s) 0).pose = ⟨0,0,S⟩ := rfl
  rw [z] at start
  dsimp only at start
  have here : (run f (launch s) d).pose.h = 0 ∧ (run f (launch s) d).pose.x = -1 := by omega
  have hd' : d < s.length := by rw [w.count]; omega
  have loc := position w.path w.plays 0 d (by omega)
  simp only [Nat.zero_mul,Nat.zero_add] at loc
  rw [loc] at here
  simp [Pose.shift] at here
  obtain ⟨u,mem⟩ := at_low (s:=s) hd'
  rw [here.1,here.2,w.floor] at mem
  simp at mem

/-- Physical readings depend only on departure counts modulo the palette. -/
def agrees (n : Nat) (a b : Walk) :=
  a.pose = b.pose ∧ ∀ z, a.board z % n = b.board z % n

theorem congruent {n : Nat} {f : Policy}
    (periodic : ∀ i, f i = f (i%n)) {a b : Walk} (ha : agrees n a b) (t : Nat) :
    agrees n (run f a t) (run f b t) := by
  induction t with
  | zero => exact ha
  | succ t ih =>
    refine ⟨?_,?_⟩
    · change advance (run f a t).pose (f _) = advance (run f b t).pose (f _)
      have he (z : Site) : f ((run f a t).board z) = f ((run f b t).board z) := by
        rw [periodic ((run f a t).board z), ih.2, ← periodic]
      rw [he,ih.1]
    · intro z
      simp only [run,step,put]
      rw [Nat.add_mod,ih.1,ih.2,← Nat.add_mod]

/-- Comparing the two walks one period apart, every pair of corresponding
cells receives the same number of writes after the comparison starts. -/
theorem synchronised {f : Policy} {g : Grid} {p : Nat} (hw : Highway f g p)
    (h x : Int) (same : (run f ⟨origin,g⟩ p).board (h,x-2) = g (h,x)) (t : Nat) :
    (run f ⟨origin,g⟩ (t+p)).board (h,x-2) = (run f ⟨origin,g⟩ t).board (h,x) := by
  induction t with
  | zero => simpa [run] using same
  | succ t ih =>
    rw [Nat.succ_add]
    simp only [run,step,put,hw.2 t,ih,Pose.atSite,Pose.shift,Prod.mk.injEq]
    split <;> split <;> first | rfl | omega

def read (s : Walk) := s.board s.pose.atSite


theorem Witness.reads_repeat {f : Policy} {P : Nat} {s : Trace} (w : Witness f P s)
    (t : Nat) : read (run f (launch s) (t+P)) = read (run f (launch s) t) := by
  let p := s.length
  let i := t%p
  let j := t/p
  let a := point endpoint s i
  have hw := w.live.2
  have hi : i<p := Nat.mod_lt _ (show 0<p by unfold p;rw [w.count];exact w.pos)
  have loc : (run f (launch s) t).pose = a.shift 0 (-2*(j:Int)) := by
    have h := position w.path w.plays j i (by omega)
    have e : j*p+i=t := by rw [Nat.mul_comm,Nat.add_comm];exact Nat.mod_add_div t p
    exact (congrArg (fun v => (run f (launch s) v).pose) e.symm).trans h
  obtain ⟨v,hv⟩ := at_low (s:=s) hi
  let x := a.x + (-2*(j:Int))
  have jpos : (0:Int) ≤ j := Int.natCast_nonneg _
  have up : upcoming x (line a.h s) := by
    exact ⟨(a.x,v),hv,by dsimp only [x]; omega,by dsimp only [x]; omega⟩
  have b := (blocks w.path w.plays 1).2 a.h x up
  simp only [Nat.one_mul,Int.natCast_one,Int.mul_one,w.count] at b
  have he : (run f (launch s) P).board (a.h,x-2) =
        initial s (a.h,x) := by
    rw [show x-2=x+(-2) by omega,b]
    simp [initial,up]
  have post : (run f (launch s) (t+P)).pose =
      (a.shift 0 (-2*(j:Int))).shift 0 (-2) := (hw.2 t).trans (by rw [← loc];rfl)
  unfold read
  rw [post,loc]
  simpa [Pose.atSite,Pose.shift,x,launch,Int.sub_eq_add_neg] using synchronised hw a.h x he t


/-- One finite field, palette-valued everywhere, with recurring physical reads,
prescribed poses and no shorter eventual positional translation. -/
def Realises (f : Policy) (n p : Nat) :=
  ∃ g, FiniteStart g ∧ (∀ z, g z < n) ∧ Highway f g p ∧
    (∀ t, read (run f ⟨origin,g⟩ (t+p)) % n = read (run f ⟨origin,g⟩ t) % n) ∧
    ∀ T d dh dx, d>0 → Travels f ⟨origin,g⟩ T d dh dx → p ≤ d

theorem Witness.realises {n p : Nat} {f : Policy} {s : Trace} (w : Witness f p s)
    (hn : 0<n) (periodic : ∀ i, f i = f (i%n)) : Realises f n p := by
  let a := initial s
  let g : Grid := fun z => a z % n
  have cmp (t : Nat) := congruent (n:=n) periodic
      (show agrees n ⟨origin,g⟩ (launch s) from ⟨rfl,fun z => Nat.mod_mod _ n⟩) t
  have e (t : Nat) := (cmp t).1
  have r (t : Nat) : read (run f ⟨origin,g⟩ t) % n = read (run f (launch s) t) % n := by
    unfold read
    rw [e t]
    exact (cmp t).2 _
  have h := w.live
  refine ⟨g,?_,fun z => Nat.mod_lt _ hn,⟨h.2.1,?_⟩,?_,?_⟩
  · obtain ⟨b,hb⟩ := h.1
    refine ⟨b,?_⟩
    intro z x ne
    apply hb
    intro h₀
    apply ne
    simp [g,a,h₀]
  · intro t
    rw [e,e]
    exact h.2.2 t
  · intro t
    rw [r,r,w.reads_repeat]
  · intro T d dh dx hd hT
    apply w.least T d dh dx hd
    intro t ht
    simpa only [e] using hT t ht

end Diagonal
