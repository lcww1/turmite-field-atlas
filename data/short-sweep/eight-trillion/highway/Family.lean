import Band
/-!
# A family of highways of periods 272 + 64k

Nothing here assumes the existence of a highway. The two finite interfaces
and the middle band in Band.lean generate a trace for each k. The invariant
for future reads in Trajectory.lean supplies a finite starting grid.
-/
namespace Strip
open Dir

def layers : Nat → Excursions
  | 0 => top
  | k+1 => insertBand (layers k)

def route (k : Nat) := assembled (layers k)
def period (k : Nat) := 272+64*k

theorem route_len (k : Nat) : (route k).length = period k := by
  have h : (flat (layers k)).length = 136+64*k := by
    induction k with
    | zero => decide +kernel
    | succ k ih => rw [layers,length_grows,ih]; omega
  rw [route,length_full,h,period]
  omega

theorem route_ok {f : Policy} (ext : Extends f) (k : Nat) :
    joins origin (route k) endpoint = true ∧ compatible f (route k) ∧
    line (-6) (route k) = line (-6) bottom := by
  have h : ports (layers k) ∧ Upper (flat (layers k)) ∧ compatible f (flat (layers k)) := by
    induction k with
    | zero =>
      exact ⟨top_ports,fun h h' => empty_line tip_ok h (by omega),checked tip_ok ext⟩
    | succ k ih =>
      rw [layers]
      refine ⟨insert_ports ih.1,?_,?_⟩
      · intro h h'
        rw [above _ ih.2.1,ite_eq_left (by omega)]
        exact empty_line middle_ok _ (by omega)
      · intro h
        rw [above _ ih.2.1]
        split
        · exact checked middle_ok ext _
        · exact ih.2.2 _
  refine ⟨connect h.1,?_,?_⟩
  · intro z
    rw [route,lower _ h.2.1]
    split
    · exact checked low_ok ext _
    · exact h.2.2 _
  · rw [route,lower _ h.2.1,ite_eq_left (by decide)]

theorem any_extension {f : Policy} (ext : Extends f) (k : Nat) :
    FiniteStart (initial (route k)) ∧ Highway f (initial (route k)) (period k) := by
  have h := route_ok ext k
  refine ⟨seed_finite _,?_⟩
  rw [← route_len]
  exact highway (by rw [route_len,period]; omega) h.1 h.2.1

def word8 (i : Nat) : Bool := [false,false,true,false,true,true,false,true][i%8]'(by simp;omega)
theorem fits8 : Extends word8 := by
  intro i hi
  have h : ∀ j : Fin 9, word8 j.val = opening j.val := by decide +kernel
  exact h ⟨i,hi⟩

theorem eight (k : Nat) :
    FiniteStart (initial (route k)) ∧ Highway word8 (initial (route k)) (272+64*k) :=
  any_extension fits8 k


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

theorem low {f : Policy} (ext : Extends f) (k : Nat) :
    (∃ t, (run f (launch (route k)) t).pose.h = -6) ∧
    (∀ t, (run f (launch (route k)) t).pose.h = -6 →
      (run f (launch (route k)) t).pose.x % 2 = 1) := by
  have ok := route_ok ext k
  have first : line (-6) bottom ≠ [] := by decide +kernel
  have odd : ∀ v ∈ line (-6) bottom, v.1 % 2 = 1 := by decide +kernel
  rw [← ok.2.2] at first odd
  constructor
  · obtain ⟨v,hv⟩ := List.exists_mem_of_ne_nil _ first
    obtain ⟨t,ht,e,_⟩ := in_line.mp hv
    have h := position ok.1 ok.2.1 0 t (by omega)
    simp only [Nat.zero_mul,Nat.zero_add] at h
    exact ⟨t,by rw [h]; simp [Pose.shift,e]⟩
  · intro t
    let n := (route k).length
    have hn : 0<n := by unfold n; rw [route_len,period]; omega
    have hr := Nat.mod_lt t hn
    have q := position ok.1 ok.2.1 (t/n) (t%n) (Nat.le_of_lt hr)
    rw [Nat.mul_comm,Nat.add_comm,show t%n+n*(t/n)=t from Nat.mod_add_div t n] at q
    rw [q]
    simp only [Pose.shift,Int.add_zero]
    intro he
    obtain ⟨d,hd⟩ := at_low (s:=route k) hr
    rw [he] at hd
    have := odd _ hd
    dsimp at this
    omega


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

theorem period_travel {f : Policy} (ext : Extends f) (k : Nat) :
    Travels f (launch (route k)) 0 (period k) 0 (-2) := by
  intro t _
  have q := (any_extension ext k).2.2 t
  change (run f (launch (route k)) (t+period k)).pose =
    (run f (launch (route k)) t).pose.shift 0 (-2) at q
  rw [q]
  exact ⟨rfl,rfl⟩

