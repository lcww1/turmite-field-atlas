import DDetourData

/-! Injective families of code lists, uniformly valid above every gap. -/
namespace Diagonal.Choice.Detour

def Pack (n : Nat) (P : Code → Prop) : Prop :=
  ∃ u : Fin n → Code, (∀ i, P (u i)) ∧ ∀ i j, u i = u j → i=j

theorem Pack.map {n : Nat} {P Q : Code → Prop} (p : Pack n P)
    (imp : ∀ c, P c → Q c) : Pack n Q := by
  obtain ⟨u,h,e⟩ := p
  exact ⟨u,fun i => imp _ (h i),e⟩

theorem Pack.merge {n m : Nat} {P Q R : Code → Prop} (p : Pack n P) (q : Pack m Q)
    (imp : ∀ c, P c → R c) (imp' : ∀ c, Q c → R c)
    (apart : ∀ c, P c → Q c → False) : Pack (n+m) R := by
  obtain ⟨u,h,e⟩ := p
  obtain ⟨v,g,f⟩ := q
  let w (i : Fin (n+m)) := if hi : i.val<n then u ⟨i.val,hi⟩ else v ⟨i.val-n,by omega⟩
  refine ⟨w,?_,?_⟩
  · intro i
    unfold w
    split
    · exact imp _ (h _)
    · exact imp' _ (g _)
  · intro i j eq
    unfold w at eq
    split at eq <;> split at eq
    · have h := congrArg Fin.val (e _ _ eq); exact Fin.ext h
    · exact False.elim (apart _ (h _) (eq.symm ▸ g _))
    · exact False.elim (apart _ (h _) (eq ▸ g _))
    · have := congrArg Fin.val (f _ _ eq)
      simp only at this
      omega

theorem Pack.mix {n r : Nat} (hr : 0<r) (P : Fin r → Code → Prop) {Q : Code → Prop}
    (p : ∀ a, Pack n (P a)) (op : Fin r → Code → Code)
    (imp : ∀ a c, P a c → Q (op a c))
    (inj : ∀ a b c d, P a c → P b d → op a c = op b d → a=b ∧ c=d) :
    Pack (r*n) Q := by
  let u a := Classical.choose (p a)
  have h a := Classical.choose_spec (p a)
  let q (i : Fin (r*n)) : Fin n := ⟨i.val/r,peel hr i.isLt⟩
  let b (i : Fin (r*n)) := digit r hr i.val
  refine ⟨fun i => op (b i) (u (b i) (q i)), fun i => imp _ _ ((h _).1 _),?_⟩
  intro i j eq
  have a := inj (b i) (b j) _ _ ((h _).1 _) ((h _).1 _) eq
  have b' := a.1
  have c' : u (b i) (q i) = u (b j) (q j) := a.2
  rw [b'] at c'
  exact Fin.ext (recover b' (congrArg Fin.val ((h _).2 _ _ c')))

def At (f : Policy) (a : List Request) (d n : Nat) (c : Code) :=
  ∀ h x, Marked f h ((atGap h x d).ports a) n c

def Via (f : Policy) (a b : List Request) (d e n : Nat) (c : Code) :=
  ∀ z k rest, At f b (z+e) k rest → At f a (z+d) (n+k) (c++rest)

theorem Via.block {f : Policy} (ext : Extends f) {ls : List Layer} {a b : List Request}
    {d e n l : Nat} {u : Int}
    (ok : OK ls 0 (Frame.adjustPorts ⟨0,0,d⟩ a)
      (Frame.adjustPorts ⟨l,u,u+e⟩ b) n l) : Via f a b d e n (code ls) := by
  intro z k rest t h x
  let F := atGap h x z
  have source : F.plus ⟨0,0,d⟩ = atGap h x (z+d) := by
    simp [F,atGap,Frame.plus]; omega
  have target : F.plus ⟨l,u,u+e⟩ = atGap (l+h) (u+x) (z+e) := by
    simp [F,atGap,Frame.plus]; omega
  have upper : Marked f (0+(ls.length:Int)+F.base)
      (F.ports (Frame.adjustPorts ⟨l,u,u+e⟩ b)) k rest := by
    rw [Frame.shift_ports,target,ok.2.2,Int.zero_add]
    exact t _ _
  have lower := mark_block ext (good h x z) ok.1 upper
  rw [Frame.shift_ports,source,Int.zero_add,ok.2.1] at lower
  exact lower

theorem Via.join {f : Policy} {a b c : List Request} {d e j k n m : Nat} {p q : Code}
    (x : Via f a b d e n p) (y : Via f b c j k m q) (z w : Nat) (eq : z+e=w+j) :
    Via f a c (z+d) (w+k) (n+m) (p++q) := by
  intro i l tail t
  rw [← Nat.add_assoc] at t
  have u := y _ _ _ t
  rw [Nat.add_assoc,←eq,←Nat.add_assoc] at u
  rw [←Nat.add_assoc, Nat.add_assoc n,List.append_assoc]
  exact x _ _ _ u

def Route (f : Policy) (d cost size : Nat) (a b : Fin 2) (w : Code) :=
  w.length=size ∧ Via f (entrance a) (exitPort b) 0 d cost w

