import Trajectory
/-!
# Three finite regions of a 336-turn trace

Height h = x+y is constant under the displacement. The low part occupies
h ≤ 5. The middle occupies 6…9. The high part has been shifted south four
units for use directly above the low part. The eight upward excursions
have the same entry and exit poses at both boundaries, up to that shift.
-/
namespace Strip
open Dir

def opening : Policy := fun i => i == 2 || i == 4 || i == 5 || i == 7
def Extends (f : Policy) := ∀ i < 9, f i = opening i

def rowCheck (r : Row) : Bool :=
  r.all fun a => decide (before a.1 r + (script a.1 r).length ≤ 9) &&
    accepts opening (before a.1 r) (script a.1 r)

def check (s : Trace) (lo hi : Int) : Bool :=
  (s.map fun e => e.1.h).eraseDups.all fun h =>
    decide (lo ≤ h ∧ h ≤ hi) && rowCheck (line h s)

theorem transfer_policy {f : Policy} (ext : Extends f) (xs : List Bool)
    (i : Nat) (h : i+xs.length ≤ 9) : accepts f i xs = accepts opening i xs := by
  induction xs generalizing i with
  | nil => rfl
  | cons x xs ih =>
    rw [List.length_cons] at h
    rw [accepts, accepts, ext i (by omega), ih _ (by omega)]

theorem row_sound {f : Policy} (ext : Extends f) (r : Row) (h : rowCheck r = true) :
    readOK f r := by
  intro x
  by_cases ne : script x r = []
  · rw [ne]; rfl
  have ex : ∃ a ∈ r, a.1 = x := by
    apply Classical.byContradiction
    intro bad
    simp only [not_exists,not_and] at bad
    apply ne
    simp [script,List.filter_eq_nil_iff]
    intro y; exact ⟨bad (y,false),bad (y,true)⟩
  obtain ⟨a,ha,hx⟩ := ex
  have test := List.all_eq_true.mp h a ha
  rw [hx] at test
  simp only [Bool.and_eq_true,decide_eq_true_eq] at test
  rw [transfer_policy ext _ _ test.1]
  exact test.2

theorem finite_check {s : Trace} {lo hi : Int} (ok : check s lo hi = true)
    (h : Int) (nonempty : line h s ≠ []) :
    lo ≤ h ∧ h ≤ hi ∧ rowCheck (line h s) = true := by
  have mem : h ∈ s.map (fun e => e.1.h) := by
    clear ok
    induction s with
    | nil => exact False.elim (nonempty rfl)
    | cons e s ih =>
      by_cases ha : e.1.h=h
      · simp [ha]
      · have he : line h (e::s) = line h s := by simp [line,ha]
        rw [he] at nonempty
        exact List.mem_cons_of_mem _ (ih nonempty)
  have hh := List.all_eq_true.mp ok h (List.mem_eraseDups.mpr mem)
  simp only [Bool.and_eq_true,decide_eq_true_eq] at hh
  exact ⟨hh.1.1,hh.1.2,hh.2⟩

theorem checked {f : Policy} {s : Trace} {lo hi : Int} (ok : check s lo hi = true)
    (ext : Extends f) : compatible f s := by
  intro h
  by_cases he : line h s = []
  · rw [he]; intro; rfl
  exact row_sound ext _ (finite_check ok h he).2.2

