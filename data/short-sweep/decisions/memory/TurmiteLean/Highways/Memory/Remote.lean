import TurmiteLean.Highways.Memory.Criterion

/-!
# Long returns cannot remain in a fixed region

A fixed finite exceptional region can be kept explicitly on the tape
of the predictor. Repeatedly returning to an identical pose, with that
region and a read window in the same states, would give zero drift.
-/

namespace TurmiteLean.Highways.Memory

variable {w : Word} {s : State} {D N a b : Nat} {cs : List Cell}

def ShortAway (w : Word) (s : State) (D N : Nat) (cs : List Cell) : Prop :=
  ∀ t, N ≤ t → LongRead w s D t → pos w s t ∈ cs

def Patch (w : Word) (s : State) (cs : List Cell) (a b : Nat) : Prop :=
  ∀ z ∈ cs, ink w s b z = ink w s a z

private theorem patch_codes (hv : Valid w s) (cs : List Cell) :
    ∃ f : Nat → Fin (w.turns.length ^ cs.length), ∀ a b, f a = f b → Patch w s cs a b := by
  induction cs with
  | nil => exact ⟨fun _ => ⟨0,by simp⟩,fun _ _ _ _ h => False.elim (List.not_mem_nil h)⟩
  | cons c cs ih =>
    obtain ⟨g,hg⟩ := ih
    rw [List.length_cons,Nat.pow_succ]
    let f := finProduct (w.turns.length ^ cs.length) w.turns.length
    let r (t : Nat) : Fin w.turns.length := ⟨ink w s t c,valid_walk hv t c⟩
    refine ⟨fun t => f.toFun (g t,r t),?_⟩
    intro a b h z hz
    have he : (g a,r a) = (g b,r b) := by
      simpa only [f.left_inv] using congrArg f.invFun h
    rcases List.mem_cons.mp hz with eq|hn
    · subst z; exact congrArg (fun j => j.2.val) he.symm
    · exact hg a b (congrArg Prod.fst he) z hn

private theorem fixed_pos {k : Nat} (h : Aligned w s a b k (0,0)) :
    pos w s (b+k) = pos w s (a+k) := by
  simpa [shift] using h.1

private theorem cannot_repeat (hw : Mixed w) (hv : Valid w s) (h : ShortAway w s D N cs)
    (ha : N ≤ a) (hab : a < b) (hp : pos w s b = pos w s a)
    (hd : dir w s b = dir w s a) (hr : ∀ i, i < D → old w s (b+i) = old w s (a+i))
    (hc : Patch w s cs a b) : False := by
  have follow : ∀ k, Aligned w s a b k (0,0) ∧ Patch w s cs (a+k) (b+k) := by
    intro k
    induction k with
    | zero =>
      refine ⟨⟨?_,hd,fun i hi => False.elim (by omega)⟩,hc⟩
      simpa [shift] using hp
    | succ k ih =>
      obtain ⟨align,patch⟩ := ih
      have eq := fixed_pos align
      have read : old w s (b+k) = old w s (a+k) := by
        by_cases early : k < D
        · exact hr k early
        by_cases mem : pos w s (a+k) ∈ cs
        · change ink w s (b+k) (pos w s (b+k)) = ink w s (a+k) (pos w s (a+k))
          rw [eq]; exact patch _ mem
        · refine aligned_read (Nat.le_of_not_lt early) (fun hl => mem (h _ (by omega) hl)) ?_ align
          intro hl
          exact mem (eq ▸ h (b+k) (by omega) hl)
      refine ⟨advance align read,fun z hz => ?_⟩
      rw [← Nat.add_assoc,← Nat.add_assoc,next_ink,next_ink w s (a+k),eq,read,patch z hz]
  have tr : Translates w s a (b-a) (0,0) := by
    intro t ht
    obtain ⟨i,rfl⟩ := Nat.exists_eq_add_of_le ht
    rw [show a+i+(b-a) = b+i by omega]
    exact (follow i).1.1
  exact nonzero_shift hw hv (by omega) tr rfl

private theorem no_recurrent_site (hw : Mixed w) (hv : Valid w s)
    (h : ShortAway w s D N cs) (z : Cell) : ¬ Recurrent w s z := by
  intro hz
  obtain ⟨f,hf⟩ := window_codes hv D
  obtain ⟨g,hg⟩ := patch_codes hv cs
  let first (n : Nat) := Classical.choose (hz n)
  have spec (n : Nat) : n ≤ first n ∧ pos w s (first n) = z := Classical.choose_spec (hz n)
  let visit (n : Nat) := Nat.rec (motive := fun _ => Nat) (first N)
    (fun _ t => first (t+1)) n
  have succ (i : Nat) : visit i < visit (i+1) := (spec (visit i + 1)).1
  have info (i : Nat) : N ≤ visit i ∧ pos w s (visit i) = z := by
    induction i with
    | zero => exact spec N
    | succ i ih =>
      exact ⟨Nat.le_trans ih.1 (Nat.le_of_lt (succ i)),(spec (visit i+1)).2⟩
  have inc (i j : Nat) (hij : i < j) : visit i < visit j := by
    induction j with
    | zero => omega
    | succ j ih =>
      by_cases eq : i = j
      · subst j; exact succ i
      · exact Nat.lt_trans (ih (by omega)) (succ j)
  let e := finProduct (4 * w.turns.length ^ D) (w.turns.length ^ cs.length)
  obtain ⟨i,j,lt,eq⟩ := finite_sequence_repeats ⟨List.finRange _,List.mem_finRange⟩
    (fun k => e.toFun (f (visit k),g (visit k)))
  have he : (f (visit i),g (visit i)) = (f (visit j),g (visit j)) := by
    simpa only [e.left_inv] using congrArg e.invFun eq
  obtain ⟨hd,hr⟩ := hf _ _ (congrArg Prod.fst he.symm)
  exact cannot_repeat hw hv h (info i).1 (inc i j lt) ((info j).2.trans (info i).2.symm)
    hd hr (hg _ _ (congrArg Prod.snd he))

