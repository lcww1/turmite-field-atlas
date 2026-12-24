import CentreLoop
/- Clock from blank. The incoming north label at (44,0) never toggles.
   An incoming label at any actual non-home read is the initial home label
   of its trip, even when another heading of the same cell has been used. -/
namespace CentreTime
open West Flow Paint Axis Passage CentreLoop
variable {a b : Board} {p : Pose} {l : List Pose} {t : Nat}

def north : Pose := (44,0,0)
def south : Pose := (44,0,2)
def timed (a : Board) (t : Nat) := Reach a H ∧ t%4=0 ∧
    ∃ i, linked a i i ∧ i north=true ∧ (i H=true ↔ t%8=0)

theorem unused (r : Reach a H) (tr : Trip a b p l) : north∉l := by
  induction tr with
  | beginTrip => simp
  | @next b p l tr _ ih =>
    have ne : north ≠ p := by
      intro h
      have := northAt (Earlier.realAt r tr) (x:=44) h.symm
      omega
    simp [ne,ih]

theorem arrive (h : timed a t) (tr : Trip a b p l) (ne : p ≠ H) :
    ∃ j, linked b j (pendingOut j p) ∧ j north=true ∧ (j p=true ↔ t%8=0) := by
  obtain ⟨r,_,i,link,n,v⟩ := h
  obtain ⟨j,hj,diff⟩ := TripClock.labels r link tr
  have e := track link tr
  refine ⟨j,hj,?_,?_⟩
  · rw [diff,ite_eq_right (unused r tr),n]
  · rw [diff,ite_eq_right (e.fresh.resolve_right ne),e.colour,v]

theorem clearHome (i : Label) : pendingOut i H = i := by
  funext z;by_cases e : z=H <;> simp [pendingOut,Paint.flip,e]

theorem renew (h : timed a t) (path : Trip a b H l) : timed b (t+l.length) := by
  by_cases empty : l=[]
  · have eq : b=a := by
      have id {z : Pose} {c : Board} (u : Trip a c z []) : c=a := by cases u;rfl
      exact id (empty ▸ path)
    simp [eq,empty,h]
  obtain ⟨r,ht,i,link,n,v⟩ := h
  obtain ⟨j,hj,diff⟩ := TripClock.labels r link path
  have d := TripClock.period r path empty
  rw [clearHome j] at hj
  refine ⟨Earlier.realAt r path,by omega,j,hj,?_,?_⟩
  · rw [diff,ite_eq_right (unused r path),n]
  · rw [diff,ite_eq_left (TripClock.firstHome path empty)]
    cases eq : i H <;> simp [eq] at v ⊢ <;> omega

def blank : State := (fun _ _ => 0,H)
theorem zero : timed blank.1 0 := by
  have h := Paint.start
  rw [clearHome] at h
  exact ⟨.origin,by decide,paint,h,rfl,by decide⟩

theorem splitTrip (n : Nat) :
    ∃ d s, ∃ xs : List Pose, timed d s ∧ s+xs.length=n ∧ Trip d (walk blank n).1 (walk blank n).2 xs := by
  induction n with
  | zero => exact ⟨_,0,[],zero,rfl,.beginTrip⟩
  | succ n ih =>
    obtain ⟨d,s,xs,h,eq,tr⟩ := ih
    rw [walk]
    generalize walk blank n = z at tr ⊢
    rcases z with ⟨b,p⟩
    change Trip d b p xs at tr
    by_cases e : p=H
    · subst p
      exact ⟨b,s+xs.length,[H],renew h tr,by simp [eq],.next .beginTrip (.inr rfl)⟩
    · exact ⟨d,s,p::xs,h,by simp;omega,.next tr (.inl e)⟩

theorem home (eq : walk blank t = (a,H)) : timed a t := by
  obtain ⟨d,s,xs,h,e,tr⟩ := splitTrip t
  rw [eq] at tr
  rw [← e]
  exact renew h tr

theorem secondPhase (h : timed a t) (tr : Trip a b p l)
    (x : p.1=44) (y : p.2.1=0) (u : b 44 0=1) : t%8=0 := by
  have r := Earlier.realAt h.1 tr
  have pos := Centre.heading r x y
  subst p
  obtain ⟨j,hj,n,now⟩ := arrive h tr (by decide)
  have sameN := (hj.2.1 (44,0,2) north (colours r).1 (by simp [legal,north])
    (by simp [same,north]) (by decide)).mpr (by simp [val,u])
  exact now.mp (sameN.trans n)

theorem second (h : timed a t) (tr : Trip a b p l)
    (x : p.1=44) (y : p.2.1=0) (u : b 44 0=1) (v : b 44 (-1)=1)
    (c : b 45 0=0) (d : b 45 (-1)=0) :
    t%8=0 ∧ play b p 4 = ([((44,0,2),1),((45,0,1),0),((45,-1,2),0),((44,-1,3),1)],(44,-2,2)) :=
  ⟨secondPhase h tr x y u,Centre.second (Earlier.realAt h.1 tr) x y u v c d⟩

#print axioms home
#print axioms second
end CentreTime
