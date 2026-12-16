"""The new switch at period 868 permits the threshold 808 for one subfamily."""

from generate import output
from link import Full


def earlier():
    g = Full()
    s = [
        """import Parity
import Bridge

/-! Filling the last hole of the joined graph by using a different family. -/
namespace Diagonal
open Choice.Detour.Network
namespace Choice.Detour.Network.Joined
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
"""
    ]
    for p in range(808, 868, 4):
        _, route = g.select(p, 0)
        z = 0
        steps = []
        for i in route:
            u, v, a, b, x, m, row = g.edges[i]
            steps.append((i, z - a))
            z += b - a
        stmt = "done"
        for i, delta in reversed(steps):
            stmt = f"(onePath (lift r{i} {delta} (by decide) {stmt}))"
        s.append(f"theorem before{p} : Paths bank 1 0 {p - 3} 1 := {stmt}")
    s.append("""
theorem earlier (i : Nat) (lt : i<15) : Paths bank 1 0 (805+4*i) 1 := by
  match i with""")
    for i in range(15):
        s.append(f"  | {i} => exact before{808 + 4 * i}")
    s.append("""  | _+15 => omega
end Choice.Detour.Network.Joined

theorem through868 {m : Nat} {f : Policy} (hm : 0<m) (ext : Gate588.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) :
    Many f m 868 4096 := Gate588.series hm ext periodic 12

theorem earlier_spectrum {m : Nat} {f : Policy} (hm : 0<m) (ext : Gate588.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (p : Nat) (large : 808≤p) :
    (∃ w, Order f m p w) ↔ 4∣p := by
  have sub : Third.pattern.Supports f := by
    refine ⟨ext.1, ?_⟩
    have eq : ∀ i : Fin 14, Gate588.pattern.opening i.val=Third.pattern.opening i.val := by decide +kernel
    intro i hi
    change i<14 at hi
    exact (ext.2 i (show i<16 by omega)).trans (eq ⟨i,hi⟩)
  by_cases big : 872≤p
  · exact spectrum hm sub periodic p big
  constructor
  · rintro ⟨_,_,_,_,h,_⟩
    exact must_be_four h
  · intro four
    by_cases last : p=868
    · subst p
      obtain ⟨_,good,_⟩ := through868 hm ext periodic
      exact ⟨_,good ⟨0,by decide⟩⟩
    have counted := Joined.every_path hm sub periodic (Joined.earlier ((p-808)/4) (by omega))
    rw [show 3+(805+4*((p-808)/4))=p by omega] at counted
    obtain ⟨_,good,_⟩ := counted
    exact ⟨_,good ⟨0,by decide⟩⟩

theorem sixteen_spectrum (p : Nat) (large : 808≤p) :
    (∃ w, Order Gate588.exampleWord 16 p w) ↔ 4∣p :=
  earlier_spectrum (by decide) Gate588.fits (by intro i; simp [Gate588.exampleWord]) p large

end Diagonal
#print axioms Diagonal.through868
#print axioms Diagonal.earlier_spectrum
#print axioms Diagonal.sixteen_spectrum
""")
    output("Earlier", "\n".join(s))


if __name__ == "__main__":
    earlier()