theorem empty_line {s : Trace} {lo hi : Int} (ok : check s lo hi = true)
    (h : Int) (h' : h<lo ∨ h>hi) : line h s = [] := by
  by_cases he : line h s = []
  · exact he
  · have := finite_check ok h he
    omega

@[simp] theorem line_up (h : Int) (s : Trace) :
    line h (shift s 4 0) = line (h-4) s := by
  rw [line_shift]; simp

def bottom0 : Trace := [
  (⟨0,0,N⟩, false), (⟨-1,-1,W⟩, true), (⟨0,-1,N⟩, false), (⟨-1,-2,W⟩, true),
  (⟨0,-2,N⟩, true), (⟨1,-1,E⟩, false), (⟨2,-1,N⟩, false), (⟨1,-2,W⟩, false),
  (⟨0,-2,S⟩, false), (⟨1,-1,E⟩, true), (⟨0,-1,S⟩, true), (⟨-1,-2,W⟩, false),
  (⟨-2,-2,S⟩, false), (⟨-1,-1,E⟩, false), (⟨0,-1,N⟩, true), (⟨1,0,E⟩, false),
  (⟨2,0,N⟩, true), (⟨3,1,E⟩, false), (⟨4,1,N⟩, false), (⟨3,0,W⟩, false),
  (⟨2,0,S⟩, false), (⟨3,1,E⟩, true), (⟨2,1,S⟩, true), (⟨1,0,W⟩, true),
  (⟨2,0,N⟩, true), (⟨3,1,E⟩, true), (⟨2,1,S⟩, false), (⟨3,2,E⟩, false),
  (⟨4,2,N⟩, true), (⟨5,3,E⟩, false)]
def middle0 : Trace := [
  (⟨6,3,N⟩, false)]
def bottom1 : Trace := [
  (⟨5,2,W⟩, true)]
def middle1 : Trace := [
  (⟨6,2,N⟩, true), (⟨7,3,E⟩, true), (⟨6,3,S⟩, true)]
def bottom2 : Trace := [
  (⟨5,2,W⟩, true)]
def middle2 : Trace := [
  (⟨6,2,N⟩, true), (⟨7,3,E⟩, false), (⟨8,3,N⟩, true), (⟨9,4,E⟩, true),
  (⟨8,4,S⟩, true), (⟨7,3,W⟩, true), (⟨8,3,N⟩, false), (⟨7,2,W⟩, true),
  (⟨8,2,N⟩, true), (⟨9,3,E⟩, false)]
def tip0 : Trace := [
  (⟨6,3,N⟩, false)]
def middle3 : Trace := [
  (⟨9,2,W⟩, true)]
def tip1 : Trace := [
  (⟨6,2,N⟩, true), (⟨7,3,E⟩, true), (⟨6,3,S⟩, true)]
def middle4 : Trace := [
  (⟨9,2,W⟩, true)]
def tip2 : Trace := [
  (⟨6,2,N⟩, true), (⟨7,3,E⟩, false), (⟨8,3,N⟩, true), (⟨9,4,E⟩, true),
  (⟨8,4,S⟩, false), (⟨9,5,E⟩, false), (⟨10,5,N⟩, true), (⟨11,6,E⟩, false),
  (⟨12,6,N⟩, false), (⟨11,5,W⟩, true), (⟨12,5,N⟩, true), (⟨13,6,E⟩, true),
  (⟨12,6,S⟩, true), (⟨11,5,W⟩, true), (⟨12,5,N⟩, false), (⟨11,4,W⟩, true),
  (⟨12,4,N⟩, false), (⟨11,3,W⟩, false), (⟨10,3,S⟩, false), (⟨11,4,E⟩, false),
  (⟨12,4,N⟩, false), (⟨11,3,W⟩, false), (⟨10,3,S⟩, true), (⟨9,2,W⟩, false),
  (⟨8,2,S⟩, false), (⟨9,3,E⟩, false), (⟨10,3,N⟩, false), (⟨9,2,W⟩, true),
  (⟨10,2,N⟩, false), (⟨9,1,W⟩, false), (⟨8,1,S⟩, true), (⟨7,0,W⟩, true),
  (⟨8,0,N⟩, false), (⟨7,-1,W⟩, false), (⟨6,-1,S⟩, false), (⟨7,0,E⟩, false),
  (⟨8,0,N⟩, false), (⟨7,-1,W⟩, false), (⟨6,-1,S⟩, false), (⟨7,0,E⟩, true),
  (⟨6,0,S⟩, true)]
def middle5 : Trace := [
  (⟨9,-1,W⟩, false), (⟨8,-1,S⟩, false), (⟨9,0,E⟩, true), (⟨8,0,S⟩, true),
  (⟨7,-1,W⟩, false), (⟨6,-1,S⟩, false), (⟨7,0,E⟩, true), (⟨6,0,S⟩, true)]
def bottom3 : Trace := [
  (⟨5,-1,W⟩, false), (⟨4,-1,S⟩, false), (⟨5,0,E⟩, true), (⟨4,0,S⟩, true),
  (⟨3,-1,W⟩, false), (⟨2,-1,S⟩, false), (⟨3,0,E⟩, true), (⟨2,0,S⟩, true),
  (⟨1,-1,W⟩, false), (⟨0,-1,S⟩, false), (⟨1,0,E⟩, true), (⟨0,0,S⟩, true),
  (⟨-1,-1,W⟩, true), (⟨0,-1,N⟩, true), (⟨1,0,E⟩, false), (⟨2,0,N⟩, false),
  (⟨1,-1,W⟩, true), (⟨2,-1,N⟩, true), (⟨3,0,E⟩, false), (⟨4,0,N⟩, false),
  (⟨3,-1,W⟩, false), (⟨2,-1,S⟩, false), (⟨3,0,E⟩, true), (⟨2,0,S⟩, true),
  (⟨1,-1,W⟩, true), (⟨2,-1,N⟩, true), (⟨3,0,E⟩, true), (⟨2,0,S⟩, false),
  (⟨3,1,E⟩, false), (⟨4,1,N⟩, true), (⟨5,2,E⟩, false)]
def middle6 : Trace := [
  (⟨6,2,N⟩, false)]
def bottom4 : Trace := [
  (⟨5,1,W⟩, true)]
def middle7 : Trace := [
  (⟨6,1,N⟩, true), (⟨7,2,E⟩, true), (⟨6,2,S⟩, true)]
def bottom5 : Trace := [
  (⟨5,1,W⟩, true)]
def middle8 : Trace := [
  (⟨6,1,N⟩, true), (⟨7,2,E⟩, false), (⟨8,2,N⟩, true), (⟨9,3,E⟩, true),
  (⟨8,3,S⟩, true), (⟨7,2,W⟩, true), (⟨8,2,N⟩, false), (⟨7,1,W⟩, true),
  (⟨8,1,N⟩, true), (⟨9,2,E⟩, false)]
def tip3 : Trace := [
  (⟨6,2,N⟩, false)]
def middle9 : Trace := [
  (⟨9,1,W⟩, true)]
def tip4 : Trace := [
  (⟨6,1,N⟩, true), (⟨7,2,E⟩, true), (⟨6,2,S⟩, true)]
def middle10 : Trace := [
  (⟨9,1,W⟩, true)]
def tip5 : Trace := [
  (⟨6,1,N⟩, true), (⟨7,2,E⟩, false), (⟨8,2,N⟩, true), (⟨9,3,E⟩, true),
  (⟨8,3,S⟩, true), (⟨7,2,W⟩, true), (⟨8,2,N⟩, true), (⟨9,3,E⟩, true),
  (⟨8,3,S⟩, false), (⟨9,4,E⟩, true), (⟨8,4,S⟩, true), (⟨7,3,W⟩, true),
  (⟨8,3,N⟩, true), (⟨9,4,E⟩, false), (⟨10,4,N⟩, true), (⟨11,5,E⟩, false),
  (⟨12,5,N⟩, true), (⟨13,6,E⟩, false), (⟨14,6,N⟩, false), (⟨13,5,W⟩, false),
  (⟨12,5,S⟩, true), (⟨11,4,W⟩, true), (⟨12,4,N⟩, true), (⟨13,5,E⟩, false),
  (⟨14,5,N⟩, false), (⟨13,4,W⟩, false), (⟨12,4,S⟩, false), (⟨13,5,E⟩, true),
  (⟨12,5,S⟩, false), (⟨13,6,E⟩, true), (⟨12,6,S⟩, false), (⟨13,7,E⟩, false),
  (⟨14,7,N⟩, true), (⟨15,8,E⟩, false), (⟨16,8,N⟩, false), (⟨15,7,W⟩, false),
  (⟨14,7,S⟩, false), (⟨15,8,E⟩, false), (⟨16,8,N⟩, false), (⟨15,7,W⟩, false),
  (⟨14,7,S⟩, true), (⟨13,6,W⟩, true), (⟨14,6,N⟩, false), (⟨13,5,W⟩, false),
  (⟨12,5,S⟩, true), (⟨11,4,W⟩, true), (⟨12,4,N⟩, true), (⟨13,5,E⟩, true),
  (⟨12,5,S⟩, false), (⟨13,6,E⟩, false), (⟨14,6,N⟩, true), (⟨15,7,E⟩, true),
  (⟨14,7,S⟩, true), (⟨13,6,W⟩, true), (⟨14,6,N⟩, false), (⟨13,5,W⟩, true),
  (⟨14,5,N⟩, false), (⟨13,4,W⟩, false), (⟨12,4,S⟩, true), (⟨11,3,W⟩, true),
  (⟨12,3,N⟩, false), (⟨11,2,W⟩, false), (⟨10,2,S⟩, false), (⟨11,3,E⟩, false),
  (⟨12,3,N⟩, false), (⟨11,2,W⟩, false), (⟨10,2,S⟩, true), (⟨9,1,W⟩, false),
  (⟨8,1,S⟩, false), (⟨9,2,E⟩, false), (⟨10,2,N⟩, false), (⟨9,1,W⟩, true),
  (⟨10,1,N⟩, false), (⟨9,0,W⟩, false), (⟨8,0,S⟩, true), (⟨7,-1,W⟩, true),
  (⟨8,-1,N⟩, false), (⟨7,-2,W⟩, false), (⟨6,-2,S⟩, false), (⟨7,-1,E⟩, false),
  (⟨8,-1,N⟩, false), (⟨7,-2,W⟩, false), (⟨6,-2,S⟩, false), (⟨7,-1,E⟩, true),
  (⟨6,-1,S⟩, true)]
def middle11 : Trace := [
  (⟨9,-2,W⟩, false), (⟨8,-2,S⟩, false), (⟨9,-1,E⟩, false)]
def tip6 : Trace := [
  (⟨6,-1,N⟩, false)]
def middle12 : Trace := [
  (⟨9,-2,W⟩, false), (⟨8,-2,S⟩, false), (⟨9,-1,E⟩, true), (⟨8,-1,S⟩, false),
  (⟨9,0,E⟩, false)]
def tip7 : Trace := [
  (⟨6,0,N⟩, false)]
def middle13 : Trace := [
  (⟨9,-1,W⟩, false), (⟨8,-1,S⟩, true), (⟨7,-2,W⟩, false), (⟨6,-2,S⟩, false),
  (⟨7,-1,E⟩, false), (⟨8,-1,N⟩, false), (⟨7,-2,W⟩, false), (⟨6,-2,S⟩, false),
  (⟨7,-1,E⟩, true), (⟨6,-1,S⟩, false), (⟨7,0,E⟩, false), (⟨8,0,N⟩, false),
  (⟨7,-1,W⟩, false), (⟨6,-1,S⟩, true)]
def bottom6 : Trace := [
  (⟨5,-2,W⟩, false), (⟨4,-2,S⟩, false), (⟨5,-1,E⟩, false)]
def middle14 : Trace := [
  (⟨6,-1,N⟩, false)]
def bottom7 : Trace := [
  (⟨5,-2,W⟩, false), (⟨4,-2,S⟩, false), (⟨5,-1,E⟩, true), (⟨4,-1,S⟩, false),
  (⟨5,0,E⟩, false)]
def middle15 : Trace := [
  (⟨6,0,N⟩, false)]
def bottom8 : Trace := [
  (⟨5,-1,W⟩, false), (⟨4,-1,S⟩, true), (⟨3,-2,W⟩, false), (⟨2,-2,S⟩, false),
  (⟨3,-1,E⟩, true), (⟨2,-1,S⟩, true), (⟨1,-2,W⟩, false), (⟨0,-2,S⟩, true),
  (⟨-1,-3,W⟩, true), (⟨0,-3,N⟩, false), (⟨-1,-4,W⟩, false), (⟨-2,-4,S⟩, false),
  (⟨-1,-3,E⟩, false), (⟨0,-3,N⟩, false), (⟨-1,-4,W⟩, false), (⟨-2,-4,S⟩, false),
  (⟨-1,-3,E⟩, true), (⟨-2,-3,S⟩, true), (⟨-3,-4,W⟩, false), (⟨-4,-4,S⟩, false),
  (⟨-3,-3,E⟩, false), (⟨-2,-3,N⟩, false), (⟨-3,-4,W⟩, false), (⟨-4,-4,S⟩, false),
  (⟨-3,-3,E⟩, true), (⟨-4,-3,S⟩, false), (⟨-3,-2,E⟩, false), (⟨-2,-2,N⟩, true),
  (⟨-1,-1,E⟩, false), (⟨0,-1,N⟩, false), (⟨-1,-2,W⟩, true), (⟨0,-2,N⟩, true),
  (⟨1,-1,E⟩, false), (⟨2,-1,N⟩, false), (⟨1,-2,W⟩, true), (⟨2,-2,N⟩, false),
  (⟨1,-3,W⟩, false), (⟨0,-3,S⟩, true), (⟨-1,-4,W⟩, true), (⟨0,-4,N⟩, false),
  (⟨-1,-5,W⟩, false), (⟨-2,-5,S⟩, false), (⟨-1,-4,E⟩, false), (⟨0,-4,N⟩, false),
  (⟨-1,-5,W⟩, false), (⟨-2,-5,S⟩, false), (⟨-1,-4,E⟩, true), (⟨-2,-4,S⟩, true),
  (⟨-3,-5,W⟩, false), (⟨-4,-5,S⟩, false), (⟨-3,-4,E⟩, true), (⟨-4,-4,S⟩, true),
  (⟨-5,-5,W⟩, false), (⟨-6,-5,S⟩, false), (⟨-5,-4,E⟩, false), (⟨-4,-4,N⟩, false),
  (⟨-5,-5,W⟩, false), (⟨-6,-5,S⟩, false), (⟨-5,-4,E⟩, false), (⟨-4,-4,N⟩, true),
  (⟨-3,-3,E⟩, false), (⟨-2,-3,N⟩, true), (⟨-1,-2,E⟩, false)]

set_option maxHeartbeats 4000000
set_option maxRecDepth 12000
def bottom : Trace := bottom0 ++ bottom1 ++ bottom2 ++ bottom3 ++ bottom4 ++ bottom5 ++ bottom6 ++ bottom7 ++ bottom8
def middle : Trace := middle0 ++ middle1 ++ middle2 ++ middle3 ++ middle4 ++ middle5 ++ middle6 ++ middle7 ++ middle8 ++ middle9 ++ middle10 ++ middle11 ++ middle12 ++ middle13 ++ middle14 ++ middle15
structure Excursions where
  e0 : Trace
  e1 : Trace
  e2 : Trace
  e3 : Trace
  e4 : Trace
  e5 : Trace
  e6 : Trace
  e7 : Trace

def top : Excursions := ⟨tip0, tip1, tip2, tip3, tip4, tip5, tip6, tip7⟩
def flat (v : Excursions) := v.e0 ++ v.e1 ++ v.e2 ++ v.e3 ++ v.e4 ++ v.e5 ++ v.e6 ++ v.e7
def assembled (v : Excursions) := bottom0 ++ v.e0 ++ bottom1 ++ v.e1 ++ bottom2 ++ v.e2 ++ bottom3 ++ v.e3 ++ bottom4 ++ v.e4 ++ bottom5 ++ v.e5 ++ bottom6 ++ v.e6 ++ bottom7 ++ v.e7 ++ bottom8

def ports (v : Excursions) : Prop :=
  joins ⟨6,3,N⟩ v.e0 ⟨5,2,W⟩ = true ∧
  joins ⟨6,2,N⟩ v.e1 ⟨5,2,W⟩ = true ∧
  joins ⟨6,2,N⟩ v.e2 ⟨5,-1,W⟩ = true ∧
  joins ⟨6,2,N⟩ v.e3 ⟨5,1,W⟩ = true ∧
  joins ⟨6,1,N⟩ v.e4 ⟨5,1,W⟩ = true ∧
  joins ⟨6,1,N⟩ v.e5 ⟨5,-2,W⟩ = true ∧
  joins ⟨6,-1,N⟩ v.e6 ⟨5,-2,W⟩ = true ∧
  joins ⟨6,0,N⟩ v.e7 ⟨5,-1,W⟩ = true

theorem top_ports : ports top := by unfold ports; decide +kernel

theorem low_ok : check bottom (-6) 5 = true := by decide +kernel

theorem middle_ok : check middle 6 9 = true := by decide +kernel

theorem tip_ok : check (flat top) 6 16 = true := by decide +kernel

theorem joinbottom0 : joins ⟨0,0,N⟩ bottom0 ⟨6,3,N⟩ = true := by decide +kernel

theorem joinbottom1 : joins ⟨5,2,W⟩ bottom1 ⟨6,2,N⟩ = true := by decide +kernel

theorem joinbottom2 : joins ⟨5,2,W⟩ bottom2 ⟨6,2,N⟩ = true := by decide +kernel

theorem joinbottom3 : joins ⟨5,-1,W⟩ bottom3 ⟨6,2,N⟩ = true := by decide +kernel

theorem joinbottom4 : joins ⟨5,1,W⟩ bottom4 ⟨6,1,N⟩ = true := by decide +kernel

theorem joinbottom5 : joins ⟨5,1,W⟩ bottom5 ⟨6,1,N⟩ = true := by decide +kernel

theorem joinbottom6 : joins ⟨5,-2,W⟩ bottom6 ⟨6,-1,N⟩ = true := by decide +kernel

theorem joinbottom7 : joins ⟨5,-2,W⟩ bottom7 ⟨6,0,N⟩ = true := by decide +kernel

theorem joinbottom8 : joins ⟨5,-1,W⟩ bottom8 ⟨0,-2,N⟩ = true := by decide +kernel

theorem joinmiddle0 : joins ⟨6,3,N⟩ middle0 ⟨5,2,W⟩ = true := by decide +kernel

theorem joinmiddle1 : joins ⟨6,2,N⟩ middle1 ⟨5,2,W⟩ = true := by decide +kernel

theorem joinmiddle2 : joins ⟨6,2,N⟩ middle2 ⟨10,3,N⟩ = true := by decide +kernel

theorem joinmiddle3 : joins ⟨9,2,W⟩ middle3 ⟨10,2,N⟩ = true := by decide +kernel

theorem joinmiddle4 : joins ⟨9,2,W⟩ middle4 ⟨10,2,N⟩ = true := by decide +kernel

theorem joinmiddle5 : joins ⟨9,-1,W⟩ middle5 ⟨5,-1,W⟩ = true := by decide +kernel

theorem joinmiddle6 : joins ⟨6,2,N⟩ middle6 ⟨5,1,W⟩ = true := by decide +kernel

theorem joinmiddle7 : joins ⟨6,1,N⟩ middle7 ⟨5,1,W⟩ = true := by decide +kernel

theorem joinmiddle8 : joins ⟨6,1,N⟩ middle8 ⟨10,2,N⟩ = true := by decide +kernel

theorem joinmiddle9 : joins ⟨9,1,W⟩ middle9 ⟨10,1,N⟩ = true := by decide +kernel

theorem joinmiddle10 : joins ⟨9,1,W⟩ middle10 ⟨10,1,N⟩ = true := by decide +kernel

theorem joinmiddle11 : joins ⟨9,-2,W⟩ middle11 ⟨10,-1,N⟩ = true := by decide +kernel

theorem joinmiddle12 : joins ⟨9,-2,W⟩ middle12 ⟨10,0,N⟩ = true := by decide +kernel

theorem joinmiddle13 : joins ⟨9,-1,W⟩ middle13 ⟨5,-2,W⟩ = true := by decide +kernel

theorem joinmiddle14 : joins ⟨6,-1,N⟩ middle14 ⟨5,-2,W⟩ = true := by decide +kernel

theorem joinmiddle15 : joins ⟨6,0,N⟩ middle15 ⟨5,-1,W⟩ = true := by decide +kernel

theorem connect {v : Excursions} (hv : ports v) :
    joins origin (assembled v) endpoint = true := by
  rcases hv with ⟨a,b,c,d,e,f,g,h⟩
  exact (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append joinbottom0 a) joinbottom1) b) joinbottom2) c) joinbottom3) d) joinbottom4) e) joinbottom5) f) joinbottom6) g) joinbottom7) h) joinbottom8)

