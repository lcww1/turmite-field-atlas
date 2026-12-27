import Route43
/- The incoming edge at a pose is reflected and traversed backwards.
   A departure from the top into the bottom uses a fixed seam edge.
   A step internal to the top reflects strictly into the bottom.
   We encode a stopped path by returning to its input at an exit. -/
namespace Route43
variable {V : Type}
inductive Seen (g : V → V) (h : V) : V → Prop where
  | start : Seen g h h
  | next (v : V) : Seen g h v → Seen g h (g v)

theorem appendHits {g : V → V} {h t u : V} (a : Hits g u h)
    (b : Hits g t u) : Hits g t h := by
  induction a with
  | done => exact b
  | step x _ ih => exact .step x ih

theorem seenHits {g : V → V} {h t : V} : Seen g h t ↔ Hits g t h := by
  constructor
  · intro u
    induction u with
    | start => exact .done
    | next x _ ih => exact appendHits ih (.step x .done)
  · intro u
    suffices ∀ w, Hits g t w → Seen g h w → Seen g h t from this h u .start
    intro w path
    induction path with
    | done => exact fun s => s
    | step x _ ih => exact fun s => ih (.next x s)

variable (top : V → Bool) (h : V)
def clip (g : V → V) (x : V) := if top (g x) then g x else h

theorem stays (g : V → V) (start : top h = true) {x : V}
    (p : Seen (clip top h g) h x) : top x = true := by
  cases p with
  | start => exact start
  | next v _ =>
    unfold clip
    split
    · assumption
    · exact start

structure Geometry (r g : V → V) : Prop where
  home : top h = true
  fixed : r h = h
  reflect : ∀ v, g (r (g v)) = r v
  seam : ∀ v, top v = true → top (g v) = false → r (g v) = g v
  inside : ∀ v, top v = true → top (g v) = true → top (r (g v)) = false

variable {top h}
theorem fold {r g : V → V} (geom : Geometry top h r g) {t : V}
    (target : top t = true) : Hits g t h ↔ Hits (clip top h g) t h := by
  rw [← seenHits, ← seenHits]
  let U := Seen (clip top h g) h
  let Inv := fun v => U v ∨ ∃ w, U w ∧ (v = r w ∨ (v = g w ∧ top v = false))
  have forward : ∀ v, U v → Inv (g v) := by
    intro v hv
    cases a : top (g v) with
    | true =>
      have k := Seen.next v hv
      rw [show clip top h g v = g v by simp [clip,a]] at k
      exact .inl k
    | false => exact .inr ⟨v,hv,.inr ⟨rfl,a⟩⟩
  have backward : ∀ v, U v → Inv (g (r v)) := by
    intro v hv
    cases hv with
    | start => rw [geom.fixed]; exact forward h .start
    | next w hw =>
      cases a : top (g w) with
      | true =>
        rw [show clip top h g w = g w by simp [clip,a],geom.reflect]
        exact .inr ⟨w,hw,.inl rfl⟩
      | false =>
        rw [show clip top h g w = h by simp [clip,a],geom.fixed]
        exact forward h .start
  have inv : ∀ v, Seen g h v → Inv v := by
    intro v hv
    induction hv with
    | start => exact .inl .start
    | next x _ ih =>
      rcases ih with p|⟨w,hw,e|⟨e,z⟩⟩
      · exact forward x p
      · rw [e]; exact backward w hw
      · subst x
        have b := geom.seam w (stays top h g geom.home hw) z
        have q := geom.reflect w
        rw [b] at q
        exact .inr ⟨w,hw,.inl q⟩
  constructor
  · intro p
    rcases inv t p with u|⟨w,hw,e|⟨_,z⟩⟩
    · exact u
    · subst t
      cases hw with
      | start => rw [geom.fixed]; exact .start
      | next v hv =>
        cases a : top (g v) with
        | false =>
          rw [show clip top h g v = h by simp [clip,a],geom.fixed]
          exact .start
        | true =>
          rw [show clip top h g v = g v by simp [clip,a],
              geom.inside v (stays top h g geom.home hv) a] at target
          contradiction
    · rw [z] at target
      contradiction
  · intro p
    clear target
    induction p with
    | start => exact .start
    | next v _ ih =>
      unfold clip
      split
      · exact .next v ih
      · exact .start

theorem seenTransfer {f g : V → V} (start : top h = true)
    (same : ∀ v, top v = true → g v = f v)
    (stay : ∀ v, top v = true → top (f v) = true) (t : V) :
    Seen f h t ↔ Seen g h t := by
  have once {a b : V → V} (eq : ∀ v, top v = true → b v = a v)
      (aTop : ∀ v, top v = true → top (a v) = true)
      (p : Seen a h t) : Seen b h t ∧ top t = true := by
    induction p with
    | start => exact ⟨.start,start⟩
    | next v _ ih =>
      exact ⟨by rw [← eq v ih.2]; exact .next v ih.1, aTop v ih.2⟩
  exact ⟨fun p => (once same stay p).1,
      fun p => (once (fun v hv => (same v hv).symm)
        (fun v hv => by rw [same v hv]; exact stay v hv) p).1⟩

-- A reflected board family may change both halves together. Only the
-- upper successors must match the fixed single-pair selection model.
theorem foldedBudget [DecidableEq V] (F : List V → V → V) (r f mate : V → V)
    (inv : ∀ v, mate (mate v) = v)
    (geom : ∀ S, Geometry top h r (F S))
    (restrict : ∀ S v, top v = true → F S v = fixed f mate S v)
    (t : V) (target : top t = true) (b : Nat) :
    (∃ S : List V, S.length ≤ b ∧ Hits (F S) t h) ↔
    (∃ n, n ≤ b ∧ Walk (clip top h f) mate t h n) := by
  rw [← budget _ _ inv]
  apply exists_congr
  intro S
  rw [fold (geom S) target, ← seenHits, ← seenHits]
  apply and_congr_right
  intro _
  apply seenTransfer (geom S).home
  · intro v hv
    unfold fixed clip
    rw [restrict S v hv]
    unfold fixed
    split <;> rfl
  · intro v _
    unfold clip
    split
    · assumption
    · exact (geom S).home

#print axioms foldedBudget
end Route43
