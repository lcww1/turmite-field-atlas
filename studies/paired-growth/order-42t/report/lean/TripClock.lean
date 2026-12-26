import UpperLoop
/- Each completed trip takes 4 mod 8 moves. The untouched positions
   on an isolated circuit keep their incoming labels on every trip. -/
namespace TripClock
open West Flow Paint Axis UpperLoop
variable {a b : Board} {p q : Pose} {i : Label} {l : List Pose} {n t : Nat}

def phase (p : Pose) := (2*p.2.1 + (p.2.2:Int)%2)%4

theorem one (h : legal p) (c : Nat) : phase (nextPose p c) = (phase p+1)%4 := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases hd with rfl|rfl|rfl|rfl <;> by_cases e : 1 ≤ c ∧ c ≤ 4 <;>
    simp [nextPose,phase,e] <;> omega

theorem clock (a : Board) (n : Nat) : phase (orbit a n) = (n:Int)%4 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [orbit,F,one (admissible a n),ih]
    omega

theorem period (r : Reach a H) (path : Trip a b H l) (ne : l≠[]) :
    l.length%8=4 := by
  obtain ⟨pos,first,_⟩ := geometry r path
  have after := clock a l.length
  rw [pos,show phase H=0 by rfl] at after
  have len : 0<l.length := List.length_pos_iff.mpr ne
  let half := l.length/2
  have m := reflect (atHomeSymmetric r) pos half (by unfold half;omega)
  rw [show l.length-half=half by unfold half;omega] at m
  have not0 := first half (by unfold half;omega) (by unfold half;omega)
  have bound := admissible a half
  have c := clock a half
  have from0 : orbit a half ≠ ((orbit a half).1,0,0) := by
    intro e
    obtain ⟨b',xs,u,_⟩ := HomeAccess.build (n:=half) r
      (fun j lo hi => first j lo (by unfold half at hi;omega))
    have go {d : Board} {z : Pose} {ys} (tr : Trip a d z ys) : Reach d z := by
      induction tr with
      | beginTrip => exact r
      | next _ _ parent => exact .step parent
    have at0 := northAt (go u) e
    rw [at0] at e
    exact not0 e
  have down : phase (orbit a half)=2 := by
    generalize orbit a half = z at m bound from0 ⊢
    rcases z with ⟨x,y,d⟩
    simp only [legal] at bound
    have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
    rcases hd with rfl|rfl|rfl|rfl <;> simp [rev,phase] at m from0 ⊢ <;> omega
  unfold half at c down
  omega

theorem labels (r : Reach a H) (start : linked a i i) (path : Trip a b p l) :
    ∃ j, linked b j (pendingOut j p) ∧
      ∀ q, j q = if q ∈ l then !(i q) else i q := by
  induction path with
  | beginTrip =>
    have same0 : pendingOut i H=i := by
      funext z;by_cases e : z=H <;> simp [pendingOut,Paint.flip,e]
    exact ⟨i,by rwa [same0],by simp⟩
  | @next b p l tr u ih =>
    obtain ⟨j,h,agree⟩ := ih
    have nd := simpleTrip r (Trip.next tr u)
    have fresh := (List.nodup_cons.mp nd).1
    refine ⟨Paint.flip j p,?_,?_⟩
    · rw [moved]
      exact relink (track start tr).current h
    · intro q;by_cases e : q=p <;> simp [Paint.flip,e,agree,fresh]

def aligned (a : Board) (t : Nat) := t%4=0 ∧
  ∃ i, linked a i i ∧ ∀ q∈circuit, (i H = i q ↔ t%8=4)

def avoided (l : List Pose) := ∀ q∈circuit, q∉l

theorem firstHome (path : Trip a b p l) (ne : l≠[]) : H∈l := by
  induction path with
  | beginTrip => contradiction
  | @next b p l tr _ ih =>
    by_cases e : l=[]
    · subst l;cases tr;exact List.mem_cons_self ..
    · exact List.mem_cons_of_mem _ (ih e)

