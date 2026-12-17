import GateBridge

/-! A mixed quarter-turn ant cannot remain in a finite polygon.
This local application proves existence of a first exit in the physical dynamics.
The identity of the exit remains a separate, open question. -/
namespace Gate
open StripGeometry StripMotion

def location (t : Nat) := (actual t).head.loc
def level (z : Cell) := z.1 + z.2

theorem actual_next (t : Nat) : actual (t+1) = step rule (actual t) := by
  unfold actual
  rw [run_add]
  rfl

theorem actual_plus (t k : Nat) : actual (t+k) = run rule (actual t) k :=
  run_add _ _ _ _

theorem comes_from (t : Nat) :
    location (t+1) = add (location t) (actual (t+1)).head.dir := by
  unfold location
  rw [actual_next]
  rfl

theorem orientation (t : Nat) :
    let z := location t
    let d := (actual t).head.dir
    (level z % 2 = 0 ∧ (d=(0,1) ∨ d=(0,-1))) ∨
    (level z % 2 = 1 ∧ (d=(1,0) ∨ d=(-1,0))) := by
  induction t with
  | zero => decide
  | succ n ih =>
    unfold location at *
    rw [actual_next]
    dsimp only [step, rule, Word.physical, add, level] at *
    rcases ih with ⟨_,h|h⟩|⟨_,h|h⟩ <;>
      rw [h] <;> unfold turn <;> split <;> simp <;> omega

/-- A maximum of the coordinate sum after time zero forces the turn
by parity. We record the forbidden colour at that departure. -/
theorem peak (t : Nat)
    (h1 : level (location t) ≤ level (location (t+1)))
    (h2 : level (location (t+2)) ≤ level (location (t+1))) :
    (actual (t+1)).tape (location (t+1)) ≠
      (if level (location (t+1)) % 2 = 0 then 2 else 0) := by
  have up : 0 ≤ level (actual (t+1)).head.dir := by
    rw [comes_from] at h1
    simp only [level,add] at *
    omega
  have next : level (turn (word.bit ((actual (t+1)).tape (location (t+1))))
        (actual (t+1)).head.dir) ≤ 0 := by
    have h : location (t+2) = add (location (t+1))
      (turn (word.bit ((actual (t+1)).tape (location (t+1))))
        (actual (t+1)).head.dir) := by
      unfold location
      rw [actual_next (t+1)]
      rfl
    rw [h] at h2
    simp only [level,add] at *
    omega
  intro bad
  rw [bad] at next
  have p:=orientation (t+1)
  dsimp only at p
  rcases p with ⟨e,h|h⟩|⟨e,h|h⟩ <;>
    rw [e,h] at next <;> rw [h] at up <;> first | exact (by decide : ¬ 0 ≤ (-1:Int)) up | exact (by decide : ¬ (1:Int) ≤ 0) next

def Often (P : Nat → Prop) := ∀ N, ∃ t, N ≤ t ∧ P t

theorem earliest {P : Nat → Prop} {n : Nat} (h : P n) :
    ∃ m, P m ∧ ∀ j, j<m → ¬P j := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases alt : ∃ j, j<n ∧ P j
    · obtain ⟨j,lt,f⟩ := alt
      exact ih j lt f
    · exact ⟨n,h,fun j lt f => alt ⟨j,lt,f⟩⟩

theorem visit {z : Cell} (rep : Often (fun t => location t=z)) (n : Nat) :
    ∃ m, n ≤ m ∧ location m = z ∧ (actual m).tape z = (actual n).tape z := by
  obtain ⟨t,ht,h⟩ := rep n
  obtain ⟨m,⟨hm,p⟩,first⟩ := earliest (P := fun j => n ≤ j ∧ location j = z)
    (n:=t) ⟨ht,h⟩
  have safe : Within rule (fun a => a≠z) (actual n) (m-n) := by
    intro j lt
    rw [←actual_plus]
    exact fun e => first (n+j) (by omega) ⟨by omega,e⟩
  have eq := safe.unchanged (z:=z) (by simp)
  rw [←actual_plus,show n+(m-n)=m by omega] at eq
  exact ⟨m,hm,p,eq⟩

theorem cycle {z : Cell} (rep : Often (fun t => location t=z))
    (n k : Nat) :
    ∃ m, n ≤ m ∧ (actual m).tape z = ((actual n).tape z+k+1)%19 := by
  have advance (j : Nat) : ∃ m, j ≤ m ∧ (actual m).tape z = ((actual j).tape z+1)%19 := by
    obtain ⟨m,hm,p,e⟩:=visit rep j
    refine ⟨m+1,by omega,?_⟩
    rw [actual_next,←e]
    unfold location at p
    simp only [step,rule,Word.physical,write,p,ite_true]
    rfl
  induction k with
  | zero => exact advance n
  | succ k ih =>
    obtain ⟨u,hu,s⟩:=ih
    obtain ⟨m,hm,v⟩:=advance u
    refine ⟨m,by omega,?_⟩
    rw [v,s,Nat.mod_add_mod]
    congr 1