def insertBand (v : Excursions) : Excursions :=
  ⟨middle0,
   middle1,
   middle2 ++ shift v.e0 4 0 ++ middle3 ++ shift v.e1 4 0 ++ middle4 ++ shift v.e2 4 0 ++ middle5,
   middle6,
   middle7,
   middle8 ++ shift v.e3 4 0 ++ middle9 ++ shift v.e4 4 0 ++ middle10 ++ shift v.e5 4 0 ++ middle11 ++ shift v.e6 4 0 ++ middle12 ++ shift v.e7 4 0 ++ middle13,
   middle14,
   middle15⟩

theorem insert_ports {v : Excursions} (hv : ports v) :
    ports (insertBand v) := by
  rcases hv with ⟨a,b,c,d,e,f,g,h⟩
  exact ⟨joinmiddle0,
    joinmiddle1,
    (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append joinmiddle2 (joins_shift 4 0 a)) joinmiddle3) (joins_shift 4 0 b)) joinmiddle4) (joins_shift 4 0 c)) joinmiddle5),
    joinmiddle6,
    joinmiddle7,
    (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append (joins_append joinmiddle8 (joins_shift 4 0 d)) joinmiddle9) (joins_shift 4 0 e)) joinmiddle10) (joins_shift 4 0 f)) joinmiddle11) (joins_shift 4 0 g)) joinmiddle12) (joins_shift 4 0 h)) joinmiddle13),
    joinmiddle14,
    joinmiddle15⟩