/-- Ignoring any fixed finite region leaves the same eventual criterion. -/
theorem highway_of_short_away (hw : Mixed w) (hv : Valid w s)
    (h : ShortAway w s D N cs) : Highway w s := by
  have exclude : ∀ zs : List Cell, ∃ n, ∀ t, n ≤ t → pos w s t ∉ zs := by
    intro zs
    induction zs with
    | nil => exact ⟨0,fun _ _ => List.not_mem_nil⟩
    | cons c zs ih =>
      obtain ⟨m,hm⟩ := ih
      obtain ⟨k,hk⟩ := Classical.not_forall.mp (no_recurrent_site hw hv h c)
      refine ⟨max m k,fun t ht hc => ?_⟩
      rcases List.mem_cons.mp hc with he|he
      · exact hk ⟨t,by omega,he⟩
      · exact hm t (by omega) he
  obtain ⟨m,hm⟩ := exclude cs
  exact Highway.of_memory hw hv ⟨D,max N m,fun t ht hl => hm t (by omega) (h t (by omega) hl)⟩

/-- One mark born after a prescribed cutoff survives unread for more than D
moves. Its birth and consumption occur at the same site outside the specified
region. The colour just written is the nonzero old colour at consumption. -/
def Remote (w : Word) (s : State) (D N : Nat) (cs : List Cell) : Prop :=
  ∃ a b : Nat, N ≤ a ∧ a+D < b ∧ pos w s b ∉ cs ∧ pos w s a = pos w s b ∧
    old w s b ≠ 0 ∧ (old w s a+1) % w.turns.length = old w s b ∧
    ∀ j, a < j → j < b → pos w s j ≠ pos w s b

theorem remote_feedback (hw : Mixed w) (hv : Valid w s) (paint : Painted s)
    (nh : ¬ Highway w s) (D N : Nat) (cs : List Cell) : Remote w s D N cs := by
  obtain ⟨zs,hzs⟩ := painted_walk w paint N
  have now : ∃ t, N ≤ t ∧ LongRead w s D t ∧ pos w s t ∉ cs ++ zs := by
    apply Classical.byContradiction
    intro hx
    apply nh
    apply highway_of_short_away hw hv (D := D) (N := N) (cs := cs ++ zs)
    intro t ht hl
    exact Classical.byContradiction (fun he => hx ⟨t,ht,hl,he⟩)
  obtain ⟨b,hb,hl,hout⟩ := now
  simp only [List.mem_append,not_or] at hout
  have hit : ∃ j, N ≤ j ∧ j < b ∧ pos w s j = pos w s b := by
    apply Classical.byContradiction
    intro h
    apply hl.1
    change ink w s b (pos w s b) = 0
    rw [untouched hb (fun t ht hu he => h ⟨t,ht,hu,he⟩)]
    exact hzs _ hout.2
  obtain ⟨k,hk,he,here⟩ := hit
  obtain ⟨d,⟨a,hd,ha,lt,eq⟩,least⟩ := exists_least_nat (fun d => ∃ a, b-a = d ∧
    N ≤ a ∧ a < b ∧ pos w s a = pos w s b) ⟨b-k,k,rfl,hk,he,here⟩
  have gap : ∀ j, a < j → j < b → pos w s j ≠ pos w s b := by
    intro j hj hlt hjb
    exact least (b-j) (by omega) ⟨j,rfl,by omega,hlt,hjb⟩
  refine ⟨a,b,ha,Nat.lt_of_not_le (fun h => hl.2 a lt h eq),hout.1,eq,hl.1,?_,gap⟩
  change _ = ink w s b (pos w s b)
  rw [untouched (show a+1 ≤ b by omega) (fun j hj => gap j hj),next_ink,ite_eq_left eq.symm]

theorem nonhighway_iff_remote (hw : Mixed w) (hv : Valid w s) (paint : Painted s) :
    ¬ Highway w s ↔ ∀ D N cs, Remote w s D N cs := by
  refine ⟨remote_feedback hw hv paint,?_⟩
  intro all h
  obtain ⟨d,n,short⟩ := h.memory paint
  obtain ⟨a,b,ha,hb,_,_,ne,_,gap⟩ := all d n []
  exact short b (by omega) ⟨ne,fun j hj he => gap j (by omega) hj⟩

end TurmiteLean.Highways.Memory