theorem maximal {P : Nat → Prop} {f : Nat → Int} {l u : Int}
    (often : Often P) (lo : ∀ t, P t → l ≤ f t)
    (hi : ∀ t, P t → f t ≤ u) (k : Nat) (width : u-l ≤ k) :
    ∃ v, Often (fun t => P t ∧ f t=v) ∧ ∃ N, ∀ t, N ≤ t → P t → f t ≤ v := by
  induction k generalizing u P with
  | zero =>
    refine ⟨u,?_,0,fun t _ => hi t⟩
    intro N
    obtain ⟨t,ht,p⟩:=often N
    exact ⟨t,ht,p,by have :=lo t p; have :=hi t p; omega⟩
  | succ k ih =>
    by_cases h : Often (fun t => P t ∧ f t=u)
    · exact ⟨u,h,0,fun t _ => hi t⟩
    unfold Often at h
    have h:=Classical.not_forall.mp h
    simp only [not_exists] at h
    obtain ⟨a,h⟩:=h
    have r : Often (fun t => a ≤ t ∧ P t) := by
      intro N
      obtain ⟨t,ht,p⟩:=often (max a N)
      exact ⟨t,by omega,by omega,p⟩
    have small : ∀ t, (a ≤ t ∧ P t) → f t ≤ u-1 := by
      intro t hf
      have : f t ≠ u := fun e => h t ⟨hf.1,hf.2,e⟩
      have := hi t hf.2
      omega
    obtain ⟨v,hv,N,hN⟩:=ih r (fun t hh=>lo t hh.2) small (by omega)
    refine ⟨v,?_,max N a,fun t ht p=>hN t (by omega) ⟨by omega,p⟩⟩
    intro m
    obtain ⟨t,ht,⟨_,hp⟩,he⟩:=hv m
    exact ⟨t,ht,hp,he⟩

theorem unbounded (N : Nat) (L U : Int)
    (bound : ∀ t, N ≤ t → L ≤ level (location t) ∧ level (location t) ≤ U ∧
      L ≤ (location t).1 ∧ (location t).1 ≤ U) : False := by
  have often : Often (fun t=> N ≤ t) := fun a=>⟨max a N,by omega,by omega⟩
  obtain ⟨v,rep,A,ha⟩:=maximal (f:=fun t=>level (location t)) often
    (fun t h=>(bound t h).1) (fun t h=>(bound t h).2.1) (U-L).toNat (by omega)
  obtain ⟨x,inf,_⟩:=maximal (f:=fun t=>(location t).1) rep
    (fun t h=>(bound t h.1).2.2.1) (fun t h=>(bound t h.1).2.2.2) (U-L).toNat (by omega)
  let z : Cell := (x,v-x)
  have vz : level z = v := by unfold level z; dsimp; omega
  have recur : Often (fun t=>location t=z) := by
    intro n
    obtain ⟨t,ht,⟨_,l⟩,e⟩:=inf n
    refine ⟨t,ht,?_⟩
    unfold level at l
    apply Prod.ext
    · exact e
    · change (location t).2=v-x; omega
  let c : Nat := if v % 2 = 0 then 2 else 0
  have hc : c<19 := by unfold c;split <;> omega
  let n := A+N+1
  let m := (actual n).tape z
  let k := 18+c-m%19
  have eq : (m+k+1)%19=c := by unfold k;omega
  obtain ⟨s,hs,e⟩:=cycle recur n k
  obtain ⟨t,ht,p,h⟩:=visit recur s
  have pos : 0<t := by unfold n at hs;omega
  obtain _|t:=t
  · omega
  unfold n at hs
  have left := ha t (by omega) (by omega)
  have right := ha (t+2) (by omega) (by omega)
  have m1 : level (location (t+1))=v := by rw [p,vz]
  have bad:=peak t (by rw [m1];exact left) (by rw [m1];exact right)
  apply bad
  rw [m1,p,h,e]
  exact eq

def pocket (n : Nat) (z : Cell) : Prop :=
  region n z ∧ 55 ≤ z.1-z.2 ∧ 0 ≤ level z

/-- Existence of the first exit is unconditional, whatever the actual
colour field is when the ant enters this finite polygon. -/
theorem firstExit (n T : Nat) :
    ∃ k, Within rule (pocket n) (actual T) k ∧
      ¬ pocket n (run rule (actual T) k).head.loc := by
  have leaves : ∃ j, ¬pocket n (location (T+j)) := by
    apply Classical.byContradiction
    intro h
    have all : ∀ j, pocket n (location (T+j)) := fun j => Classical.byContradiction (fun f => h ⟨j,f⟩)
    apply unbounded T 0 (2*X n)
    intro t ht
    have b:=all (t-T)
    rw [show T+(t-T)=t by omega] at b
    unfold pocket region level at *
    omega
  obtain ⟨j,h⟩:=leaves
  obtain ⟨k,out,safe⟩:=earliest (P:=fun u=> ¬pocket n (location (T+u))) (n:=j) h
  refine ⟨k,?_,?_⟩
  · intro i hi
    rw [←actual_plus]
    exact Classical.byContradiction (safe i hi)
  · rw [←actual_plus]
    exact out

/-- The sole remaining physical condition once the exterior is supplied.
Only an exit test is needed, not any time or label bound in the pocket. -/
def ExitAtBottom (e : Exterior) : Prop :=
  ∀ n t, Ready e n t → ∀ k, Within rule (pocket n) (inlet n (actual t)) k →
    ¬ pocket n (run rule (inlet n (actual t)) k).head.loc →
    (run rule (inlet n (actual t)) k).head = low n

theorem exitImpliesEscape {e : Exterior} (h : ExitAtBottom e) : Escape e := by
  intro n t ready
  obtain ⟨k,safe,out⟩:=firstExit n (t+lead n)
  rw [actual_plus] at safe out
  exact ⟨k,safe.weaken (fun _ h=>h.1),h n t ready k safe out⟩

theorem bottomExcludesHighway {e : Exterior} (h : ExitAtBottom e) (p N : Nat)
    (hp : 0 < p) (drift : Cell) :
    ¬ ∀ t, N ≤ t → (actual (t+p)).head.loc = add (actual t).head.loc drift :=
  noHighway e (exitImpliesEscape h) p N hp drift

#print axioms unbounded
#print axioms firstExit
#print axioms bottomExcludesHighway
end Gate