def Stock (f : Policy) (d cost size count : Nat) :=
  ∀ a b, Pack count (Route f d cost size a b)

theorem zero_port : ∀ a, Frame.adjustPorts ⟨0,0,0⟩ (entrance a) = entrance a := by decide +kernel

theorem Stock.base {f : Policy} (ext : Extends f) {n l cost : Nat}
    (body : Fin 2 → Fin 2 → Fin n → List Layer) (dx : Fin 2 → Fin 2 → Fin n → Int)
    (ok : ∀ a b i, OK (body a b i) 0 (entrance a)
      (Frame.adjustPorts ⟨l,dx a b i,dx a b i⟩ (exitPort b)) cost l)
    (inj : ∀ a b i j, code (body a b i)=code (body a b j) → i=j) :
    Stock f 0 cost l n := by
  intro a b
  refine ⟨fun i => code (body a b i),?_,inj a b⟩
  intro i
  refine ⟨size_code (ok a b i),Via.block (l:=l) (u:=dx a b i) ext ?_⟩
  simpa [zero_port] using (ok a b i)

theorem Stock.out {f : Policy} (ext : Extends f) {d cost size count : Nat}
    (s : Stock f d cost size count) : Stock f (3+d) (32+cost) (2+size) (2*count) := by
  intro a b
  apply Pack.mix (by decide) (fun i => Route f d cost size i b) (fun i => s i b)
    (fun i c => code (outward a i) ++ c)
  · intro i c t
    refine ⟨by rw [List.length_append,size_code (out_ok _ _),t.1],?_⟩
    have q : Via f (entrance a) (entrance i) 0 3 32 (code (outward a i)) := by
      apply Via.block (u:=0) (l:=2) ext
      simpa [zero_port] using out_ok a i
    exact q.join t.2 0 3 rfl
  · intro i j c e _ _ eq
    have u := List.append_inj eq ((size_code (out_ok _ _)).trans (size_code (out_ok _ _)).symm)
    exact ⟨out_inj _ _ _ u.1,u.2⟩

end Diagonal.Choice.Detour

namespace Diagonal.Choice.Detour

def Tagged (f : Policy) (d cost size count width : Nat) :=
  ∀ a b, Pack count (fun w => Route f d cost size a b w ∧ lastWidth w = width)

theorem Tagged.combine {f : Policy} {d c l m n : Nat}
    (p : Tagged f d c l m 16) (q : Tagged f d c l n 18) : Stock f d c l (m+n) := by
  intro a b
  exact (p a b).merge (q a b) (fun _ t => t.1) (fun _ t => t.1)
    (fun _ t u => by have := t.2.symm.trans u.2; contradiction)

theorem Tagged.forget {f : Policy} {d c l m k : Nat}
    (p : Tagged f d c l m k) : Stock f d c l m := fun a b => (p a b).map (fun _ t => t.1)

theorem Stock.ret {f : Policy} (ext : Extends f) {d g cost size count k j width : Nat}
    (s : Stock f (d+g) cost size count)
    (body : Fin 2 → Fin 2 → List Layer) (u : Int)
    (ok : ∀ i b, OK (body i b) 0 (Frame.adjustPorts ⟨0,0,g⟩ (exitPort i))
      (Frame.adjustPorts ⟨j,u,u⟩ (exitPort b)) k j)
    (inj : ∀ i b l, code (body i b) = code (body l b) → i=l)
    (tag : ∀ i b, (code (body i b)).reverse ≠ [] ∧ lastWidth (code (body i b)) = width) :
    Tagged f d (cost+k) (size+j) (2*count) width := by
  intro a b
  apply Pack.mix (by decide) (fun i => Route f (d+g) cost size a i) (s a)
    (fun i t => t ++ code (body i b))
  · intro i c p
    refine ⟨⟨by rw [List.length_append,p.1,size_code (ok _ _)],?_⟩,?_⟩
    · have q : Via f (exitPort i) (exitPort b) g 0 k (code (body i b)) := by
        apply Via.block (u:=u) (l:=j) ext
        simpa using ok i b
      exact p.2.join q 0 d (by omega)
    · have t := (tag i b).1
      rw [← (tag i b).2]
      unfold lastWidth
      rw [List.reverse_append]
      cases e : (code (body i b)).reverse
      · contradiction
      · rfl
  · intro i l c z h r eq
    have w := List.append_inj eq (h.1.trans r.1.symm)
    exact ⟨inj _ _ _ w.2,w.1⟩

theorem Stock.shorter {f : Policy} (ext : Extends f) {d cost size count : Nat}
    (s : Stock f (d+1) cost size count) : Tagged f d (cost+32) (size+2) (2*count) 16 :=
  s.ret ext inward 0 back_ok inward_inj inward_last

theorem Stock.longer {f : Policy} (ext : Extends f) {d cost size count : Nat}
    (s : Stock f (d+5) cost size count) : Tagged f d (cost+96) (size+6) (2*count) 18 :=
  s.ret ext (fun a b => detour a b 0) 2 detour_ok detour_inj detour_last

end Diagonal.Choice.Detour

