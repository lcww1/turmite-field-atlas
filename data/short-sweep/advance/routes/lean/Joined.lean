import Third

/-! Reconnect the 908 tail to state 31 instead of always terminating. -/
namespace Diagonal.Choice.Detour.Network.Joined
set_option maxRecDepth 8192
set_option maxHeartbeats 50000000
def table : Table
| 907 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,2,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,0,Dir.S⟩,true⟩),
  (⟨⟨0,-1,Dir.E⟩,true⟩,⟨⟨-1,-1,Dir.S⟩,true⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-4,Dir.S⟩,false⟩),
  (⟨⟨0,-3,Dir.E⟩,false⟩,⟨⟨-1,-5,Dir.S⟩,false⟩)]
| 908 => [
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,1,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,1,Dir.N⟩,true⟩,⟨⟨-1,0,Dir.W⟩,true⟩),
  (⟨⟨0,0,Dir.N⟩,true⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-2,Dir.N⟩,false⟩,⟨⟨-1,-3,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-1,Dir.N⟩,true⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-3,Dir.N⟩,false⟩,⟨⟨-1,-4,Dir.W⟩,false⟩),
  (⟨⟨0,-4,Dir.N⟩,false⟩,⟨⟨-1,-5,Dir.W⟩,false⟩)]
| 909 => [
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,1,Dir.S⟩,true⟩),
  (⟨⟨0,1,Dir.E⟩,true⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,-1,Dir.E⟩,false⟩,⟨⟨-1,-2,Dir.S⟩,false⟩),
  (⟨⟨0,0,Dir.E⟩,true⟩,⟨⟨-1,-3,Dir.S⟩,false⟩),
  (⟨⟨0,-2,Dir.E⟩,false⟩,⟨⟨-1,-3,Dir.S⟩,false⟩)]
| i => chart i
def rowSplice0 : Edge := ⟨523,907,2,1,0,true,[
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,1,Dir.S⟩,true⟩ false (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,2,Dir.S⟩,true⟩ false (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-4,Dir.S⟩,false⟩ true))))),
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-5,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,1,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.last ⟨⟨0,1,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,0,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,-1,Dir.N⟩,true⟩ true (.more ⟨⟨0,0,Dir.S⟩,true⟩ false (.more ⟨⟨0,-4,Dir.S⟩,false⟩ false (.last ⟨⟨0,-5,Dir.S⟩,false⟩ true))),
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-6,Dir.N⟩,false⟩ false]⟩
def rowSplice1 : Edge := ⟨907,908,1,2,0,true,[
  .last ⟨⟨0,2,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,2,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.last ⟨⟨0,2,Dir.W⟩,true⟩ false),
  .more ⟨⟨0,3,Dir.E⟩,true⟩ false (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.more ⟨⟨0,-3,Dir.W⟩,false⟩ true (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false)),
  .last ⟨⟨0,1,Dir.E⟩,true⟩ true,
  .last ⟨⟨0,0,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,1,Dir.E⟩,true⟩ false (.last ⟨⟨0,-4,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,-3,Dir.E⟩,false⟩ false (.more ⟨⟨0,-4,Dir.W⟩,false⟩ true (.last ⟨⟨0,-5,Dir.W⟩,false⟩ false))]⟩
def rowSplice2 : Edge := ⟨908,909,1,1,0,true,[
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.last ⟨⟨0,2,Dir.S⟩,true⟩ true),
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .last ⟨⟨0,2,Dir.N⟩,true⟩ false,
  .more ⟨⟨0,1,Dir.N⟩,true⟩ true (.more ⟨⟨0,-2,Dir.S⟩,false⟩ false (.last ⟨⟨0,-2,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-2,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .more ⟨⟨0,0,Dir.N⟩,true⟩ true (.more ⟨⟨0,-3,Dir.S⟩,false⟩ false (.last ⟨⟨0,-3,Dir.S⟩,false⟩ true)),
  .last ⟨⟨0,-3,Dir.N⟩,false⟩ false,
  .last ⟨⟨0,-4,Dir.N⟩,false⟩ false]⟩
def rowSplice3 : Edge := ⟨909,31,4,1,4,true,[
  .last ⟨⟨0,5,Dir.E⟩,true⟩ true,
  .more ⟨⟨0,5,Dir.E⟩,true⟩ false (.more ⟨⟨0,4,Dir.W⟩,true⟩ true (.more ⟨⟨0,-1,Dir.W⟩,false⟩ true (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false))),
  .more ⟨⟨0,-1,Dir.E⟩,false⟩ false (.last ⟨⟨0,-2,Dir.W⟩,false⟩ false),
  .more ⟨⟨0,4,Dir.E⟩,true⟩ false (.more ⟨⟨0,3,Dir.W⟩,true⟩ true (.more ⟨⟨0,2,Dir.W⟩,true⟩ true (.more ⟨⟨0,-2,Dir.W⟩,false⟩ true (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)))),
  .more ⟨⟨0,-2,Dir.E⟩,false⟩ false (.last ⟨⟨0,-3,Dir.W⟩,false⟩ false)]⟩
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
  rowCore150, rowCore151, rowCore152, rowCore153, rowCore154, rowCore155, rowCore156, rowReturn0, rowReturn1, rowReturn2,
  rowReturn3, rowReturn4, rowReturn5, rowReturn6, rowReturn7, rowReturn8, rowReturn9, rowReturn10, rowReturn11, rowReturn12,
  rowReturn13, rowReturn14, rowReturn15, rowReturn16, rowReturn17, rowReturn18, rowReturn19, rowReturn20, rowReturn21, rowReturn22,
  rowReturn23, rowReturn24, rowReturn25, rowReturn26, rowReturn27, rowReturn28, rowSplice0, rowSplice1, rowSplice2, rowSplice3]
