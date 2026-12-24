import FirstCentreCut
/- A general bound in completed trips for any certified potential.
   Ranks are local to the chosen starting home. The hypotheses record
   the projection of a physical history up to the first protected switch. -/
namespace ArrivalTime
open West Flow Paint

structure Model where
  board : Nat → Board
  used : Nat → Pose → Bool
  other : Pose → Pose
  writes : Nat → Pose → Nat
  d : Pose → Nat
  root : d H=0
  start : ∀ p, writes 0 p=0
  -- Each of the two incoming headings occurs at most once in a trip.
  increment : ∀ t p, writes (t+1) p = writes t p +
      (if used t p then 1 else 0) + (if used t (other p) then 1 else 0)
  -- The used upper prefix is reached in order from home, using frozen turns.
  route : ∀ t (P : Pose → Prop), P H →
    (∀ p, used t p=true → P p → used t (F (board t) p)=true → P (F (board t) p)) →
    ∀ p, used t p=true → P p
  -- Each uphill step is a change from the initial turn. Its far end has
  -- the potential of the opposite heading. Reversing the turn requires at
  -- least the potential difference in writes at this cell.
  hill : ∀ t p, used t p=true → used t (F (board t) p)=true →
      d p < d (F (board t) p) →
      d (F (board t) p) ≤ d (other p) ∧
      d (F (board t) p) ≤ d p + writes t p

variable (m : Model)

theorem atMost {p : Pose} {n : Nat}
    (prior : ∀ i<n, ∀ z, m.used i z=true → m.d z≤i)
    (away : ∀ i<n, m.used i (m.other p)=false) :
    m.writes n p ≤ n - m.d p := by
  induction n with
  | zero => rw [m.start];omega
  | succ n ih =>
    have old := ih (fun i hi => prior i (by omega)) (fun i hi => away i (by omega))
    rw [m.increment,away n (by omega)]
    cases here : m.used n p
    · simp;omega
    · have := prior n (by omega) _ here
      simp;omega

theorem earliest (t : Nat) : ∀ p, m.used t p=true → m.d p≤t := by
  induction t using Nat.strongRecOn with
  | ind t prior =>
    apply m.route t (fun p => m.d p≤t) (by rw [m.root];omega)
    intro p used bound next
    by_cases e : m.d (F (m.board t) p)≤t
    · exact e
    obtain ⟨higher,cost⟩ := m.hill t p used next (by omega)
    have away (i : Nat) (lt : i<t) : m.used i (m.other p)=false := by
      cases h : m.used i (m.other p)
      · rfl
      · have := prior i lt _ h
        omega
    have num := atMost m prior away
    omega

theorem firstSwitch {p : Pose} {t needed : Nat} (contact : m.used t p=true)
    (away : ∀ i<t, m.used i (m.other p)=false)
    (required : needed ≤ m.writes t p+1) : m.d p + needed ≤ t+1 := by
  have := earliest m t _ contact
  have := atMost m (fun i _ => earliest m i) away
  omega
#print axioms earliest
#print axioms firstSwitch
end ArrivalTime