/-- Even for positions alone, no shorter eventual period is possible. -/
theorem least {f : Policy} (ext : Extends f) (k T d : Nat) (dh dx : Int)
    (hd : d>0) (claim : Travels f (launch (route k)) T d dh dx) :
    period k ≤ d := by
  have hp : 0 < period k := (any_extension ext k).2.1
  have a := times (period_travel ext k) d T (by omega)
  have b := times claim (period k) T (by omega)
  rw [Nat.mul_comm d] at a
  have flat : (period k:Int)*dh=0 := by omega
  have HH : dh=0 := (Int.mul_eq_zero.mp flat).resolve_left (by omega)
  have drift : (period k:Int)*dx = -2*(d:Int) := by omega
  by_cases h : period k ≤ d
  · exact h
  exfalso
  have hneg : dx < 0 := by
    by_cases h₁ : 0 ≤ dx
    · have := Int.mul_nonneg (show (0:Int)≤period k by omega) h₁
      omega
    · omega
  have hs : -2 < dx := by
    by_cases h₂ : dx ≤ -2
    · have := Int.mul_le_mul_of_nonneg_left h₂ (show (0:Int) ≤ period k by omega)
      omega
    · omega
  obtain ⟨⟨t,ht⟩,odd⟩ := low ext k
  have hh := times (period_travel ext k) T t (by omega)
  have he : t+T*period k ≥ T := by
    have := Nat.mul_le_mul_left T hp
    omega
  have lo : (run f (launch (route k)) (t+T*period k)).pose.h = -6 := by omega
  have h' := claim _ he
  have op := odd _ lo
  have oq := odd (t+T*period k+d) (by omega)
  omega

theorem infinitely_many (k : Nat) :
    ∃ g, FiniteStart g ∧ Highway word8 g (272+64*k) ∧
    ∀ T d dh dx, d>0 → Travels word8 ⟨origin,g⟩ T d dh dx → 272+64*k ≤ d :=
  ⟨initial (route k), (eight k).1, (eight k).2,least fits8 k⟩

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

theorem reads_repeat {f : Policy} (ext : Extends f) (k t : Nat) :
    read (run f (launch (route k)) (t+period k)) = read (run f (launch (route k)) t) := by
  let p := (route k).length
  let i := t%p
  let j := t/p
  let a := point endpoint (route k) i
  have ok := route_ok ext k
  have hw := (any_extension ext k).2
  have hi : i<p := Nat.mod_lt _ (show 0<p by unfold p;rw [route_len,period];omega)
  have loc : (run f (launch (route k)) t).pose = a.shift 0 (-2*(j:Int)) := by
    have h := position ok.1 ok.2.1 j i (by omega)
    have e : j*p+i=t := by rw [Nat.mul_comm,Nat.add_comm];exact Nat.mod_add_div t p
    exact (congrArg (fun v => (run f (launch (route k)) v).pose) e.symm).trans h
  obtain ⟨v,hv⟩ := at_low (s:=route k) hi
  let x := a.x + (-2*(j:Int))
  have jpos : (0:Int) ≤ j := Int.natCast_nonneg _
  have up : upcoming x (line a.h (route k)) := by
    exact ⟨(a.x,v),hv,by dsimp only [x]; omega,by dsimp only [x]; omega⟩
  have b := (blocks ok.1 ok.2.1 1).2 a.h x up
  simp only [Nat.one_mul,Int.natCast_one,Int.mul_one,route_len] at b
  have he : (run f (launch (route k)) (period k)).board (a.h,x-2) =
        initial (route k) (a.h,x) := by
    rw [show x-2=x+(-2) by omega,b]
    simp [initial,up]
  have post : (run f (launch (route k)) (t+period k)).pose =
      (a.shift 0 (-2*(j:Int))).shift 0 (-2) := (hw.2 t).trans (by rw [← loc];rfl)
  unfold read
  rw [post,loc]
  simpa [Pose.atSite,Pose.shift,x,launch,Int.sub_eq_add_neg] using synchronised hw a.h x he t

/-- The colours read at each phase also agree on every later copy. -/
theorem full_family {n : Nat} {f : Policy} (hn : 0<n) (ext : Extends f)
    (periodic : ∀ i, f i = f (i%n)) (k : Nat) :
    ∃ g, FiniteStart g ∧ (∀ z, g z < n) ∧ Highway f g (period k) ∧
      (∀ t, read (run f ⟨origin,g⟩ (t+period k)) % n = read (run f ⟨origin,g⟩ t) % n) ∧
      ∀ T d dh dx, d>0 → Travels f ⟨origin,g⟩ T d dh dx → period k ≤ d := by
  let a := initial (route k)
  let g : Grid := fun z => a z % n
  have cmp (t : Nat) := congruent (n:=n) periodic
      (show agrees n ⟨origin,g⟩ (launch (route k)) from ⟨rfl,fun z => Nat.mod_mod _ n⟩) t
  have e (t : Nat) := (cmp t).1
  have r (t : Nat) : read (run f ⟨origin,g⟩ t) % n = read (run f (launch (route k)) t) % n := by
    unfold read
    rw [e t]
    exact (cmp t).2 _
  have h := any_extension ext k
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
    rw [r,r,reads_repeat ext]
  · intro T d dh dx hd hT
    apply least ext k T d dh dx hd
    intro t ht
    simpa only [e] using hT t ht

theorem eight_letter (k : Nat) :
    ∃ g, FiniteStart g ∧ (∀ z, g z < 8) ∧ Highway word8 g (272+64*k) ∧
      (∀ t, read (run word8 ⟨origin,g⟩ (t+(272+64*k))) % 8 = read (run word8 ⟨origin,g⟩ t) % 8) ∧
      ∀ T d dh dx, d>0 → Travels word8 ⟨origin,g⟩ T d dh dx → 272+64*k ≤ d :=
  full_family (n:=8) (by decide) fits8 (by intro i; simp [word8]) k

end Strip
#print axioms Strip.eight_letter
#print axioms Strip.full_family