theorem preserve (r : Reach a H) (h : aligned a t)
    (path : Trip a b H l) (ne : l≠[]) (avoid : avoided l) :
    aligned b (t+l.length) := by
  obtain ⟨ht,i,link,eq⟩ := h
  obtain ⟨j,hj,diff⟩ := labels r link path
  have fix : pendingOut j H=j := by
    funext z;by_cases e : z=H <;> simp [pendingOut,Paint.flip,e]
  rw [fix] at hj
  have n := period r path ne
  refine ⟨by omega,j,hj,?_⟩
  intro q mem
  rw [diff H,ite_eq_left (firstHome path ne),diff q,ite_eq_right (avoid _ mem)]
  have e := eq q mem
  cases h0 : i H <;> cases hq : i q <;> simp [h0,hq] at e ⊢ <;> omega

theorem phaseOfCut (r : Reach a H) (h : aligned a t)
    (path : Trip a b p l) (avoid : avoided l)
    (g : Guard b p) (cut : ¬intact (update b p)) : t%8=0 := by
  obtain ⟨ht,i,link,eq⟩ := h
  obtain ⟨j,hj,diff⟩ := labels r link path
  obtain ⟨mem,digit⟩ := first g cut
  have other : ∀ u∈ports, u≠H ∧ ∃ v∈circuit, same u v ∧ u≠v ∧ legal v := by
    simp only [same,legal];decide +kernel
  obtain ⟨ne,q,atq,pair,opp,leg⟩ := other p mem
  have tr := track link path
  have neq := hj.2.1 p q tr.current leg pair opp
  rw [diff p,ite_eq_right (tr.fresh.resolve_right ne),diff q,ite_eq_right (avoid q atq),
    tr.colour,eq q atq,digit] at neq
  omega
#print axioms period
#print axioms preserve
#print axioms phaseOfCut

/-- The preparation trip itself fixes the label alignment, with no
    need to assign a label to a disconnected loop by hand. -/
def anchor : Pose := (42,4,0)
def seq0 : Nat → Pose
  | 0 => anchor
  | n+1 => nextPose (seq0 n) (want (seq0 n))
def steps : List Nat := List.range 16
theorem listed : (∀ z∈circuit, ∃ k∈steps, seq0 k=z) ∧
    (∀ k∈steps, seq0 k ∈ circuit ∧ legal (seq0 k)) := by
  simp only [legal]
  decide +kernel

theorem alignment (r : Reach a H) (path : Trip a b H l) (touch : anchor∈l)
    (shape : intact b) (time : t%8=4) : aligned b t := by
  obtain ⟨i,li⟩ := atHome r
  obtain ⟨j,hj,diff⟩ := labels r li path
  have fix : pendingOut j H=j := by
    funext z;by_cases e : z=H <;> simp [pendingOut,Paint.flip,e]
  rw [fix] at hj
  have ne : l≠[] := by intro eq;rw [eq] at touch;contradiction
  have root : j H=j anchor := by
    rw [diff H,ite_eq_left (firstHome path ne),diff anchor,ite_eq_left touch,
        ((track li path).earlier _ touch).2]
  refine ⟨by omega,j,hj,?_⟩
  intro q mem
  obtain ⟨k,in0,rfl⟩ := listed.1 q mem
  refine iff_of_true ?_ time
  clear mem
  induction k with
  | zero => exact root
  | succ k ih =>
    have prev : k∈steps := by simp [steps] at in0 ⊢;omega
    obtain ⟨member,leg⟩ := listed.2 k prev
    have eq := hj.1 (seq0 k) leg
    rw [F,keep _ (shape _ member)] at eq
    exact (ih prev).trans eq

/-- No assumption about future waiting time. At a first cut the
    previous trips supply alignment and the current prefix avoids the
    protected headings. -/
theorem firstClock (r : Reach a H) (h : aligned a t)
    (path : Trip a b p l) (avoid : avoided l)
    (g : Guard b p) (cut : ¬intact (update b p)) :
    p∈ports ∧ val b p=0 ∧ t%8=0 :=
  ⟨(first g cut).1,(first g cut).2,phaseOfCut r h path avoid g cut⟩
#print axioms alignment
#print axioms firstClock
end TripClock
