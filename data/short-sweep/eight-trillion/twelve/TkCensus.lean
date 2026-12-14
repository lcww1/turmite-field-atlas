import TkEdges
import Support
/-! All prior departures, including those now at colour zero. -/
namespace Blank12
open StripMotion StripGeometry
set_option maxHeartbeats 80000000
set_option maxRecDepth 100000

def slots (p : Code) : List Cell :=
  frame.cells.filter (fun z => decide (0<digit p.1 (frame.slot z)))

theorem slot_count {s : State Nat} {p : Code} (h : Image s p) (z : Cell) :
    z∈slots p ↔ 0<s.tape z := by
  rw [h.2.2]
  simp only [slots,List.mem_filter,decide_eq_true_eq,decode]
  split
  · rename_i g
    simp [frame.covers g]
  · rename_i g
    have never (hz : z∈frame.cells) : frame.Inside z := by
      obtain ⟨j,hj,h⟩:=List.mem_flatMap.mp hz
      obtain ⟨i,hi,rfl⟩:=List.mem_map.mp h
      have hi':=List.mem_range.mp hi
      have hj':=List.mem_range.mp hj
      unfold Panel.Inside
      dsimp
      omega
    exact ⟨fun h=>False.elim (g (never h.1)),fun e=>by omega⟩

theorem unique (p : Code) : (slots p).Nodup :=
  List.filter_sublist.nodup
    (Cubic.ordered_unique (l:=frame.cells) (f:=frame.slot) (i:=0) (by decide +kernel)).1

namespace Checks
open Tables
theorem count39 : (slots pre).length=6060 := by decide +kernel
theorem count40 : (slots forty).length=6380 := by decide +kernel
theorem count41 : (slots fortyOne).length=6704 := by decide +kernel
theorem count42 : (slots fortyTwo).length=7036 := by decide +kernel
theorem count43 : (slots fortyThree).length=7376 := by decide +kernel
theorem count44 : (slots edge).length=7724 := by decide +kernel
end Checks
end Blank12
#print axioms Blank12.Checks.count44