theorem checked : bank.all (Edge.test Third.pattern table)=true := by decide +kernel
theorem certified : Valid Third.pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩
theorem separate : bank.Pairwise Distinct := by decide +kernel

theorem every_path {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) {p n : Nat} (pack : Paths bank 1 0 p n) :
    Many f m (3+p) n :=
  multiplicity hm ext periodic certified pack

theorem all_periods {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (p : Nat) :
    Many f m (3+p) (tally bank p 1 0 p) :=
  count_all hm ext periodic certified separate p

theorem r0 : Rule bank 1 2 0 0 false 9 712 :=
  rule rowCore0 (List.getElem_mem (l:=bank) (n:=0) (by decide))
theorem r1 : Rule bank 2 3 0 0 false 17 196766 :=
  rule rowCore1 (List.getElem_mem (l:=bank) (n:=1) (by decide))
theorem r2 : Rule bank 2 23 0 0 false 15 49310 :=
  rule rowCore2 (List.getElem_mem (l:=bank) (n:=2) (by decide))
theorem r3 : Rule bank 3 4 0 1 false 16 74119 :=
  rule rowCore3 (List.getElem_mem (l:=bank) (n:=3) (by decide))
theorem r4 : Rule bank 4 5 1 1 true 14 18631 :=
  rule rowCore4 (List.getElem_mem (l:=bank) (n:=4) (by decide))
theorem r5 : Rule bank 4 15 1 1 true 16 74503 :=
  rule rowCore5 (List.getElem_mem (l:=bank) (n:=5) (by decide))
theorem r6 : Rule bank 4 17 1 1 true 13 9415 :=
  rule rowCore6 (List.getElem_mem (l:=bank) (n:=6) (by decide))
theorem r7 : Rule bank 4 21 1 1 true 16 73927 :=
  rule rowCore7 (List.getElem_mem (l:=bank) (n:=7) (by decide))
theorem r8 : Rule bank 4 28 1 1 true 14 18823 :=
  rule rowCore8 (List.getElem_mem (l:=bank) (n:=8) (by decide))
theorem r9 : Rule bank 4 34 1 1 true 14 18535 :=
  rule rowCore9 (List.getElem_mem (l:=bank) (n:=9) (by decide))
theorem r10 : Rule bank 4 42 1 1 true 15 36967 :=
  rule rowCore10 (List.getElem_mem (l:=bank) (n:=10) (by decide))
theorem r11 : Rule bank 4 48 1 1 true 15 37255 :=
  rule rowCore11 (List.getElem_mem (l:=bank) (n:=11) (by decide))
theorem r12 : Rule bank 4 58 1 1 true 12 4807 :=
  rule rowCore12 (List.getElem_mem (l:=bank) (n:=12) (by decide))
theorem r13 : Rule bank 4 70 1 1 true 12 4663 :=
  rule rowCore13 (List.getElem_mem (l:=bank) (n:=13) (by decide))
theorem r14 : Rule bank 4 90 1 1 true 13 9319 :=
  rule rowCore14 (List.getElem_mem (l:=bank) (n:=14) (by decide))
theorem r15 : Rule bank 4 94 1 1 true 13 9607 :=
  rule rowCore15 (List.getElem_mem (l:=bank) (n:=15) (by decide))
theorem r16 : Rule bank 4 377 1 1 true 12 4711 :=
  rule rowCore16 (List.getElem_mem (l:=bank) (n:=16) (by decide))
theorem r17 : Rule bank 5 6 1 1 true 16 100491 :=
  rule rowCore17 (List.getElem_mem (l:=bank) (n:=17) (by decide))
theorem r18 : Rule bank 6 7 1 0 false 14 18889 :=
  rule rowCore18 (List.getElem_mem (l:=bank) (n:=18) (by decide))
theorem r19 : Rule bank 6 7 2 1 true 14 18889 :=
  rule rowCore19 (List.getElem_mem (l:=bank) (n:=19) (by decide))
theorem r20 : Rule bank 6 36 1 0 false 16 74641 :=
  rule rowCore20 (List.getElem_mem (l:=bank) (n:=20) (by decide))
theorem r21 : Rule bank 6 36 2 1 true 16 74641 :=
  rule rowCore21 (List.getElem_mem (l:=bank) (n:=21) (by decide))
theorem r22 : Rule bank 6 40 2 1 true 12 4837 :=
  rule rowCore22 (List.getElem_mem (l:=bank) (n:=22) (by decide))
theorem r23 : Rule bank 6 80 2 1 true 15 37777 :=
  rule rowCore23 (List.getElem_mem (l:=bank) (n:=23) (by decide))
theorem r24 : Rule bank 6 98 1 1 true 13 9673 :=
  rule rowCore24 (List.getElem_mem (l:=bank) (n:=24) (by decide))
theorem r25 : Rule bank 6 373 2 1 true 12 5065 :=
  rule rowCore25 (List.getElem_mem (l:=bank) (n:=25) (by decide))
theorem r26 : Rule bank 6 463 2 1 true 13 9445 :=
  rule rowCore26 (List.getElem_mem (l:=bank) (n:=26) (by decide))
theorem r27 : Rule bank 7 8 0 1 false 14 21201 :=
  rule rowCore27 (List.getElem_mem (l:=bank) (n:=27) (by decide))
theorem r28 : Rule bank 7 8 1 2 true 14 21201 :=
  rule rowCore28 (List.getElem_mem (l:=bank) (n:=28) (by decide))
theorem r29 : Rule bank 8 9 1 1 true 12 4837 :=
  rule rowCore29 (List.getElem_mem (l:=bank) (n:=29) (by decide))
theorem r30 : Rule bank 9 10 1 0 false 16 73222 :=
  rule rowCore30 (List.getElem_mem (l:=bank) (n:=30) (by decide))
theorem r31 : Rule bank 9 69 4 1 true 16 72718 :=
  rule rowCore31 (List.getElem_mem (l:=bank) (n:=31) (by decide))
theorem r32 : Rule bank 10 11 0 0 false 15 40198 :=
  rule rowCore32 (List.getElem_mem (l:=bank) (n:=32) (by decide))
theorem r33 : Rule bank 11 12 0 0 false 9 582 :=
  rule rowCore33 (List.getElem_mem (l:=bank) (n:=33) (by decide))
theorem r34 : Rule bank 12 13 0 0 false 7 138 :=
  rule rowCore34 (List.getElem_mem (l:=bank) (n:=34) (by decide))
theorem r35 : Rule bank 13 14 0 0 false 4 16 :=
  rule rowCore35 (List.getElem_mem (l:=bank) (n:=35) (by decide))
theorem r36 : Rule bank 14 0 0 0 false 2 4 :=
  rule rowCore36 (List.getElem_mem (l:=bank) (n:=36) (by decide))
theorem r37 : Rule bank 15 16 1 3 true 16 104707 :=
  rule rowCore37 (List.getElem_mem (l:=bank) (n:=37) (by decide))
theorem r38 : Rule bank 16 5 1 2 true 14 25159 :=
  rule rowCore38 (List.getElem_mem (l:=bank) (n:=38) (by decide))
theorem r39 : Rule bank 16 15 1 2 true 16 100615 :=
  rule rowCore39 (List.getElem_mem (l:=bank) (n:=39) (by decide))
theorem r40 : Rule bank 16 17 1 2 true 13 12871 :=
  rule rowCore40 (List.getElem_mem (l:=bank) (n:=40) (by decide))
theorem r41 : Rule bank 16 21 1 2 true 16 98887 :=
  rule rowCore41 (List.getElem_mem (l:=bank) (n:=41) (by decide))
theorem r42 : Rule bank 16 28 1 2 true 14 25735 :=
  rule rowCore42 (List.getElem_mem (l:=bank) (n:=42) (by decide))
theorem r43 : Rule bank 16 34 1 2 true 14 24871 :=
  rule rowCore43 (List.getElem_mem (l:=bank) (n:=43) (by decide))
theorem r44 : Rule bank 16 42 1 2 true 15 49447 :=
  rule rowCore44 (List.getElem_mem (l:=bank) (n:=44) (by decide))
theorem r45 : Rule bank 16 48 1 2 true 15 50311 :=
  rule rowCore45 (List.getElem_mem (l:=bank) (n:=45) (by decide))
theorem r46 : Rule bank 16 58 1 2 true 12 6727 :=
  rule rowCore46 (List.getElem_mem (l:=bank) (n:=46) (by decide))
theorem r47 : Rule bank 16 70 1 2 true 12 6295 :=
  rule rowCore47 (List.getElem_mem (l:=bank) (n:=47) (by decide))
theorem r48 : Rule bank 16 90 1 2 true 13 12583 :=
  rule rowCore48 (List.getElem_mem (l:=bank) (n:=48) (by decide))
theorem r49 : Rule bank 16 94 1 2 true 13 13447 :=
  rule rowCore49 (List.getElem_mem (l:=bank) (n:=49) (by decide))
theorem r50 : Rule bank 16 377 1 2 true 12 6439 :=
  rule rowCore50 (List.getElem_mem (l:=bank) (n:=50) (by decide))
theorem r51 : Rule bank 17 18 2 2 true 14 25227 :=
  rule rowCore51 (List.getElem_mem (l:=bank) (n:=51) (by decide))
theorem r52 : Rule bank 18 19 3 2 true 10 1189 :=
  rule rowCore52 (List.getElem_mem (l:=bank) (n:=52) (by decide))
theorem r53 : Rule bank 18 385 4 2 true 10 1225 :=
  rule rowCore53 (List.getElem_mem (l:=bank) (n:=53) (by decide))
theorem r54 : Rule bank 19 20 3 1 true 14 21286 :=
  rule rowCore54 (List.getElem_mem (l:=bank) (n:=54) (by decide))
theorem r55 : Rule bank 20 9 1 1 true 15 38676 :=
  rule rowCore55 (List.getElem_mem (l:=bank) (n:=55) (by decide))
theorem r56 : Rule bank 21 4 1 4 true 16 74179 :=
  rule rowCore56 (List.getElem_mem (l:=bank) (n:=56) (by decide))
theorem r57 : Rule bank 23 24 0 0 false 18 401957 :=
  rule rowCore57 (List.getElem_mem (l:=bank) (n:=57) (by decide))
theorem r58 : Rule bank 24 25 0 0 false 12 5062 :=
  rule rowCore58 (List.getElem_mem (l:=bank) (n:=58) (by decide))
theorem r59 : Rule bank 25 26 0 0 false 6 84 :=
  rule rowCore59 (List.getElem_mem (l:=bank) (n:=59) (by decide))
theorem r60 : Rule bank 26 27 0 0 false 14 24637 :=
  rule rowCore60 (List.getElem_mem (l:=bank) (n:=60) (by decide))
theorem r61 : Rule bank 27 4 0 1 false 16 74119 :=
  rule rowCore61 (List.getElem_mem (l:=bank) (n:=61) (by decide))
theorem r62 : Rule bank 28 29 1 2 true 14 25739 :=
  rule rowCore62 (List.getElem_mem (l:=bank) (n:=62) (by decide))
theorem r63 : Rule bank 29 30 1 2 true 12 6439 :=
  rule rowCore63 (List.getElem_mem (l:=bank) (n:=63) (by decide))
theorem r64 : Rule bank 29 60 1 2 true 12 6727 :=
  rule rowCore64 (List.getElem_mem (l:=bank) (n:=64) (by decide))
theorem r65 : Rule bank 29 76 1 2 true 12 6295 :=
  rule rowCore65 (List.getElem_mem (l:=bank) (n:=65) (by decide))
theorem r66 : Rule bank 30 31 3 1 true 16 102024 :=
  rule rowCore66 (List.getElem_mem (l:=bank) (n:=66) (by decide))
theorem r67 : Rule bank 31 32 2 1 true 14 19338 :=
  rule rowCore67 (List.getElem_mem (l:=bank) (n:=67) (by decide))
theorem r68 : Rule bank 31 142 3 1 true 14 20242 :=
  rule rowCore68 (List.getElem_mem (l:=bank) (n:=68) (by decide))
theorem r69 : Rule bank 32 33 3 1 true 16 85030 :=
  rule rowCore69 (List.getElem_mem (l:=bank) (n:=69) (by decide))
theorem r70 : Rule bank 33 9 1 1 true 16 77332 :=
  rule rowCore70 (List.getElem_mem (l:=bank) (n:=70) (by decide))
theorem r71 : Rule bank 34 35 1 3 true 14 18539 :=
  rule rowCore71 (List.getElem_mem (l:=bank) (n:=71) (by decide))
theorem r72 : Rule bank 35 30 1 1 true 12 4711 :=
  rule rowCore72 (List.getElem_mem (l:=bank) (n:=72) (by decide))
theorem r73 : Rule bank 35 60 1 1 true 12 4807 :=
  rule rowCore73 (List.getElem_mem (l:=bank) (n:=73) (by decide))
theorem r74 : Rule bank 35 76 1 1 true 12 4663 :=
  rule rowCore74 (List.getElem_mem (l:=bank) (n:=74) (by decide))
theorem r75 : Rule bank 36 37 0 2 false 16 82339 :=
  rule rowCore75 (List.getElem_mem (l:=bank) (n:=75) (by decide))
theorem r76 : Rule bank 36 37 1 3 true 16 82339 :=
  rule rowCore76 (List.getElem_mem (l:=bank) (n:=76) (by decide))
theorem r77 : Rule bank 37 38 1 1 true 16 74641 :=
  rule rowCore77 (List.getElem_mem (l:=bank) (n:=77) (by decide))
theorem r78 : Rule bank 37 54 1 1 true 13 9445 :=
  rule rowCore78 (List.getElem_mem (l:=bank) (n:=78) (by decide))
theorem r79 : Rule bank 37 74 1 1 true 14 18889 :=
  rule rowCore79 (List.getElem_mem (l:=bank) (n:=79) (by decide))
theorem r80 : Rule bank 37 140 1 1 true 12 4837 :=
  rule rowCore80 (List.getElem_mem (l:=bank) (n:=80) (by decide))
theorem r81 : Rule bank 37 239 1 1 true 15 37777 :=
  rule rowCore81 (List.getElem_mem (l:=bank) (n:=81) (by decide))
theorem r82 : Rule bank 38 6 1 2 true 16 70027 :=
  rule rowCore82 (List.getElem_mem (l:=bank) (n:=82) (by decide))
theorem r83 : Rule bank 40 41 2 1 true 14 21330 :=
  rule rowCore83 (List.getElem_mem (l:=bank) (n:=83) (by decide))
theorem r84 : Rule bank 41 9 1 1 true 14 19338 :=
  rule rowCore84 (List.getElem_mem (l:=bank) (n:=84) (by decide))
theorem r85 : Rule bank 42 43 1 4 true 14 18547 :=
  rule rowCore85 (List.getElem_mem (l:=bank) (n:=85) (by decide))
theorem r86 : Rule bank 43 44 0 0 true 10 1165 :=
  rule rowCore86 (List.getElem_mem (l:=bank) (n:=86) (by decide))
theorem r87 : Rule bank 43 46 0 0 true 10 1201 :=
  rule rowCore87 (List.getElem_mem (l:=bank) (n:=87) (by decide))
theorem r88 : Rule bank 44 45 2 1 true 14 18646 :=
  rule rowCore88 (List.getElem_mem (l:=bank) (n:=88) (by decide))
theorem r89 : Rule bank 45 30 1 1 true 15 37454 :=
  rule rowCore89 (List.getElem_mem (l:=bank) (n:=89) (by decide))
theorem r90 : Rule bank 45 60 1 1 true 15 38030 :=
  rule rowCore90 (List.getElem_mem (l:=bank) (n:=90) (by decide))
theorem r91 : Rule bank 45 76 1 1 true 15 37166 :=
  rule rowCore91 (List.getElem_mem (l:=bank) (n:=91) (by decide))
theorem r92 : Rule bank 46 47 3 1 true 14 27718 :=
  rule rowCore92 (List.getElem_mem (l:=bank) (n:=92) (by decide))
theorem r93 : Rule bank 47 30 1 2 true 15 51278 :=
  rule rowCore93 (List.getElem_mem (l:=bank) (n:=93) (by decide))
theorem r94 : Rule bank 47 60 1 2 true 15 53390 :=
  rule rowCore94 (List.getElem_mem (l:=bank) (n:=94) (by decide))
theorem r95 : Rule bank 47 76 1 2 true 15 50222 :=
  rule rowCore95 (List.getElem_mem (l:=bank) (n:=95) (by decide))
theorem r96 : Rule bank 48 49 1 3 true 14 26179 :=
  rule rowCore96 (List.getElem_mem (l:=bank) (n:=96) (by decide))
theorem r97 : Rule bank 49 44 0 1 true 10 1573 :=
  rule rowCore97 (List.getElem_mem (l:=bank) (n:=97) (by decide))
theorem r98 : Rule bank 49 46 0 1 true 10 1681 :=
  rule rowCore98 (List.getElem_mem (l:=bank) (n:=98) (by decide))
theorem r99 : Rule bank 54 55 2 1 true 14 18274 :=
  rule rowCore99 (List.getElem_mem (l:=bank) (n:=99) (by decide))
theorem r100 : Rule bank 55 32 2 1 true 13 9669 :=
  rule rowCore100 (List.getElem_mem (l:=bank) (n:=100) (by decide))
theorem r101 : Rule bank 55 142 3 1 true 13 10121 :=
  rule rowCore101 (List.getElem_mem (l:=bank) (n:=101) (by decide))
theorem r102 : Rule bank 58 59 2 1 true 14 26765 :=
  rule rowCore102 (List.getElem_mem (l:=bank) (n:=102) (by decide))
theorem r103 : Rule bank 59 30 1 2 true 14 25678 :=
  rule rowCore103 (List.getElem_mem (l:=bank) (n:=103) (by decide))
theorem r104 : Rule bank 59 60 1 2 true 14 26766 :=
  rule rowCore104 (List.getElem_mem (l:=bank) (n:=104) (by decide))
theorem r105 : Rule bank 59 76 1 2 true 14 25134 :=
  rule rowCore105 (List.getElem_mem (l:=bank) (n:=105) (by decide))
theorem r106 : Rule bank 60 61 3 1 true 16 110872 :=
  rule rowCore106 (List.getElem_mem (l:=bank) (n:=106) (by decide))
theorem r107 : Rule bank 61 30 1 2 true 16 102556 :=
  rule rowCore107 (List.getElem_mem (l:=bank) (n:=107) (by decide))
theorem r108 : Rule bank 61 60 1 2 true 16 106780 :=
  rule rowCore108 (List.getElem_mem (l:=bank) (n:=108) (by decide))
theorem r109 : Rule bank 61 76 1 2 true 16 100444 :=
  rule rowCore109 (List.getElem_mem (l:=bank) (n:=109) (by decide))
theorem r110 : Rule bank 69 32 2 1 true 16 77332 :=
  rule rowCore110 (List.getElem_mem (l:=bank) (n:=110) (by decide))
theorem r111 : Rule bank 69 142 3 1 true 16 80932 :=
  rule rowCore111 (List.getElem_mem (l:=bank) (n:=111) (by decide))
theorem r112 : Rule bank 70 71 1 1 true 14 18605 :=
  rule rowCore112 (List.getElem_mem (l:=bank) (n:=112) (by decide))
theorem r113 : Rule bank 71 30 1 1 true 14 18766 :=
  rule rowCore113 (List.getElem_mem (l:=bank) (n:=113) (by decide))
theorem r114 : Rule bank 71 60 1 1 true 14 19086 :=
  rule rowCore114 (List.getElem_mem (l:=bank) (n:=114) (by decide))
theorem r115 : Rule bank 71 76 1 1 true 14 18606 :=
  rule rowCore115 (List.getElem_mem (l:=bank) (n:=115) (by decide))
theorem r116 : Rule bank 74 75 1 1 true 14 18117 :=
  rule rowCore116 (List.getElem_mem (l:=bank) (n:=116) (by decide))
theorem r117 : Rule bank 75 32 2 1 true 12 4837 :=
  rule rowCore117 (List.getElem_mem (l:=bank) (n:=117) (by decide))
theorem r118 : Rule bank 75 142 3 1 true 12 5065 :=
  rule rowCore118 (List.getElem_mem (l:=bank) (n:=118) (by decide))
theorem r119 : Rule bank 76 77 2 1 true 16 74584 :=
  rule rowCore119 (List.getElem_mem (l:=bank) (n:=119) (by decide))
theorem r120 : Rule bank 77 30 1 1 true 16 74908 :=
  rule rowCore120 (List.getElem_mem (l:=bank) (n:=120) (by decide))
theorem r121 : Rule bank 77 60 1 1 true 16 76060 :=
  rule rowCore121 (List.getElem_mem (l:=bank) (n:=121) (by decide))
theorem r122 : Rule bank 77 76 1 1 true 16 74332 :=
  rule rowCore122 (List.getElem_mem (l:=bank) (n:=122) (by decide))
theorem r123 : Rule bank 80 81 1 3 true 14 20899 :=
  rule rowCore123 (List.getElem_mem (l:=bank) (n:=123) (by decide))
theorem r124 : Rule bank 81 82 2 2 true 10 1189 :=
  rule rowCore124 (List.getElem_mem (l:=bank) (n:=124) (by decide))
theorem r125 : Rule bank 82 83 4 1 true 14 18190 :=
  rule rowCore125 (List.getElem_mem (l:=bank) (n:=125) (by decide))
theorem r126 : Rule bank 83 32 2 1 true 15 38676 :=
  rule rowCore126 (List.getElem_mem (l:=bank) (n:=126) (by decide))
theorem r127 : Rule bank 83 142 3 1 true 15 40484 :=
  rule rowCore127 (List.getElem_mem (l:=bank) (n:=127) (by decide))
theorem r128 : Rule bank 90 91 1 2 true 14 18523 :=
  rule rowCore128 (List.getElem_mem (l:=bank) (n:=128) (by decide))
theorem r129 : Rule bank 91 30 1 1 true 13 9422 :=
  rule rowCore129 (List.getElem_mem (l:=bank) (n:=129) (by decide))
theorem r130 : Rule bank 91 60 1 1 true 13 9614 :=
  rule rowCore130 (List.getElem_mem (l:=bank) (n:=130) (by decide))
theorem r131 : Rule bank 91 76 1 1 true 13 9326 :=
  rule rowCore131 (List.getElem_mem (l:=bank) (n:=131) (by decide))
theorem r132 : Rule bank 94 95 1 1 true 14 24859 :=
  rule rowCore132 (List.getElem_mem (l:=bank) (n:=132) (by decide))
theorem r133 : Rule bank 95 30 1 2 true 13 12878 :=
  rule rowCore133 (List.getElem_mem (l:=bank) (n:=133) (by decide))
theorem r134 : Rule bank 95 60 1 2 true 13 13454 :=
  rule rowCore134 (List.getElem_mem (l:=bank) (n:=134) (by decide))
theorem r135 : Rule bank 95 76 1 2 true 13 12590 :=
  rule rowCore135 (List.getElem_mem (l:=bank) (n:=135) (by decide))
theorem r136 : Rule bank 98 99 1 1 true 14 23314 :=
  rule rowCore136 (List.getElem_mem (l:=bank) (n:=136) (by decide))
theorem r137 : Rule bank 99 30 1 1 true 15 51500 :=
  rule rowCore137 (List.getElem_mem (l:=bank) (n:=137) (by decide))
theorem r138 : Rule bank 99 60 1 1 true 15 53804 :=
  rule rowCore138 (List.getElem_mem (l:=bank) (n:=138) (by decide))
theorem r139 : Rule bank 99 76 1 1 true 15 50348 :=
  rule rowCore139 (List.getElem_mem (l:=bank) (n:=139) (by decide))
theorem r140 : Rule bank 140 31 3 1 true 14 18246 :=
  rule rowCore140 (List.getElem_mem (l:=bank) (n:=140) (by decide))
theorem r141 : Rule bank 142 143 1 1 true 16 90190 :=
  rule rowCore141 (List.getElem_mem (l:=bank) (n:=141) (by decide))
theorem r142 : Rule bank 143 30 1 1 true 18 410800 :=
  rule rowCore142 (List.getElem_mem (l:=bank) (n:=142) (by decide))
theorem r143 : Rule bank 143 60 1 1 true 18 428208 :=
  rule rowCore143 (List.getElem_mem (l:=bank) (n:=143) (by decide))
theorem r144 : Rule bank 143 76 1 1 true 18 402096 :=
  rule rowCore144 (List.getElem_mem (l:=bank) (n:=144) (by decide))
theorem r145 : Rule bank 239 18 1 2 true 14 17803 :=
  rule rowCore145 (List.getElem_mem (l:=bank) (n:=145) (by decide))
theorem r146 : Rule bank 373 374 1 1 true 14 23078 :=
  rule rowCore146 (List.getElem_mem (l:=bank) (n:=146) (by decide))
theorem r147 : Rule bank 374 30 1 1 true 16 103000 :=
  rule rowCore147 (List.getElem_mem (l:=bank) (n:=147) (by decide))
theorem r148 : Rule bank 374 60 1 1 true 16 107608 :=
  rule rowCore148 (List.getElem_mem (l:=bank) (n:=148) (by decide))
theorem r149 : Rule bank 374 76 1 1 true 16 100696 :=
  rule rowCore149 (List.getElem_mem (l:=bank) (n:=149) (by decide))
theorem r150 : Rule bank 377 75 2 1 true 14 25413 :=
  rule rowCore150 (List.getElem_mem (l:=bank) (n:=150) (by decide))
theorem r151 : Rule bank 385 386 2 2 true 14 22606 :=
  rule rowCore151 (List.getElem_mem (l:=bank) (n:=151) (by decide))
theorem r152 : Rule bank 386 30 1 1 true 17 206000 :=
  rule rowCore152 (List.getElem_mem (l:=bank) (n:=152) (by decide))
theorem r153 : Rule bank 386 60 1 1 true 17 215216 :=
  rule rowCore153 (List.getElem_mem (l:=bank) (n:=153) (by decide))
theorem r154 : Rule bank 386 76 1 1 true 17 201392 :=
  rule rowCore154 (List.getElem_mem (l:=bank) (n:=154) (by decide))
theorem r155 : Rule bank 463 464 1 1 true 14 21352 :=
  rule rowCore155 (List.getElem_mem (l:=bank) (n:=155) (by decide))
theorem r156 : Rule bank 464 9 1 1 true 13 9669 :=
  rule rowCore156 (List.getElem_mem (l:=bank) (n:=156) (by decide))
theorem r157 : Rule bank 29 518 1 2 true 14 25159 :=
  rule rowReturn0 (List.getElem_mem (l:=bank) (n:=157) (by decide))
theorem r158 : Rule bank 35 518 1 1 true 14 18631 :=
  rule rowReturn1 (List.getElem_mem (l:=bank) (n:=158) (by decide))
theorem r159 : Rule bank 45 518 1 1 true 17 148622 :=
  rule rowReturn2 (List.getElem_mem (l:=bank) (n:=159) (by decide))
theorem r160 : Rule bank 47 518 1 2 true 17 200846 :=
  rule rowReturn3 (List.getElem_mem (l:=bank) (n:=160) (by decide))
theorem r161 : Rule bank 59 518 1 2 true 16 100494 :=
  rule rowReturn4 (List.getElem_mem (l:=bank) (n:=161) (by decide))
theorem r162 : Rule bank 61 518 1 2 true 18 401692 :=
  rule rowReturn5 (List.getElem_mem (l:=bank) (n:=162) (by decide))
theorem r163 : Rule bank 71 518 1 1 true 16 74382 :=
  rule rowReturn6 (List.getElem_mem (l:=bank) (n:=163) (by decide))
theorem r164 : Rule bank 77 518 1 1 true 18 297244 :=
  rule rowReturn7 (List.getElem_mem (l:=bank) (n:=164) (by decide))
theorem r165 : Rule bank 91 518 1 1 true 15 37262 :=
  rule rowReturn8 (List.getElem_mem (l:=bank) (n:=165) (by decide))
theorem r166 : Rule bank 95 518 1 2 true 15 50318 :=
  rule rowReturn9 (List.getElem_mem (l:=bank) (n:=166) (by decide))
theorem r167 : Rule bank 99 518 1 1 true 17 201260 :=
  rule rowReturn10 (List.getElem_mem (l:=bank) (n:=167) (by decide))
theorem r168 : Rule bank 374 518 1 1 true 18 402520 :=
  rule rowReturn11 (List.getElem_mem (l:=bank) (n:=168) (by decide))
theorem r169 : Rule bank 518 519 3 1 true 21 3246304 :=
  rule rowReturn12 (List.getElem_mem (l:=bank) (n:=169) (by decide))
theorem r170 : Rule bank 519 520 2 1 true 22 4932898 :=
  rule rowReturn13 (List.getElem_mem (l:=bank) (n:=170) (by decide))
theorem r171 : Rule bank 520 521 2 1 true 26 86381066 :=
  rule rowReturn14 (List.getElem_mem (l:=bank) (n:=171) (by decide))
theorem r172 : Rule bank 521 522 1 1 true 24 19563146 :=
  rule rowReturn15 (List.getElem_mem (l:=bank) (n:=172) (by decide))
theorem r173 : Rule bank 522 523 3 1 true 20 1157226 :=
  rule rowReturn16 (List.getElem_mem (l:=bank) (n:=173) (by decide))
theorem r174 : Rule bank 523 524 2 1 true 20 1222826 :=
  rule rowReturn17 (List.getElem_mem (l:=bank) (n:=174) (by decide))
theorem r175 : Rule bank 524 525 2 1 true 20 1354026 :=
  rule rowReturn18 (List.getElem_mem (l:=bank) (n:=175) (by decide))
theorem r176 : Rule bank 525 522 1 1 true 20 1222826 :=
  rule rowReturn19 (List.getElem_mem (l:=bank) (n:=176) (by decide))
theorem r177 : Rule bank 523 640 1 0 false 22 4809238 :=
  rule rowReturn20 (List.getElem_mem (l:=bank) (n:=177) (by decide))
theorem r178 : Rule bank 640 641 0 0 false 19 668803 :=
  rule rowReturn21 (List.getElem_mem (l:=bank) (n:=178) (by decide))
theorem r179 : Rule bank 641 642 0 0 false 14 19027 :=
  rule rowReturn22 (List.getElem_mem (l:=bank) (n:=179) (by decide))
theorem r180 : Rule bank 642 643 0 0 false 14 18309 :=
  rule rowReturn23 (List.getElem_mem (l:=bank) (n:=180) (by decide))
theorem r181 : Rule bank 643 644 0 0 false 13 10051 :=
  rule rowReturn24 (List.getElem_mem (l:=bank) (n:=181) (by decide))
theorem r182 : Rule bank 644 645 0 0 false 9 582 :=
  rule rowReturn25 (List.getElem_mem (l:=bank) (n:=182) (by decide))
theorem r183 : Rule bank 645 646 0 0 false 7 138 :=
  rule rowReturn26 (List.getElem_mem (l:=bank) (n:=183) (by decide))
theorem r184 : Rule bank 646 647 0 0 false 4 16 :=
  rule rowReturn27 (List.getElem_mem (l:=bank) (n:=184) (by decide))
theorem r185 : Rule bank 647 0 0 0 false 2 4 :=
  rule rowReturn28 (List.getElem_mem (l:=bank) (n:=185) (by decide))
theorem r186 : Rule bank 523 907 2 1 true 22 4809238 :=
  rule rowSplice0 (List.getElem_mem (l:=bank) (n:=186) (by decide))
theorem r187 : Rule bank 907 908 1 2 true 19 668803 :=
  rule rowSplice1 (List.getElem_mem (l:=bank) (n:=187) (by decide))
theorem r188 : Rule bank 908 909 1 1 true 14 19027 :=
  rule rowSplice2 (List.getElem_mem (l:=bank) (n:=188) (by decide))
theorem r189 : Rule bank 909 31 4 1 true 14 18189 :=
  rule rowSplice3 (List.getElem_mem (l:=bank) (n:=189) (by decide))
end Diagonal.Choice.Detour.Network.Joined
#print axioms Diagonal.Choice.Detour.Network.Joined.all_periods
