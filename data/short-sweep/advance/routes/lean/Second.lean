import RowBank

/-! Literal palette condition LLRLRRLLLRLLLLLL and a bound at every period. -/
namespace Diagonal.Choice.Detour.Network.Second
set_option maxRecDepth 8192
set_option maxHeartbeats 50000000

def pattern : Profile := ⟨fun i => i==2 || i==4 || i==5 || i==9, 16⟩
def bank : List Edge := [
  rowCore0, rowCore1, rowCore2, rowCore3, rowCore4, rowCore5, rowCore6, rowCore7, rowCore8, rowCore9,
  rowCore10, rowCore11, rowCore12, rowCore13, rowCore14, rowCore15, rowCore16, rowCore17, rowCore18, rowCore19,
  rowCore20, rowCore21, rowCore22, rowCore23, rowCore24, rowCore25, rowCore26, rowCore27, rowCore28, rowCore29,
  rowCore30, rowCore31, rowCore32, rowCore33, rowCore34, rowCore35, rowCore36, rowCore37, rowCore38, rowCore39,
  rowCore40, rowCore41, rowCore42, rowCore43, rowCore44, rowCore45, rowCore46, rowCore47, rowCore48, rowCore49,
  rowCore50, rowCore51, rowCore52, rowCore53, rowCore54, rowCore55, rowCore56, rowCore57, rowCore58, rowCore59,
  rowCore60, rowCore61, rowCore62, rowCore63, rowCore64, rowCore65, rowCore66, rowCore67, rowCore68, rowCore69,
  rowCore70, rowCore71, rowCore72, rowCore73, rowCore74, rowCore75, rowCore76, rowCore77, rowCore78, rowCore79,
  rowCore80, rowCore81, rowCore82, rowCore83, rowCore84, rowCore85, rowCore86, rowCore87, rowCore88, rowCore89,
  rowCore90, rowCore91, rowCore92, rowCore93, rowCore94, rowCore95, rowCore96, rowCore97, rowCore98, rowCore99,
  rowCore100, rowCore101, rowCore102, rowCore103, rowCore104, rowCore105, rowCore106, rowCore107, rowCore108, rowCore109,
  rowCore110, rowCore111, rowCore112, rowCore113, rowCore114, rowCore115, rowCore116, rowCore117, rowCore118, rowCore119,
  rowCore120, rowCore121, rowCore122, rowCore123, rowCore124, rowCore125, rowCore126, rowCore127, rowCore128, rowCore129,
  rowCore130, rowCore131, rowCore132, rowCore133, rowCore134, rowCore135, rowCore136, rowCore137, rowCore138, rowCore139,
  rowCore140, rowCore141, rowCore142, rowCore143, rowCore144, rowCore145, rowCore146, rowCore147, rowCore148, rowCore149,
  rowCore150, rowCore151, rowCore152, rowCore153, rowCore154, rowCore155, rowCore156, rowRight0, rowRight1, rowRight2,
  rowRight3, rowRight4, rowRight5, rowRight6, rowRight7, rowRight8, rowRight9, rowRight10, rowRight11, rowReturn0,
  rowReturn1, rowReturn2, rowReturn3, rowReturn4, rowReturn5, rowReturn6, rowReturn7, rowReturn8, rowReturn9, rowReturn10,
  rowReturn11, rowReturn12, rowReturn13, rowReturn14, rowReturn15, rowReturn16, rowReturn17, rowReturn18, rowReturn19, rowReturn20,
  rowReturn21, rowReturn22, rowReturn23, rowReturn24, rowReturn25, rowReturn26, rowReturn27, rowReturn28]

theorem checked : bank.all (Edge.test pattern chart)=true := by decide +kernel

theorem certified : Valid pattern chart bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩

theorem separate : bank.Pairwise Distinct := by decide +kernel

theorem all_periods {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (p : Nat) :
    Many f m (3+p) (tally bank p 1 0 p) :=
  count_all hm ext periodic certified separate p

theorem every_path {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) {p n : Nat} (pack : Paths bank 1 0 p n) :
    Many f m (3+p) n :=
  multiplicity hm ext periodic certified pack

end Diagonal.Choice.Detour.Network.Second
#print axioms Diagonal.Choice.Detour.Network.Second.all_periods