/-- There are exactly 64 more departures after each insertion. -/
theorem length_grows (v : Excursions) :
    (flat (insertBand v)).length = (flat v).length + 64 := by
  simp only [flat, insertBand,List.length_append,shift,List.length_map]
  simp [middle0,middle1,middle2,middle3,middle4,middle5,middle6,middle7,middle8,middle9,middle10,middle11,middle12,middle13,middle14,middle15]
  <;> omega


theorem length_full (v : Excursions) :
    (assembled v).length = 136 + (flat v).length := by
  simp only [assembled, flat, List.length_append]
  simp [bottom0,bottom1,bottom2,bottom3,bottom4,bottom5,bottom6,bottom7,bottom8]
  <;> omega

def Upper (s : Trace) := ∀ h ≤ 5, line h s = []

theorem above (v : Excursions) (hu : Upper (flat v)) (h : Int) :
    line h (flat (insertBand v)) =
      if h ≤ 9 then line h middle else line (h-4) (flat v) := by
  by_cases hh : h ≤ 9
  · rw [ite_eq_left hh]
    have h₀ := hu (h-4) (by omega)
    simp only [flat,line_append,List.append_eq_nil_iff] at h₀
    rcases h₀ with ⟨⟨⟨⟨⟨⟨⟨a,b⟩,c⟩,d⟩,e⟩,f⟩,g⟩,i⟩
    simp only [flat,insertBand,middle,line_append,line_up,a,b,c,d,e,f,g,i,
      List.nil_append,List.append_assoc]
  · rw [ite_eq_right hh]
    have h₀ := empty_line middle_ok h (by omega)
    simp only [middle,line_append,List.append_eq_nil_iff] at h₀
    rcases h₀ with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨a,b⟩,c⟩,d⟩,e⟩,f⟩,g⟩,j⟩,i⟩,k⟩,l⟩,m⟩,n⟩,o⟩,p⟩,q⟩
    simp only [flat,insertBand,line_append,line_up,a,b,c,d,e,f,g,j,i,k,l,m,n,o,p,q,
      List.append_nil,List.nil_append,List.append_assoc]

theorem lower (v : Excursions) (hu : Upper (flat v)) (h : Int) :
    line h (assembled v) = if h ≤ 5 then line h bottom else line h (flat v) := by
  by_cases hh : h ≤ 5
  · rw [ite_eq_left hh]
    have h₀ := hu h hh
    simp only [flat,line_append,List.append_eq_nil_iff] at h₀
    rcases h₀ with ⟨⟨⟨⟨⟨⟨⟨a,b⟩,c⟩,d⟩,e⟩,f⟩,g⟩,i⟩
    simp only [assembled,bottom,line_append,a,b,c,d,e,f,g,i,List.append_nil]
  · rw [ite_eq_right hh]
    have h₀ := empty_line low_ok h (by omega)
    simp only [bottom,line_append,List.append_eq_nil_iff] at h₀
    rcases h₀ with ⟨⟨⟨⟨⟨⟨⟨⟨a,b⟩,c⟩,d⟩,e⟩,f⟩,g⟩,i⟩,j⟩
    simp only [assembled,flat,line_append,a,b,c,d,e,f,g,i,j,List.append_nil,List.nil_append]
end Strip
