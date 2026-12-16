import First

/-! Positive branches of the dynamic programme. -/
namespace Diagonal.Choice.Detour.Network.First
set_option maxRecDepth 8192
set_option maxHeartbeats 5000000

theorem r0 : Rule bank 1 2 0 0 false 9 712 :=
  rule rowCore0 (List.getElem_mem (l:=bank) (n:=0) (by decide))
theorem r1 : Rule bank 2 3 0 0 false 17 196766 :=
  rule rowCore1 (List.getElem_mem (l:=bank) (n:=1) (by decide))
theorem r3 : Rule bank 3 4 0 1 false 16 74119 :=
  rule rowCore3 (List.getElem_mem (l:=bank) (n:=3) (by decide))
theorem r4 : Rule bank 4 5 1 1 true 14 18631 :=
  rule rowCore4 (List.getElem_mem (l:=bank) (n:=4) (by decide))
theorem r17 : Rule bank 5 6 1 1 true 16 100491 :=
  rule rowCore17 (List.getElem_mem (l:=bank) (n:=17) (by decide))
theorem r20 : Rule bank 6 36 1 0 false 16 74641 :=
  rule rowCore20 (List.getElem_mem (l:=bank) (n:=20) (by decide))
theorem r75 : Rule bank 36 37 0 2 false 16 82339 :=
  rule rowCore75 (List.getElem_mem (l:=bank) (n:=75) (by decide))
theorem r77 : Rule bank 37 38 1 1 true 16 74641 :=
  rule rowCore77 (List.getElem_mem (l:=bank) (n:=77) (by decide))
theorem r82 : Rule bank 38 6 1 2 true 16 70027 :=
  rule rowCore82 (List.getElem_mem (l:=bank) (n:=82) (by decide))
theorem r21 : Rule bank 6 36 2 1 true 16 74641 :=
  rule rowCore21 (List.getElem_mem (l:=bank) (n:=21) (by decide))
theorem r76 : Rule bank 36 37 1 3 true 16 82339 :=
  rule rowCore76 (List.getElem_mem (l:=bank) (n:=76) (by decide))
theorem r80 : Rule bank 37 140 1 1 true 12 4837 :=
  rule rowCore80 (List.getElem_mem (l:=bank) (n:=80) (by decide))
theorem r140 : Rule bank 140 31 3 1 true 14 18246 :=
  rule rowCore140 (List.getElem_mem (l:=bank) (n:=140) (by decide))
theorem r67 : Rule bank 31 32 2 1 true 14 19338 :=
  rule rowCore67 (List.getElem_mem (l:=bank) (n:=67) (by decide))
theorem r69 : Rule bank 32 33 3 1 true 16 85030 :=
  rule rowCore69 (List.getElem_mem (l:=bank) (n:=69) (by decide))
theorem r70 : Rule bank 33 9 1 1 true 16 77332 :=
  rule rowCore70 (List.getElem_mem (l:=bank) (n:=70) (by decide))
theorem r30 : Rule bank 9 10 1 0 false 16 73222 :=
  rule rowCore30 (List.getElem_mem (l:=bank) (n:=30) (by decide))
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
theorem w1 : Paths bank 14 0 2 1 :=
  onePath (lift r36 0 (by decide) done)
theorem w2 : Paths bank 13 0 6 1 :=
  onePath (lift r35 0 (by decide) w1)
theorem w3 : Paths bank 12 0 13 1 :=
  onePath (lift r34 0 (by decide) w2)
theorem w4 : Paths bank 11 0 22 1 :=
  onePath (lift r33 0 (by decide) w3)
theorem w5 : Paths bank 10 0 37 1 :=
  onePath (lift r32 0 (by decide) w4)
theorem w6 : Paths bank 9 1 53 1 :=
  onePath (lift r30 0 (by decide) w5)
theorem w7 : Paths bank 33 1 69 1 :=
  onePath (lift r70 0 (by decide) w6)
theorem w8 : Paths bank 32 3 85 1 :=
  onePath (lift r69 0 (by decide) w7)
theorem w9 : Paths bank 31 4 99 1 :=
  onePath (lift r67 2 (by decide) w8)
theorem w10 : Paths bank 140 6 113 1 :=
  onePath (lift r140 3 (by decide) w9)
theorem w11 : Paths bank 37 6 125 1 :=
  onePath (lift r80 5 (by decide) w10)
theorem w12 : Paths bank 36 4 141 1 :=
  onePath (lift r76 3 (by decide) w11)
theorem w13 : Paths bank 6 5 157 1 :=
  onePath (lift r21 3 (by decide) w12)
theorem w14 : Paths bank 38 4 173 1 :=
  onePath (lift r82 3 (by decide) w13)
theorem w15 : Paths bank 37 4 189 1 :=
  onePath (lift r77 3 (by decide) w14)
theorem w16 : Paths bank 36 2 205 1 :=
  onePath (lift r76 1 (by decide) w15)
theorem w17 : Paths bank 6 3 221 1 :=
  onePath (lift r21 1 (by decide) w16)
theorem w18 : Paths bank 38 2 237 1 :=
  onePath (lift r82 1 (by decide) w17)
theorem w19 : Paths bank 37 2 253 1 :=
  onePath (lift r77 1 (by decide) w18)
theorem w20 : Paths bank 36 0 269 1 :=
  onePath (lift r75 0 (by decide) w19)
theorem w21 : Paths bank 6 1 285 1 :=
  onePath (lift r20 0 (by decide) w20)
theorem w22 : Paths bank 5 1 301 1 :=
  onePath (lift r17 0 (by decide) w21)
theorem r5 : Rule bank 4 15 1 1 true 16 74503 :=
  rule rowCore5 (List.getElem_mem (l:=bank) (n:=5) (by decide))
theorem r37 : Rule bank 15 16 1 3 true 16 104707 :=
  rule rowCore37 (List.getElem_mem (l:=bank) (n:=37) (by decide))
theorem r39 : Rule bank 16 15 1 2 true 16 100615 :=
  rule rowCore39 (List.getElem_mem (l:=bank) (n:=39) (by decide))
theorem r38 : Rule bank 16 5 1 2 true 14 25159 :=
  rule rowCore38 (List.getElem_mem (l:=bank) (n:=38) (by decide))
theorem r22 : Rule bank 6 40 2 1 true 12 4837 :=
  rule rowCore22 (List.getElem_mem (l:=bank) (n:=22) (by decide))
theorem r83 : Rule bank 40 41 2 1 true 14 21330 :=
  rule rowCore83 (List.getElem_mem (l:=bank) (n:=83) (by decide))
theorem r84 : Rule bank 41 9 1 1 true 14 19338 :=
  rule rowCore84 (List.getElem_mem (l:=bank) (n:=84) (by decide))
theorem r31 : Rule bank 9 69 4 1 true 16 72718 :=
  rule rowCore31 (List.getElem_mem (l:=bank) (n:=31) (by decide))
theorem r110 : Rule bank 69 32 2 1 true 16 77332 :=
  rule rowCore110 (List.getElem_mem (l:=bank) (n:=110) (by decide))
theorem w23 : Paths bank 69 4 101 1 :=
  onePath (lift r110 2 (by decide) w8)
theorem w24 : Paths bank 9 7 117 1 :=
  onePath (lift r31 3 (by decide) w23)
theorem w25 : Paths bank 41 7 131 1 :=
  onePath (lift r84 6 (by decide) w24)
theorem w26 : Paths bank 40 8 145 1 :=
  onePath (lift r83 6 (by decide) w25)
theorem w27 : Paths bank 6 9 157 1 :=
  onePath (lift r22 7 (by decide) w26)
theorem w28 : Paths bank 38 8 173 1 :=
  onePath (lift r82 7 (by decide) w27)
theorem r79 : Rule bank 37 74 1 1 true 14 18889 :=
  rule rowCore79 (List.getElem_mem (l:=bank) (n:=79) (by decide))
theorem r116 : Rule bank 74 75 1 1 true 14 18117 :=
  rule rowCore116 (List.getElem_mem (l:=bank) (n:=116) (by decide))
theorem r118 : Rule bank 75 142 3 1 true 12 5065 :=
  rule rowCore118 (List.getElem_mem (l:=bank) (n:=118) (by decide))
theorem r141 : Rule bank 142 143 1 1 true 16 90190 :=
  rule rowCore141 (List.getElem_mem (l:=bank) (n:=141) (by decide))
theorem r142 : Rule bank 143 30 1 1 true 18 410800 :=
  rule rowCore142 (List.getElem_mem (l:=bank) (n:=142) (by decide))
theorem r66 : Rule bank 30 31 3 1 true 16 102024 :=
  rule rowCore66 (List.getElem_mem (l:=bank) (n:=66) (by decide))
theorem w29 : Paths bank 30 6 115 1 :=
  onePath (lift r66 3 (by decide) w9)
theorem w30 : Paths bank 143 6 133 1 :=
  onePath (lift r142 5 (by decide) w29)
theorem w31 : Paths bank 142 6 149 1 :=
  onePath (lift r141 5 (by decide) w30)
theorem w32 : Paths bank 75 8 161 1 :=
  onePath (lift r118 5 (by decide) w31)
theorem w33 : Paths bank 74 8 175 1 :=
  onePath (lift r116 7 (by decide) w32)
theorem w34 : Paths bank 37 8 189 2 :=
  forget (insert (lift r79 7 (by decide) w33)
    (single (lift r77 7 (by decide) w28)) (by decide))
theorem w35 : Paths bank 36 6 205 2 :=
  onePath (lift r76 5 (by decide) w34)
theorem w36 : Paths bank 6 7 221 2 :=
  onePath (lift r21 5 (by decide) w35)
theorem w37 : Paths bank 5 7 237 2 :=
  onePath (lift r17 6 (by decide) w36)
theorem r157 : Rule bank 9 600 8 0 false 16 71710 :=
  rule rowLeft0 (List.getElem_mem (l:=bank) (n:=157) (by decide))
theorem r158 : Rule bank 600 601 0 0 false 17 149596 :=
  rule rowLeft1 (List.getElem_mem (l:=bank) (n:=158) (by decide))
theorem r159 : Rule bank 601 602 0 0 false 19 672358 :=
  rule rowLeft2 (List.getElem_mem (l:=bank) (n:=159) (by decide))
theorem r160 : Rule bank 602 603 0 0 false 23 9574212 :=
  rule rowLeft3 (List.getElem_mem (l:=bank) (n:=160) (by decide))
theorem r161 : Rule bank 603 604 0 0 false 28 298350752 :=
  rule rowLeft4 (List.getElem_mem (l:=bank) (n:=161) (by decide))
theorem r162 : Rule bank 604 605 0 0 false 23 9968902 :=
  rule rowLeft5 (List.getElem_mem (l:=bank) (n:=162) (by decide))
theorem r163 : Rule bank 605 606 0 0 false 10 1417 :=
  rule rowLeft6 (List.getElem_mem (l:=bank) (n:=163) (by decide))
theorem r164 : Rule bank 606 607 0 0 false 7 168 :=
  rule rowLeft7 (List.getElem_mem (l:=bank) (n:=164) (by decide))
theorem r165 : Rule bank 607 608 0 0 false 4 16 :=
  rule rowLeft8 (List.getElem_mem (l:=bank) (n:=165) (by decide))
theorem r166 : Rule bank 608 0 0 0 false 2 4 :=
  rule rowLeft9 (List.getElem_mem (l:=bank) (n:=166) (by decide))
theorem w38 : Paths bank 608 0 2 1 :=
  onePath (lift r166 0 (by decide) done)
theorem w39 : Paths bank 607 0 6 1 :=
  onePath (lift r165 0 (by decide) w38)
theorem w40 : Paths bank 606 0 13 1 :=
  onePath (lift r164 0 (by decide) w39)
theorem w41 : Paths bank 605 0 23 1 :=
  onePath (lift r163 0 (by decide) w40)
theorem w42 : Paths bank 604 0 46 1 :=
  onePath (lift r162 0 (by decide) w41)
theorem w43 : Paths bank 603 0 74 1 :=
  onePath (lift r161 0 (by decide) w42)
theorem w44 : Paths bank 602 0 97 1 :=
  onePath (lift r160 0 (by decide) w43)
theorem w45 : Paths bank 601 0 116 1 :=
  onePath (lift r159 0 (by decide) w44)
theorem w46 : Paths bank 600 0 133 1 :=
  onePath (lift r158 0 (by decide) w45)
theorem w47 : Paths bank 9 8 149 1 :=
  onePath (lift r157 0 (by decide) w46)
theorem w48 : Paths bank 41 8 163 1 :=
  onePath (lift r84 7 (by decide) w47)
theorem w49 : Paths bank 40 9 177 1 :=
  onePath (lift r83 7 (by decide) w48)
theorem w50 : Paths bank 6 10 189 1 :=
  onePath (lift r22 8 (by decide) w49)
theorem w51 : Paths bank 5 10 205 1 :=
  onePath (lift r17 9 (by decide) w50)
theorem r42 : Rule bank 16 28 1 2 true 14 25735 :=
  rule rowCore42 (List.getElem_mem (l:=bank) (n:=42) (by decide))
theorem r62 : Rule bank 28 29 1 2 true 14 25739 :=
  rule rowCore62 (List.getElem_mem (l:=bank) (n:=62) (by decide))
theorem r63 : Rule bank 29 30 1 2 true 12 6439 :=
  rule rowCore63 (List.getElem_mem (l:=bank) (n:=63) (by decide))
theorem w52 : Paths bank 33 7 133 1 :=
  onePath (lift r70 6 (by decide) w24)
theorem w53 : Paths bank 32 9 149 1 :=
  onePath (lift r69 6 (by decide) w52)
theorem w54 : Paths bank 31 10 163 1 :=
  onePath (lift r67 8 (by decide) w53)
theorem w55 : Paths bank 30 12 179 1 :=
  onePath (lift r66 9 (by decide) w54)
theorem w56 : Paths bank 29 11 191 1 :=
  onePath (lift r63 10 (by decide) w55)
theorem w57 : Paths bank 28 10 205 1 :=
  onePath (lift r62 9 (by decide) w56)
theorem r43 : Rule bank 16 34 1 2 true 14 24871 :=
  rule rowCore43 (List.getElem_mem (l:=bank) (n:=43) (by decide))
theorem r71 : Rule bank 34 35 1 3 true 14 18539 :=
  rule rowCore71 (List.getElem_mem (l:=bank) (n:=71) (by decide))
theorem r72 : Rule bank 35 30 1 1 true 12 4711 :=
  rule rowCore72 (List.getElem_mem (l:=bank) (n:=72) (by decide))
theorem w58 : Paths bank 35 12 191 1 :=
  onePath (lift r72 11 (by decide) w55)
theorem w59 : Paths bank 34 10 205 1 :=
  onePath (lift r71 9 (by decide) w58)
theorem r46 : Rule bank 16 58 1 2 true 12 6727 :=
  rule rowCore46 (List.getElem_mem (l:=bank) (n:=46) (by decide))
theorem r102 : Rule bank 58 59 2 1 true 14 26765 :=
  rule rowCore102 (List.getElem_mem (l:=bank) (n:=102) (by decide))
theorem r103 : Rule bank 59 30 1 2 true 14 25678 :=
  rule rowCore103 (List.getElem_mem (l:=bank) (n:=103) (by decide))
theorem r68 : Rule bank 31 142 3 1 true 14 20242 :=
  rule rowCore68 (List.getElem_mem (l:=bank) (n:=68) (by decide))
theorem w60 : Paths bank 31 8 163 1 :=
  onePath (lift r68 5 (by decide) w31)
theorem w61 : Paths bank 30 10 179 1 :=
  onePath (lift r66 7 (by decide) w60)
theorem w62 : Paths bank 59 9 193 1 :=
  onePath (lift r103 8 (by decide) w61)
theorem w63 : Paths bank 58 10 207 1 :=
  onePath (lift r102 8 (by decide) w62)
theorem r47 : Rule bank 16 70 1 2 true 12 6295 :=
  rule rowCore47 (List.getElem_mem (l:=bank) (n:=47) (by decide))
theorem r112 : Rule bank 70 71 1 1 true 14 18605 :=
  rule rowCore112 (List.getElem_mem (l:=bank) (n:=112) (by decide))
theorem r113 : Rule bank 71 30 1 1 true 14 18766 :=
  rule rowCore113 (List.getElem_mem (l:=bank) (n:=113) (by decide))
theorem w64 : Paths bank 71 10 193 1 :=
  onePath (lift r113 9 (by decide) w61)
theorem w65 : Paths bank 70 10 207 1 :=
  onePath (lift r112 9 (by decide) w64)
theorem r50 : Rule bank 16 377 1 2 true 12 6439 :=
  rule rowCore50 (List.getElem_mem (l:=bank) (n:=50) (by decide))
theorem r150 : Rule bank 377 75 2 1 true 14 25413 :=
  rule rowCore150 (List.getElem_mem (l:=bank) (n:=150) (by decide))
theorem r143 : Rule bank 143 60 1 1 true 18 428208 :=
  rule rowCore143 (List.getElem_mem (l:=bank) (n:=143) (by decide))
theorem r106 : Rule bank 60 61 3 1 true 16 110872 :=
  rule rowCore106 (List.getElem_mem (l:=bank) (n:=106) (by decide))
theorem r107 : Rule bank 61 30 1 2 true 16 102556 :=
  rule rowCore107 (List.getElem_mem (l:=bank) (n:=107) (by decide))
theorem w66 : Paths bank 61 5 131 1 :=
  onePath (lift r107 4 (by decide) w29)
theorem w67 : Paths bank 60 7 147 1 :=
  onePath (lift r106 4 (by decide) w66)
theorem r144 : Rule bank 143 76 1 1 true 18 402096 :=
  rule rowCore144 (List.getElem_mem (l:=bank) (n:=144) (by decide))
theorem r119 : Rule bank 76 77 2 1 true 16 74584 :=
  rule rowCore119 (List.getElem_mem (l:=bank) (n:=119) (by decide))
theorem r120 : Rule bank 77 30 1 1 true 16 74908 :=
  rule rowCore120 (List.getElem_mem (l:=bank) (n:=120) (by decide))
theorem w68 : Paths bank 77 6 131 1 :=
  onePath (lift r120 5 (by decide) w29)
theorem w69 : Paths bank 76 7 147 1 :=
  onePath (lift r119 5 (by decide) w68)
theorem w70 : Paths bank 143 7 165 2 :=
  forget (insert (lift r144 6 (by decide) w69)
    (single (lift r143 6 (by decide) w67)) (by decide))
theorem w71 : Paths bank 142 7 181 2 :=
  onePath (lift r141 6 (by decide) w70)
theorem w72 : Paths bank 75 9 193 2 :=
  onePath (lift r118 6 (by decide) w71)
theorem w73 : Paths bank 377 10 207 2 :=
  onePath (lift r150 8 (by decide) w72)
theorem w74 : Paths bank 16 9 219 7 :=
  forget (insert (lift r47 8 (by decide) w65)
    (insert (lift r50 8 (by decide) w73)
    (insert (lift r46 8 (by decide) w63)
    (insert (lift r43 8 (by decide) w59)
    (insert (lift r38 8 (by decide) w51)
    (single (lift r42 8 (by decide) w57)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w75 : Paths bank 15 7 235 7 :=
  onePath (lift r37 6 (by decide) w74)
theorem r41 : Rule bank 16 21 1 2 true 16 98887 :=
  rule rowCore41 (List.getElem_mem (l:=bank) (n:=41) (by decide))
theorem r56 : Rule bank 21 4 1 4 true 16 74179 :=
  rule rowCore56 (List.getElem_mem (l:=bank) (n:=56) (by decide))
theorem r8 : Rule bank 4 28 1 1 true 14 18823 :=
  rule rowCore8 (List.getElem_mem (l:=bank) (n:=8) (by decide))
theorem r9 : Rule bank 4 34 1 1 true 14 18535 :=
  rule rowCore9 (List.getElem_mem (l:=bank) (n:=9) (by decide))
theorem r12 : Rule bank 4 58 1 1 true 12 4807 :=
  rule rowCore12 (List.getElem_mem (l:=bank) (n:=12) (by decide))
theorem r13 : Rule bank 4 70 1 1 true 12 4663 :=
  rule rowCore13 (List.getElem_mem (l:=bank) (n:=13) (by decide))
theorem r16 : Rule bank 4 377 1 1 true 12 4711 :=
  rule rowCore16 (List.getElem_mem (l:=bank) (n:=16) (by decide))
theorem w76 : Paths bank 4 10 219 7 :=
  forget (insert (lift r13 9 (by decide) w65)
    (insert (lift r16 9 (by decide) w73)
    (insert (lift r12 9 (by decide) w63)
    (insert (lift r9 9 (by decide) w59)
    (insert (lift r4 9 (by decide) w51)
    (single (lift r8 9 (by decide) w57)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w77 : Paths bank 21 7 235 7 :=
  onePath (lift r56 6 (by decide) w76)
theorem r64 : Rule bank 29 60 1 2 true 12 6727 :=
  rule rowCore64 (List.getElem_mem (l:=bank) (n:=64) (by decide))
theorem r108 : Rule bank 61 60 1 2 true 16 106780 :=
  rule rowCore108 (List.getElem_mem (l:=bank) (n:=108) (by decide))
theorem r109 : Rule bank 61 76 1 2 true 16 100444 :=
  rule rowCore109 (List.getElem_mem (l:=bank) (n:=109) (by decide))
theorem w78 : Paths bank 61 6 163 2 :=
  forget (insert (lift r109 5 (by decide) w69)
    (single (lift r108 5 (by decide) w67)) (by decide))
theorem w79 : Paths bank 60 8 179 2 :=
  onePath (lift r106 5 (by decide) w78)
theorem r121 : Rule bank 77 60 1 1 true 16 76060 :=
  rule rowCore121 (List.getElem_mem (l:=bank) (n:=121) (by decide))
theorem r122 : Rule bank 77 76 1 1 true 16 74332 :=
  rule rowCore122 (List.getElem_mem (l:=bank) (n:=122) (by decide))
theorem w80 : Paths bank 77 7 163 2 :=
  forget (insert (lift r122 6 (by decide) w69)
    (single (lift r121 6 (by decide) w67)) (by decide))
theorem w81 : Paths bank 76 8 179 2 :=
  onePath (lift r119 6 (by decide) w80)
theorem w82 : Paths bank 61 7 195 4 :=
  forget (insert (lift r109 6 (by decide) w81)
    (single (lift r108 6 (by decide) w79)) (by decide))
theorem w83 : Paths bank 60 9 211 4 :=
  onePath (lift r106 6 (by decide) w82)
theorem r65 : Rule bank 29 76 1 2 true 12 6295 :=
  rule rowCore65 (List.getElem_mem (l:=bank) (n:=65) (by decide))
theorem w84 : Paths bank 77 8 195 4 :=
  forget (insert (lift r122 7 (by decide) w81)
    (single (lift r121 7 (by decide) w79)) (by decide))
theorem w85 : Paths bank 76 9 211 4 :=
  onePath (lift r119 7 (by decide) w84)
theorem w86 : Paths bank 29 8 223 8 :=
  forget (insert (lift r65 7 (by decide) w85)
    (single (lift r64 7 (by decide) w83)) (by decide))
theorem w87 : Paths bank 28 7 237 8 :=
  onePath (lift r62 6 (by decide) w86)
theorem r73 : Rule bank 35 60 1 1 true 12 4807 :=
  rule rowCore73 (List.getElem_mem (l:=bank) (n:=73) (by decide))
theorem r74 : Rule bank 35 76 1 1 true 12 4663 :=
  rule rowCore74 (List.getElem_mem (l:=bank) (n:=74) (by decide))
theorem w88 : Paths bank 35 9 223 8 :=
  forget (insert (lift r74 8 (by decide) w85)
    (single (lift r73 8 (by decide) w83)) (by decide))
theorem w89 : Paths bank 34 7 237 8 :=
  onePath (lift r71 6 (by decide) w88)
theorem w90 : Paths bank 16 6 251 32 :=
  forget (insert (lift r43 5 (by decide) w89)
    (insert (lift r38 5 (by decide) w37)
    (insert (lift r42 5 (by decide) w87)
    (insert (lift r41 5 (by decide) w77)
    (single (lift r39 5 (by decide) w75)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w91 : Paths bank 15 4 267 32 :=
  onePath (lift r37 3 (by decide) w90)
theorem r7 : Rule bank 4 21 1 1 true 16 73927 :=
  rule rowCore7 (List.getElem_mem (l:=bank) (n:=7) (by decide))
theorem w92 : Paths bank 4 7 251 32 :=
  forget (insert (lift r9 6 (by decide) w89)
    (insert (lift r4 6 (by decide) w37)
    (insert (lift r8 6 (by decide) w87)
    (insert (lift r7 6 (by decide) w77)
    (single (lift r5 6 (by decide) w75)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w93 : Paths bank 21 4 267 32 :=
  onePath (lift r56 3 (by decide) w92)
theorem w94 : Paths bank 16 3 283 64 :=
  forget (insert (lift r41 2 (by decide) w93)
    (single (lift r39 2 (by decide) w91)) (by decide))
theorem w95 : Paths bank 15 1 299 64 :=
  onePath (lift r37 0 (by decide) w94)
theorem w96 : Paths bank 4 4 283 64 :=
  forget (insert (lift r7 3 (by decide) w93)
    (single (lift r5 3 (by decide) w91)) (by decide))
theorem w97 : Paths bank 21 1 299 64 :=
  onePath (lift r56 0 (by decide) w96)
theorem w98 : Paths bank 4 1 315 129 :=
  forget (insert (lift r4 0 (by decide) w22)
    (insert (lift r7 0 (by decide) w97)
    (single (lift r5 0 (by decide) w95)) (by decide)) (by decide))
theorem w99 : Paths bank 3 0 331 129 :=
  onePath (lift r3 0 (by decide) w98)
theorem w100 : Paths bank 2 0 348 129 :=
  onePath (lift r1 0 (by decide) w99)
theorem w101 : Paths bank 1 0 357 129 :=
  onePath (lift r0 0 (by decide) w100)

theorem count360 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 360 129 :=
  every_path hm ext periodic w101

theorem r19 : Rule bank 6 7 2 1 true 14 18889 :=
  rule rowCore19 (List.getElem_mem (l:=bank) (n:=19) (by decide))
theorem r28 : Rule bank 7 8 1 2 true 14 21201 :=
  rule rowCore28 (List.getElem_mem (l:=bank) (n:=28) (by decide))
theorem r29 : Rule bank 8 9 1 1 true 12 4837 :=
  rule rowCore29 (List.getElem_mem (l:=bank) (n:=29) (by decide))
theorem w102 : Paths bank 8 7 129 1 :=
  onePath (lift r29 6 (by decide) w24)
theorem w103 : Paths bank 7 6 143 1 :=
  onePath (lift r28 5 (by decide) w102)
theorem r25 : Rule bank 6 373 2 1 true 12 5065 :=
  rule rowCore25 (List.getElem_mem (l:=bank) (n:=25) (by decide))
theorem r146 : Rule bank 373 374 1 1 true 14 23078 :=
  rule rowCore146 (List.getElem_mem (l:=bank) (n:=146) (by decide))
theorem r147 : Rule bank 374 30 1 1 true 16 103000 :=
  rule rowCore147 (List.getElem_mem (l:=bank) (n:=147) (by decide))
theorem w104 : Paths bank 374 6 131 1 :=
  onePath (lift r147 5 (by decide) w29)
theorem w105 : Paths bank 373 6 145 1 :=
  onePath (lift r146 5 (by decide) w104)
theorem w106 : Paths bank 6 7 157 2 :=
  forget (insert (lift r25 5 (by decide) w105)
    (single (lift r19 5 (by decide) w103)) (by decide))
theorem w107 : Paths bank 38 6 173 2 :=
  onePath (lift r82 5 (by decide) w106)
theorem w108 : Paths bank 37 6 189 2 :=
  onePath (lift r77 5 (by decide) w107)
theorem w109 : Paths bank 36 4 205 2 :=
  onePath (lift r76 3 (by decide) w108)
theorem w110 : Paths bank 6 5 221 2 :=
  onePath (lift r21 3 (by decide) w109)
theorem w111 : Paths bank 38 4 237 2 :=
  onePath (lift r82 3 (by decide) w110)
theorem w112 : Paths bank 37 4 253 2 :=
  onePath (lift r77 3 (by decide) w111)
theorem w113 : Paths bank 36 2 269 2 :=
  onePath (lift r76 1 (by decide) w112)
theorem w114 : Paths bank 6 3 285 2 :=
  onePath (lift r21 1 (by decide) w113)
theorem w115 : Paths bank 38 2 301 2 :=
  onePath (lift r82 1 (by decide) w114)
theorem w116 : Paths bank 37 2 317 2 :=
  onePath (lift r77 1 (by decide) w115)
theorem w117 : Paths bank 36 0 333 2 :=
  onePath (lift r75 0 (by decide) w116)
theorem w118 : Paths bank 6 1 349 2 :=
  onePath (lift r20 0 (by decide) w117)
theorem w119 : Paths bank 5 1 365 2 :=
  onePath (lift r17 0 (by decide) w118)
theorem w120 : Paths bank 8 8 161 1 :=
  onePath (lift r29 7 (by decide) w47)
theorem w121 : Paths bank 7 7 175 1 :=
  onePath (lift r28 6 (by decide) w120)
theorem r148 : Rule bank 374 60 1 1 true 16 107608 :=
  rule rowCore148 (List.getElem_mem (l:=bank) (n:=148) (by decide))
theorem r149 : Rule bank 374 76 1 1 true 16 100696 :=
  rule rowCore149 (List.getElem_mem (l:=bank) (n:=149) (by decide))
theorem w122 : Paths bank 374 7 163 2 :=
  forget (insert (lift r149 6 (by decide) w69)
    (single (lift r148 6 (by decide) w67)) (by decide))
theorem w123 : Paths bank 373 7 177 2 :=
  onePath (lift r146 6 (by decide) w122)
theorem w124 : Paths bank 6 8 189 3 :=
  forget (insert (lift r25 6 (by decide) w123)
    (single (lift r19 6 (by decide) w121)) (by decide))
theorem w125 : Paths bank 38 7 205 3 :=
  onePath (lift r82 6 (by decide) w124)
theorem w126 : Paths bank 37 7 221 3 :=
  onePath (lift r77 6 (by decide) w125)
theorem w127 : Paths bank 36 5 237 3 :=
  onePath (lift r76 4 (by decide) w126)
theorem w128 : Paths bank 6 6 253 3 :=
  onePath (lift r21 4 (by decide) w127)
theorem w129 : Paths bank 38 5 269 3 :=
  onePath (lift r82 4 (by decide) w128)
theorem w130 : Paths bank 37 5 285 3 :=
  onePath (lift r77 4 (by decide) w129)
theorem w131 : Paths bank 36 3 301 3 :=
  onePath (lift r76 2 (by decide) w130)
theorem w132 : Paths bank 6 4 317 3 :=
  onePath (lift r21 2 (by decide) w131)
theorem w133 : Paths bank 5 4 333 3 :=
  onePath (lift r17 3 (by decide) w132)
theorem r117 : Rule bank 75 32 2 1 true 12 4837 :=
  rule rowCore117 (List.getElem_mem (l:=bank) (n:=117) (by decide))
theorem w134 : Paths bank 75 10 161 1 :=
  onePath (lift r117 8 (by decide) w53)
theorem w135 : Paths bank 74 10 175 1 :=
  onePath (lift r116 9 (by decide) w134)
theorem w136 : Paths bank 140 10 177 1 :=
  onePath (lift r140 7 (by decide) w60)
theorem w137 : Paths bank 37 10 189 2 :=
  forget (insert (lift r80 9 (by decide) w136)
    (single (lift r79 9 (by decide) w135)) (by decide))
theorem w138 : Paths bank 36 8 205 2 :=
  onePath (lift r76 7 (by decide) w137)
theorem w139 : Paths bank 374 8 195 4 :=
  forget (insert (lift r149 7 (by decide) w81)
    (single (lift r148 7 (by decide) w79)) (by decide))
theorem w140 : Paths bank 373 8 209 4 :=
  onePath (lift r146 7 (by decide) w139)
theorem w141 : Paths bank 6 9 221 6 :=
  forget (insert (lift r25 7 (by decide) w140)
    (single (lift r21 7 (by decide) w138)) (by decide))
theorem w142 : Paths bank 38 8 237 6 :=
  onePath (lift r82 7 (by decide) w141)
theorem w143 : Paths bank 37 8 253 6 :=
  onePath (lift r77 7 (by decide) w142)
theorem w144 : Paths bank 36 6 269 6 :=
  onePath (lift r76 5 (by decide) w143)
theorem w145 : Paths bank 6 7 285 6 :=
  onePath (lift r21 5 (by decide) w144)
theorem w146 : Paths bank 5 7 301 6 :=
  onePath (lift r17 6 (by decide) w145)
theorem w147 : Paths bank 33 8 165 1 :=
  onePath (lift r70 7 (by decide) w47)
theorem w148 : Paths bank 32 10 181 1 :=
  onePath (lift r69 7 (by decide) w147)
theorem w149 : Paths bank 75 11 193 1 :=
  onePath (lift r117 9 (by decide) w148)
theorem w150 : Paths bank 74 11 207 1 :=
  onePath (lift r116 10 (by decide) w149)
theorem w151 : Paths bank 31 9 195 2 :=
  onePath (lift r68 6 (by decide) w71)
theorem w152 : Paths bank 140 11 209 2 :=
  onePath (lift r140 8 (by decide) w151)
theorem w153 : Paths bank 37 11 221 3 :=
  forget (insert (lift r80 10 (by decide) w152)
    (single (lift r79 10 (by decide) w150)) (by decide))
theorem w154 : Paths bank 36 9 237 3 :=
  onePath (lift r76 8 (by decide) w153)
theorem w155 : Paths bank 374 9 227 8 :=
  forget (insert (lift r149 8 (by decide) w85)
    (single (lift r148 8 (by decide) w83)) (by decide))
theorem w156 : Paths bank 373 9 241 8 :=
  onePath (lift r146 8 (by decide) w155)
theorem w157 : Paths bank 6 10 253 11 :=
  forget (insert (lift r25 8 (by decide) w156)
    (single (lift r21 8 (by decide) w154)) (by decide))
theorem w158 : Paths bank 5 10 269 11 :=
  onePath (lift r17 9 (by decide) w157)
theorem w159 : Paths bank 69 10 165 1 :=
  onePath (lift r110 8 (by decide) w53)
theorem w160 : Paths bank 9 13 181 1 :=
  onePath (lift r31 9 (by decide) w159)
theorem w161 : Paths bank 8 13 193 1 :=
  onePath (lift r29 12 (by decide) w160)
theorem w162 : Paths bank 7 12 207 1 :=
  onePath (lift r28 11 (by decide) w161)
theorem r111 : Rule bank 69 142 3 1 true 16 80932 :=
  rule rowCore111 (List.getElem_mem (l:=bank) (n:=111) (by decide))
theorem w163 : Paths bank 69 8 165 1 :=
  onePath (lift r111 5 (by decide) w31)
theorem w164 : Paths bank 9 11 181 1 :=
  onePath (lift r31 7 (by decide) w163)
theorem w165 : Paths bank 41 11 195 1 :=
  onePath (lift r84 10 (by decide) w164)
theorem w166 : Paths bank 40 12 209 1 :=
  onePath (lift r83 10 (by decide) w165)
theorem w167 : Paths bank 374 12 195 1 :=
  onePath (lift r147 11 (by decide) w55)
theorem w168 : Paths bank 373 12 209 1 :=
  onePath (lift r146 11 (by decide) w167)
theorem w169 : Paths bank 6 13 221 3 :=
  forget (insert (lift r22 11 (by decide) w166)
    (insert (lift r25 11 (by decide) w168)
    (single (lift r19 11 (by decide) w162)) (by decide)) (by decide))
theorem w170 : Paths bank 5 13 237 3 :=
  onePath (lift r17 12 (by decide) w169)
theorem w171 : Paths bank 31 11 195 1 :=
  onePath (lift r67 9 (by decide) w148)
theorem w172 : Paths bank 30 13 211 1 :=
  onePath (lift r66 10 (by decide) w171)
theorem r104 : Rule bank 59 60 1 2 true 14 26766 :=
  rule rowCore104 (List.getElem_mem (l:=bank) (n:=104) (by decide))
theorem w173 : Paths bank 61 11 195 1 :=
  onePath (lift r107 10 (by decide) w55)
theorem w174 : Paths bank 60 13 211 1 :=
  onePath (lift r106 10 (by decide) w173)
theorem r105 : Rule bank 59 76 1 2 true 14 25134 :=
  rule rowCore105 (List.getElem_mem (l:=bank) (n:=105) (by decide))
theorem w175 : Paths bank 77 12 195 1 :=
  onePath (lift r120 11 (by decide) w55)
theorem w176 : Paths bank 76 13 211 1 :=
  onePath (lift r119 11 (by decide) w175)
theorem w177 : Paths bank 59 12 225 3 :=
  forget (insert (lift r105 11 (by decide) w176)
    (insert (lift r103 11 (by decide) w172)
    (single (lift r104 11 (by decide) w174)) (by decide)) (by decide))
theorem w178 : Paths bank 58 13 239 3 :=
  onePath (lift r102 11 (by decide) w177)
theorem r114 : Rule bank 71 60 1 1 true 14 19086 :=
  rule rowCore114 (List.getElem_mem (l:=bank) (n:=114) (by decide))
theorem r115 : Rule bank 71 76 1 1 true 14 18606 :=
  rule rowCore115 (List.getElem_mem (l:=bank) (n:=115) (by decide))
theorem w179 : Paths bank 71 13 225 3 :=
  forget (insert (lift r115 12 (by decide) w176)
    (insert (lift r113 12 (by decide) w172)
    (single (lift r114 12 (by decide) w174)) (by decide)) (by decide))
theorem w180 : Paths bank 70 13 239 3 :=
  onePath (lift r112 12 (by decide) w179)
theorem w181 : Paths bank 143 10 197 1 :=
  onePath (lift r142 9 (by decide) w61)
theorem w182 : Paths bank 142 10 213 1 :=
  onePath (lift r141 9 (by decide) w181)
theorem w183 : Paths bank 75 12 225 1 :=
  onePath (lift r118 9 (by decide) w182)
theorem w184 : Paths bank 377 13 239 1 :=
  onePath (lift r150 11 (by decide) w183)
theorem w185 : Paths bank 16 12 251 10 :=
  forget (insert (lift r47 11 (by decide) w180)
    (insert (lift r50 11 (by decide) w184)
    (insert (lift r46 11 (by decide) w178)
    (single (lift r38 11 (by decide) w170)) (by decide)) (by decide)) (by decide))
theorem w186 : Paths bank 15 10 267 10 :=
  onePath (lift r37 9 (by decide) w185)
theorem w187 : Paths bank 4 13 251 10 :=
  forget (insert (lift r13 12 (by decide) w180)
    (insert (lift r16 12 (by decide) w184)
    (insert (lift r12 12 (by decide) w178)
    (single (lift r4 12 (by decide) w170)) (by decide)) (by decide)) (by decide))
theorem w188 : Paths bank 21 10 267 10 :=
  onePath (lift r56 9 (by decide) w187)
theorem w189 : Paths bank 143 8 197 4 :=
  forget (insert (lift r144 7 (by decide) w81)
    (single (lift r143 7 (by decide) w79)) (by decide))
theorem w190 : Paths bank 142 8 213 4 :=
  onePath (lift r141 7 (by decide) w189)
theorem w191 : Paths bank 31 10 227 4 :=
  onePath (lift r68 7 (by decide) w190)
theorem w192 : Paths bank 30 12 243 4 :=
  onePath (lift r66 9 (by decide) w191)
theorem w193 : Paths bank 30 11 211 2 :=
  onePath (lift r66 8 (by decide) w151)
theorem w194 : Paths bank 61 9 195 1 :=
  onePath (lift r107 8 (by decide) w61)
theorem w195 : Paths bank 60 11 211 1 :=
  onePath (lift r106 8 (by decide) w194)
theorem w196 : Paths bank 77 10 195 1 :=
  onePath (lift r120 9 (by decide) w61)
theorem w197 : Paths bank 76 11 211 1 :=
  onePath (lift r119 9 (by decide) w196)
theorem w198 : Paths bank 61 10 227 4 :=
  forget (insert (lift r109 9 (by decide) w197)
    (insert (lift r107 9 (by decide) w193)
    (single (lift r108 9 (by decide) w195)) (by decide)) (by decide))
theorem w199 : Paths bank 60 12 243 4 :=
  onePath (lift r106 9 (by decide) w198)
theorem w200 : Paths bank 77 11 227 4 :=
  forget (insert (lift r122 10 (by decide) w197)
    (insert (lift r120 10 (by decide) w193)
    (single (lift r121 10 (by decide) w195)) (by decide)) (by decide))
theorem w201 : Paths bank 76 12 243 4 :=
  onePath (lift r119 10 (by decide) w200)
theorem w202 : Paths bank 29 11 255 12 :=
  forget (insert (lift r65 10 (by decide) w201)
    (insert (lift r63 10 (by decide) w192)
    (single (lift r64 10 (by decide) w199)) (by decide)) (by decide))
theorem w203 : Paths bank 28 10 269 12 :=
  onePath (lift r62 9 (by decide) w202)
theorem w204 : Paths bank 35 12 255 12 :=
  forget (insert (lift r74 11 (by decide) w201)
    (insert (lift r72 11 (by decide) w192)
    (single (lift r73 11 (by decide) w199)) (by decide)) (by decide))
theorem w205 : Paths bank 34 10 269 12 :=
  onePath (lift r71 9 (by decide) w204)
theorem w206 : Paths bank 61 8 227 8 :=
  forget (insert (lift r109 7 (by decide) w85)
    (single (lift r108 7 (by decide) w83)) (by decide))
theorem w207 : Paths bank 60 10 243 8 :=
  onePath (lift r106 7 (by decide) w206)
theorem w208 : Paths bank 77 9 227 8 :=
  forget (insert (lift r122 8 (by decide) w85)
    (single (lift r121 8 (by decide) w83)) (by decide))
theorem w209 : Paths bank 76 10 243 8 :=
  onePath (lift r119 8 (by decide) w208)
theorem w210 : Paths bank 59 9 257 16 :=
  forget (insert (lift r105 8 (by decide) w209)
    (single (lift r104 8 (by decide) w207)) (by decide))
theorem w211 : Paths bank 58 10 271 16 :=
  onePath (lift r102 8 (by decide) w210)
theorem w212 : Paths bank 71 10 257 16 :=
  forget (insert (lift r115 9 (by decide) w209)
    (single (lift r114 9 (by decide) w207)) (by decide))
theorem w213 : Paths bank 70 10 271 16 :=
  onePath (lift r112 9 (by decide) w212)
theorem w214 : Paths bank 16 9 283 87 :=
  forget (insert (lift r47 8 (by decide) w213)
    (insert (lift r46 8 (by decide) w211)
    (insert (lift r43 8 (by decide) w205)
    (insert (lift r38 8 (by decide) w158)
    (insert (lift r42 8 (by decide) w203)
    (insert (lift r41 8 (by decide) w188)
    (single (lift r39 8 (by decide) w186)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w215 : Paths bank 15 7 299 87 :=
  onePath (lift r37 6 (by decide) w214)
theorem w216 : Paths bank 4 10 283 87 :=
  forget (insert (lift r13 9 (by decide) w213)
    (insert (lift r12 9 (by decide) w211)
    (insert (lift r9 9 (by decide) w205)
    (insert (lift r4 9 (by decide) w158)
    (insert (lift r8 9 (by decide) w203)
    (insert (lift r7 9 (by decide) w188)
    (single (lift r5 9 (by decide) w186)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w217 : Paths bank 21 7 299 87 :=
  onePath (lift r56 6 (by decide) w216)
theorem w218 : Paths bank 16 6 315 180 :=
  forget (insert (lift r38 5 (by decide) w146)
    (insert (lift r41 5 (by decide) w217)
    (single (lift r39 5 (by decide) w215)) (by decide)) (by decide))
theorem w219 : Paths bank 15 4 331 180 :=
  onePath (lift r37 3 (by decide) w218)
theorem w220 : Paths bank 4 7 315 180 :=
  forget (insert (lift r4 6 (by decide) w146)
    (insert (lift r7 6 (by decide) w217)
    (single (lift r5 6 (by decide) w215)) (by decide)) (by decide))
theorem w221 : Paths bank 21 4 331 180 :=
  onePath (lift r56 3 (by decide) w220)
theorem w222 : Paths bank 16 3 347 363 :=
  forget (insert (lift r38 2 (by decide) w133)
    (insert (lift r41 2 (by decide) w221)
    (single (lift r39 2 (by decide) w219)) (by decide)) (by decide))
theorem w223 : Paths bank 15 1 363 363 :=
  onePath (lift r37 0 (by decide) w222)
theorem w224 : Paths bank 4 4 347 363 :=
  forget (insert (lift r4 3 (by decide) w133)
    (insert (lift r7 3 (by decide) w221)
    (single (lift r5 3 (by decide) w219)) (by decide)) (by decide))
theorem w225 : Paths bank 21 1 363 363 :=
  onePath (lift r56 0 (by decide) w224)
theorem w226 : Paths bank 4 1 379 728 :=
  forget (insert (lift r4 0 (by decide) w119)
    (insert (lift r7 0 (by decide) w225)
    (single (lift r5 0 (by decide) w223)) (by decide)) (by decide))
theorem w227 : Paths bank 3 0 395 728 :=
  onePath (lift r3 0 (by decide) w226)
theorem w228 : Paths bank 2 0 412 728 :=
  onePath (lift r1 0 (by decide) w227)
theorem w229 : Paths bank 1 0 421 728 :=
  onePath (lift r0 0 (by decide) w228)

theorem count424 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 424 728 :=
  every_path hm ext periodic w229

theorem w230 : Paths bank 38 6 301 6 :=
  onePath (lift r82 5 (by decide) w145)
theorem w231 : Paths bank 37 6 317 6 :=
  onePath (lift r77 5 (by decide) w230)
theorem w232 : Paths bank 36 4 333 6 :=
  onePath (lift r76 3 (by decide) w231)
theorem w233 : Paths bank 6 5 349 6 :=
  onePath (lift r21 3 (by decide) w232)
theorem w234 : Paths bank 38 4 365 6 :=
  onePath (lift r82 3 (by decide) w233)
theorem w235 : Paths bank 37 4 381 6 :=
  onePath (lift r77 3 (by decide) w234)
theorem w236 : Paths bank 36 2 397 6 :=
  onePath (lift r76 1 (by decide) w235)
theorem w237 : Paths bank 6 3 413 6 :=
  onePath (lift r21 1 (by decide) w236)
theorem w238 : Paths bank 38 2 429 6 :=
  onePath (lift r82 1 (by decide) w237)
theorem w239 : Paths bank 37 2 445 6 :=
  onePath (lift r77 1 (by decide) w238)
theorem w240 : Paths bank 36 0 461 6 :=
  onePath (lift r75 0 (by decide) w239)
theorem w241 : Paths bank 6 1 477 6 :=
  onePath (lift r20 0 (by decide) w240)
theorem w242 : Paths bank 5 1 493 6 :=
  onePath (lift r17 0 (by decide) w241)
theorem w243 : Paths bank 38 9 269 11 :=
  onePath (lift r82 8 (by decide) w157)
theorem w244 : Paths bank 37 9 285 11 :=
  onePath (lift r77 8 (by decide) w243)
theorem w245 : Paths bank 36 7 301 11 :=
  onePath (lift r76 6 (by decide) w244)
theorem w246 : Paths bank 6 8 317 11 :=
  onePath (lift r21 6 (by decide) w245)
theorem w247 : Paths bank 38 7 333 11 :=
  onePath (lift r82 6 (by decide) w246)
theorem w248 : Paths bank 37 7 349 11 :=
  onePath (lift r77 6 (by decide) w247)
theorem w249 : Paths bank 36 5 365 11 :=
  onePath (lift r76 4 (by decide) w248)
theorem w250 : Paths bank 6 6 381 11 :=
  onePath (lift r21 4 (by decide) w249)
theorem w251 : Paths bank 38 5 397 11 :=
  onePath (lift r82 4 (by decide) w250)
theorem w252 : Paths bank 37 5 413 11 :=
  onePath (lift r77 4 (by decide) w251)
theorem w253 : Paths bank 36 3 429 11 :=
  onePath (lift r76 2 (by decide) w252)
theorem w254 : Paths bank 6 4 445 11 :=
  onePath (lift r21 2 (by decide) w253)
theorem w255 : Paths bank 5 4 461 11 :=
  onePath (lift r17 3 (by decide) w254)
theorem w256 : Paths bank 38 12 237 3 :=
  onePath (lift r82 11 (by decide) w169)
theorem w257 : Paths bank 74 12 239 1 :=
  onePath (lift r116 11 (by decide) w183)
theorem w258 : Paths bank 140 12 241 4 :=
  onePath (lift r140 9 (by decide) w191)
theorem w259 : Paths bank 37 12 253 8 :=
  forget (insert (lift r80 11 (by decide) w258)
    (insert (lift r79 11 (by decide) w257)
    (single (lift r77 11 (by decide) w256)) (by decide)) (by decide))
theorem w260 : Paths bank 36 10 269 8 :=
  onePath (lift r76 9 (by decide) w259)
theorem w261 : Paths bank 374 10 259 16 :=
  forget (insert (lift r149 9 (by decide) w209)
    (single (lift r148 9 (by decide) w207)) (by decide))
theorem w262 : Paths bank 373 10 273 16 :=
  onePath (lift r146 9 (by decide) w261)
theorem w263 : Paths bank 6 11 285 24 :=
  forget (insert (lift r25 9 (by decide) w262)
    (single (lift r21 9 (by decide) w260)) (by decide))
theorem w264 : Paths bank 38 10 301 24 :=
  onePath (lift r82 9 (by decide) w263)
theorem w265 : Paths bank 37 10 317 24 :=
  onePath (lift r77 9 (by decide) w264)
theorem w266 : Paths bank 36 8 333 24 :=
  onePath (lift r76 7 (by decide) w265)
theorem w267 : Paths bank 6 9 349 24 :=
  onePath (lift r21 7 (by decide) w266)
theorem w268 : Paths bank 38 8 365 24 :=
  onePath (lift r82 7 (by decide) w267)
theorem w269 : Paths bank 37 8 381 24 :=
  onePath (lift r77 7 (by decide) w268)
theorem w270 : Paths bank 36 6 397 24 :=
  onePath (lift r76 5 (by decide) w269)
theorem w271 : Paths bank 6 7 413 24 :=
  onePath (lift r21 5 (by decide) w270)
theorem w272 : Paths bank 5 7 429 24 :=
  onePath (lift r17 6 (by decide) w271)
theorem w273 : Paths bank 69 11 197 1 :=
  onePath (lift r110 9 (by decide) w148)
theorem w274 : Paths bank 9 14 213 1 :=
  onePath (lift r31 10 (by decide) w273)
theorem w275 : Paths bank 8 14 225 1 :=
  onePath (lift r29 13 (by decide) w274)
theorem w276 : Paths bank 7 13 239 1 :=
  onePath (lift r28 12 (by decide) w275)
theorem w277 : Paths bank 69 9 197 2 :=
  onePath (lift r111 6 (by decide) w71)
theorem w278 : Paths bank 9 12 213 2 :=
  onePath (lift r31 8 (by decide) w277)
theorem w279 : Paths bank 41 12 227 2 :=
  onePath (lift r84 11 (by decide) w278)
theorem w280 : Paths bank 40 13 241 2 :=
  onePath (lift r83 11 (by decide) w279)
theorem w281 : Paths bank 374 13 227 3 :=
  forget (insert (lift r149 12 (by decide) w176)
    (insert (lift r147 12 (by decide) w172)
    (single (lift r148 12 (by decide) w174)) (by decide)) (by decide))
theorem w282 : Paths bank 373 13 241 3 :=
  onePath (lift r146 12 (by decide) w281)
theorem w283 : Paths bank 6 14 253 6 :=
  forget (insert (lift r22 12 (by decide) w280)
    (insert (lift r25 12 (by decide) w282)
    (single (lift r19 12 (by decide) w276)) (by decide)) (by decide))
theorem w284 : Paths bank 38 13 269 6 :=
  onePath (lift r82 12 (by decide) w283)
theorem w285 : Paths bank 143 11 229 4 :=
  forget (insert (lift r144 10 (by decide) w197)
    (insert (lift r142 10 (by decide) w193)
    (single (lift r143 10 (by decide) w195)) (by decide)) (by decide))
theorem w286 : Paths bank 142 11 245 4 :=
  onePath (lift r141 10 (by decide) w285)
theorem w287 : Paths bank 75 13 257 4 :=
  onePath (lift r118 10 (by decide) w286)
theorem w288 : Paths bank 74 13 271 4 :=
  onePath (lift r116 12 (by decide) w287)
theorem w289 : Paths bank 143 9 229 8 :=
  forget (insert (lift r144 8 (by decide) w85)
    (single (lift r143 8 (by decide) w83)) (by decide))
theorem w290 : Paths bank 142 9 245 8 :=
  onePath (lift r141 8 (by decide) w289)
theorem w291 : Paths bank 31 11 259 8 :=
  onePath (lift r68 8 (by decide) w290)
theorem w292 : Paths bank 140 13 273 8 :=
  onePath (lift r140 10 (by decide) w291)
theorem w293 : Paths bank 37 13 285 18 :=
  forget (insert (lift r80 12 (by decide) w292)
    (insert (lift r79 12 (by decide) w288)
    (single (lift r77 12 (by decide) w284)) (by decide)) (by decide))
theorem w294 : Paths bank 36 11 301 18 :=
  onePath (lift r76 10 (by decide) w293)
theorem w295 : Paths bank 61 9 259 16 :=
  forget (insert (lift r109 8 (by decide) w209)
    (single (lift r108 8 (by decide) w207)) (by decide))
theorem w296 : Paths bank 60 11 275 16 :=
  onePath (lift r106 8 (by decide) w295)
theorem w297 : Paths bank 77 10 259 16 :=
  forget (insert (lift r122 9 (by decide) w209)
    (single (lift r121 9 (by decide) w207)) (by decide))
theorem w298 : Paths bank 76 11 275 16 :=
  onePath (lift r119 9 (by decide) w297)
theorem w299 : Paths bank 374 11 291 32 :=
  forget (insert (lift r149 10 (by decide) w298)
    (single (lift r148 10 (by decide) w296)) (by decide))
theorem w300 : Paths bank 373 11 305 32 :=
  onePath (lift r146 10 (by decide) w299)
theorem w301 : Paths bank 6 12 317 50 :=
  forget (insert (lift r25 10 (by decide) w300)
    (single (lift r21 10 (by decide) w294)) (by decide))
theorem w302 : Paths bank 38 11 333 50 :=
  onePath (lift r82 10 (by decide) w301)
theorem w303 : Paths bank 37 11 349 50 :=
  onePath (lift r77 10 (by decide) w302)
theorem w304 : Paths bank 36 9 365 50 :=
  onePath (lift r76 8 (by decide) w303)
theorem w305 : Paths bank 6 10 381 50 :=
  onePath (lift r21 8 (by decide) w304)
theorem w306 : Paths bank 5 10 397 50 :=
  onePath (lift r17 9 (by decide) w305)
theorem w307 : Paths bank 69 12 229 1 :=
  onePath (lift r111 9 (by decide) w182)
theorem w308 : Paths bank 9 15 245 1 :=
  onePath (lift r31 11 (by decide) w307)
theorem w309 : Paths bank 8 15 257 1 :=
  onePath (lift r29 14 (by decide) w308)
theorem w310 : Paths bank 7 14 271 1 :=
  onePath (lift r28 13 (by decide) w309)
theorem w311 : Paths bank 33 13 197 1 :=
  onePath (lift r70 12 (by decide) w160)
theorem w312 : Paths bank 32 15 213 1 :=
  onePath (lift r69 12 (by decide) w311)
theorem w313 : Paths bank 75 16 225 1 :=
  onePath (lift r117 14 (by decide) w312)
theorem w314 : Paths bank 74 16 239 1 :=
  onePath (lift r116 15 (by decide) w313)
theorem w315 : Paths bank 33 11 197 1 :=
  onePath (lift r70 10 (by decide) w164)
theorem w316 : Paths bank 32 13 213 1 :=
  onePath (lift r69 10 (by decide) w315)
theorem w317 : Paths bank 143 12 197 1 :=
  onePath (lift r142 11 (by decide) w55)
theorem w318 : Paths bank 142 12 213 1 :=
  onePath (lift r141 11 (by decide) w317)
theorem w319 : Paths bank 31 14 227 2 :=
  forget (insert (lift r67 12 (by decide) w316)
    (single (lift r68 11 (by decide) w318)) (by decide))
theorem w320 : Paths bank 140 16 241 2 :=
  onePath (lift r140 13 (by decide) w319)
theorem w321 : Paths bank 37 16 253 3 :=
  forget (insert (lift r80 15 (by decide) w320)
    (single (lift r79 15 (by decide) w314)) (by decide))
theorem w322 : Paths bank 36 14 269 3 :=
  onePath (lift r76 13 (by decide) w321)
theorem w323 : Paths bank 69 10 229 4 :=
  onePath (lift r111 7 (by decide) w190)
theorem w324 : Paths bank 9 13 245 4 :=
  onePath (lift r31 9 (by decide) w323)
theorem w325 : Paths bank 41 13 259 4 :=
  onePath (lift r84 12 (by decide) w324)
theorem w326 : Paths bank 40 14 273 4 :=
  onePath (lift r83 12 (by decide) w325)
theorem w327 : Paths bank 31 12 227 1 :=
  onePath (lift r68 9 (by decide) w182)
theorem w328 : Paths bank 30 14 243 1 :=
  onePath (lift r66 11 (by decide) w327)
theorem w329 : Paths bank 61 12 227 3 :=
  forget (insert (lift r109 11 (by decide) w176)
    (insert (lift r107 11 (by decide) w172)
    (single (lift r108 11 (by decide) w174)) (by decide)) (by decide))
theorem w330 : Paths bank 60 14 243 3 :=
  onePath (lift r106 11 (by decide) w329)
theorem w331 : Paths bank 77 13 227 3 :=
  forget (insert (lift r122 12 (by decide) w176)
    (insert (lift r120 12 (by decide) w172)
    (single (lift r121 12 (by decide) w174)) (by decide)) (by decide))
theorem w332 : Paths bank 76 14 243 3 :=
  onePath (lift r119 12 (by decide) w331)
theorem w333 : Paths bank 374 14 259 7 :=
  forget (insert (lift r149 13 (by decide) w332)
    (insert (lift r147 13 (by decide) w328)
    (single (lift r148 13 (by decide) w330)) (by decide)) (by decide))
theorem w334 : Paths bank 373 14 273 7 :=
  onePath (lift r146 13 (by decide) w333)
theorem w335 : Paths bank 6 15 285 15 :=
  forget (insert (lift r22 13 (by decide) w326)
    (insert (lift r25 13 (by decide) w334)
    (insert (lift r19 13 (by decide) w310)
    (single (lift r21 13 (by decide) w322)) (by decide)) (by decide)) (by decide))
theorem w336 : Paths bank 38 14 301 15 :=
  onePath (lift r82 13 (by decide) w335)
theorem w337 : Paths bank 143 12 261 12 :=
  forget (insert (lift r144 11 (by decide) w201)
    (insert (lift r142 11 (by decide) w192)
    (single (lift r143 11 (by decide) w199)) (by decide)) (by decide))
theorem w338 : Paths bank 142 12 277 12 :=
  onePath (lift r141 11 (by decide) w337)
theorem w339 : Paths bank 75 14 289 12 :=
  onePath (lift r118 11 (by decide) w338)
theorem w340 : Paths bank 74 14 303 12 :=
  onePath (lift r116 13 (by decide) w339)
theorem w341 : Paths bank 143 10 261 16 :=
  forget (insert (lift r144 9 (by decide) w209)
    (single (lift r143 9 (by decide) w207)) (by decide))
theorem w342 : Paths bank 142 10 277 16 :=
  onePath (lift r141 9 (by decide) w341)
theorem w343 : Paths bank 31 12 291 16 :=
  onePath (lift r68 9 (by decide) w342)
theorem w344 : Paths bank 140 14 305 16 :=
  onePath (lift r140 11 (by decide) w343)
theorem w345 : Paths bank 37 14 317 43 :=
  forget (insert (lift r80 13 (by decide) w344)
    (insert (lift r79 13 (by decide) w340)
    (single (lift r77 13 (by decide) w336)) (by decide)) (by decide))
theorem w346 : Paths bank 36 12 333 43 :=
  onePath (lift r76 11 (by decide) w345)
theorem w347 : Paths bank 61 10 291 32 :=
  forget (insert (lift r109 9 (by decide) w298)
    (single (lift r108 9 (by decide) w296)) (by decide))
theorem w348 : Paths bank 60 12 307 32 :=
  onePath (lift r106 9 (by decide) w347)
theorem w349 : Paths bank 77 11 291 32 :=
  forget (insert (lift r122 10 (by decide) w298)
    (single (lift r121 10 (by decide) w296)) (by decide))
theorem w350 : Paths bank 76 12 307 32 :=
  onePath (lift r119 10 (by decide) w349)
theorem w351 : Paths bank 374 12 323 64 :=
  forget (insert (lift r149 11 (by decide) w350)
    (single (lift r148 11 (by decide) w348)) (by decide))
theorem w352 : Paths bank 373 12 337 64 :=
  onePath (lift r146 11 (by decide) w351)
theorem w353 : Paths bank 6 13 349 107 :=
  forget (insert (lift r25 11 (by decide) w352)
    (single (lift r21 11 (by decide) w346)) (by decide))
theorem w354 : Paths bank 5 13 365 107 :=
  onePath (lift r17 12 (by decide) w353)
theorem w355 : Paths bank 69 13 261 4 :=
  onePath (lift r111 10 (by decide) w286)
theorem w356 : Paths bank 9 16 277 4 :=
  onePath (lift r31 12 (by decide) w355)
theorem w357 : Paths bank 8 16 289 4 :=
  onePath (lift r29 15 (by decide) w356)
theorem w358 : Paths bank 7 15 303 4 :=
  onePath (lift r28 14 (by decide) w357)
theorem w359 : Paths bank 33 14 229 1 :=
  onePath (lift r70 13 (by decide) w274)
theorem w360 : Paths bank 32 16 245 1 :=
  onePath (lift r69 13 (by decide) w359)
theorem w361 : Paths bank 75 17 257 1 :=
  onePath (lift r117 15 (by decide) w360)
theorem w362 : Paths bank 74 17 271 1 :=
  onePath (lift r116 16 (by decide) w361)
theorem w363 : Paths bank 33 12 229 2 :=
  onePath (lift r70 11 (by decide) w278)
theorem w364 : Paths bank 32 14 245 2 :=
  onePath (lift r69 11 (by decide) w363)
theorem w365 : Paths bank 143 13 229 3 :=
  forget (insert (lift r144 12 (by decide) w176)
    (insert (lift r142 12 (by decide) w172)
    (single (lift r143 12 (by decide) w174)) (by decide)) (by decide))
theorem w366 : Paths bank 142 13 245 3 :=
  onePath (lift r141 12 (by decide) w365)
theorem w367 : Paths bank 31 15 259 5 :=
  forget (insert (lift r67 13 (by decide) w364)
    (single (lift r68 12 (by decide) w366)) (by decide))
theorem w368 : Paths bank 140 17 273 5 :=
  onePath (lift r140 14 (by decide) w367)
theorem w369 : Paths bank 37 17 285 6 :=
  forget (insert (lift r80 16 (by decide) w368)
    (single (lift r79 16 (by decide) w362)) (by decide))
theorem w370 : Paths bank 36 15 301 6 :=
  onePath (lift r76 14 (by decide) w369)
theorem w371 : Paths bank 69 11 261 8 :=
  onePath (lift r111 8 (by decide) w290)
theorem w372 : Paths bank 9 14 277 8 :=
  onePath (lift r31 10 (by decide) w371)
theorem w373 : Paths bank 41 14 291 8 :=
  onePath (lift r84 13 (by decide) w372)
theorem w374 : Paths bank 40 15 305 8 :=
  onePath (lift r83 13 (by decide) w373)
theorem w375 : Paths bank 31 13 259 4 :=
  onePath (lift r68 10 (by decide) w286)
theorem w376 : Paths bank 30 15 275 4 :=
  onePath (lift r66 12 (by decide) w375)
theorem w377 : Paths bank 61 13 259 7 :=
  forget (insert (lift r109 12 (by decide) w332)
    (insert (lift r107 12 (by decide) w328)
    (single (lift r108 12 (by decide) w330)) (by decide)) (by decide))
theorem w378 : Paths bank 60 15 275 7 :=
  onePath (lift r106 12 (by decide) w377)
theorem w379 : Paths bank 77 14 259 7 :=
  forget (insert (lift r122 13 (by decide) w332)
    (insert (lift r120 13 (by decide) w328)
    (single (lift r121 13 (by decide) w330)) (by decide)) (by decide))
theorem w380 : Paths bank 76 15 275 7 :=
  onePath (lift r119 13 (by decide) w379)
theorem w381 : Paths bank 374 15 291 18 :=
  forget (insert (lift r149 14 (by decide) w380)
    (insert (lift r147 14 (by decide) w376)
    (single (lift r148 14 (by decide) w378)) (by decide)) (by decide))
theorem w382 : Paths bank 373 15 305 18 :=
  onePath (lift r146 14 (by decide) w381)
theorem w383 : Paths bank 6 16 317 36 :=
  forget (insert (lift r22 14 (by decide) w374)
    (insert (lift r25 14 (by decide) w382)
    (insert (lift r19 14 (by decide) w358)
    (single (lift r21 14 (by decide) w370)) (by decide)) (by decide)) (by decide))
theorem w384 : Paths bank 5 16 333 36 :=
  onePath (lift r17 15 (by decide) w383)
theorem w385 : Paths bank 69 16 229 1 :=
  onePath (lift r110 14 (by decide) w312)
theorem w386 : Paths bank 9 19 245 1 :=
  onePath (lift r31 15 (by decide) w385)
theorem w387 : Paths bank 8 19 257 1 :=
  onePath (lift r29 18 (by decide) w386)
theorem w388 : Paths bank 7 18 271 1 :=
  onePath (lift r28 17 (by decide) w387)
theorem w389 : Paths bank 69 14 229 2 :=
  forget (insert (lift r110 12 (by decide) w316)
    (single (lift r111 11 (by decide) w318)) (by decide))
theorem w390 : Paths bank 9 17 245 2 :=
  onePath (lift r31 13 (by decide) w389)
theorem w391 : Paths bank 41 17 259 2 :=
  onePath (lift r84 16 (by decide) w390)
theorem w392 : Paths bank 40 18 273 2 :=
  onePath (lift r83 16 (by decide) w391)
theorem w393 : Paths bank 31 16 227 1 :=
  onePath (lift r67 14 (by decide) w312)
theorem w394 : Paths bank 30 18 243 1 :=
  onePath (lift r66 15 (by decide) w393)
theorem w395 : Paths bank 374 18 259 1 :=
  onePath (lift r147 17 (by decide) w394)
theorem w396 : Paths bank 373 18 273 1 :=
  onePath (lift r146 17 (by decide) w395)
theorem w397 : Paths bank 6 19 285 4 :=
  forget (insert (lift r22 17 (by decide) w392)
    (insert (lift r25 17 (by decide) w396)
    (single (lift r19 17 (by decide) w388)) (by decide)) (by decide))
theorem w398 : Paths bank 5 19 301 4 :=
  onePath (lift r17 18 (by decide) w397)
theorem w399 : Paths bank 31 17 259 1 :=
  onePath (lift r67 15 (by decide) w360)
theorem w400 : Paths bank 30 19 275 1 :=
  onePath (lift r66 16 (by decide) w399)
theorem w401 : Paths bank 61 17 259 1 :=
  onePath (lift r107 16 (by decide) w394)
theorem w402 : Paths bank 60 19 275 1 :=
  onePath (lift r106 16 (by decide) w401)
theorem w403 : Paths bank 77 18 259 1 :=
  onePath (lift r120 17 (by decide) w394)
theorem w404 : Paths bank 76 19 275 1 :=
  onePath (lift r119 17 (by decide) w403)
theorem w405 : Paths bank 59 18 289 3 :=
  forget (insert (lift r105 17 (by decide) w404)
    (insert (lift r103 17 (by decide) w400)
    (single (lift r104 17 (by decide) w402)) (by decide)) (by decide))
theorem w406 : Paths bank 58 19 303 3 :=
  onePath (lift r102 17 (by decide) w405)
theorem w407 : Paths bank 71 19 289 3 :=
  forget (insert (lift r115 18 (by decide) w404)
    (insert (lift r113 18 (by decide) w400)
    (single (lift r114 18 (by decide) w402)) (by decide)) (by decide))
theorem w408 : Paths bank 70 19 303 3 :=
  onePath (lift r112 18 (by decide) w407)
theorem w409 : Paths bank 33 15 261 1 :=
  onePath (lift r70 14 (by decide) w308)
theorem w410 : Paths bank 32 17 277 1 :=
  onePath (lift r69 14 (by decide) w409)
theorem w411 : Paths bank 30 16 243 2 :=
  onePath (lift r66 13 (by decide) w319)
theorem w412 : Paths bank 143 16 261 2 :=
  onePath (lift r142 15 (by decide) w411)
theorem w413 : Paths bank 142 16 277 2 :=
  onePath (lift r141 15 (by decide) w412)
theorem w414 : Paths bank 75 18 289 3 :=
  forget (insert (lift r117 16 (by decide) w410)
    (single (lift r118 15 (by decide) w413)) (by decide))
theorem w415 : Paths bank 377 19 303 3 :=
  onePath (lift r150 17 (by decide) w414)
theorem w416 : Paths bank 16 18 315 13 :=
  forget (insert (lift r47 17 (by decide) w408)
    (insert (lift r50 17 (by decide) w415)
    (insert (lift r46 17 (by decide) w406)
    (single (lift r38 17 (by decide) w398)) (by decide)) (by decide)) (by decide))
theorem w417 : Paths bank 15 16 331 13 :=
  onePath (lift r37 15 (by decide) w416)
theorem w418 : Paths bank 4 19 315 13 :=
  forget (insert (lift r13 18 (by decide) w408)
    (insert (lift r16 18 (by decide) w415)
    (insert (lift r12 18 (by decide) w406)
    (single (lift r4 18 (by decide) w398)) (by decide)) (by decide)) (by decide))
theorem w419 : Paths bank 21 16 331 13 :=
  onePath (lift r56 15 (by decide) w418)
theorem w420 : Paths bank 33 13 261 4 :=
  onePath (lift r70 12 (by decide) w324)
theorem w421 : Paths bank 32 15 277 4 :=
  onePath (lift r69 12 (by decide) w420)
theorem w422 : Paths bank 143 14 261 7 :=
  forget (insert (lift r144 13 (by decide) w332)
    (insert (lift r142 13 (by decide) w328)
    (single (lift r143 13 (by decide) w330)) (by decide)) (by decide))
theorem w423 : Paths bank 142 14 277 7 :=
  onePath (lift r141 13 (by decide) w422)
theorem w424 : Paths bank 31 16 291 11 :=
  forget (insert (lift r67 14 (by decide) w421)
    (single (lift r68 13 (by decide) w423)) (by decide))
theorem w425 : Paths bank 30 18 307 11 :=
  onePath (lift r66 15 (by decide) w424)
theorem w426 : Paths bank 30 17 275 5 :=
  onePath (lift r66 14 (by decide) w367)
theorem w427 : Paths bank 61 15 259 2 :=
  onePath (lift r107 14 (by decide) w411)
theorem w428 : Paths bank 60 17 275 2 :=
  onePath (lift r106 14 (by decide) w427)
theorem w429 : Paths bank 77 16 259 2 :=
  onePath (lift r120 15 (by decide) w411)
theorem w430 : Paths bank 76 17 275 2 :=
  onePath (lift r119 15 (by decide) w429)
theorem w431 : Paths bank 61 16 291 9 :=
  forget (insert (lift r109 15 (by decide) w430)
    (insert (lift r107 15 (by decide) w426)
    (single (lift r108 15 (by decide) w428)) (by decide)) (by decide))
theorem w432 : Paths bank 60 18 307 9 :=
  onePath (lift r106 15 (by decide) w431)
theorem w433 : Paths bank 77 17 291 9 :=
  forget (insert (lift r122 16 (by decide) w430)
    (insert (lift r120 16 (by decide) w426)
    (single (lift r121 16 (by decide) w428)) (by decide)) (by decide))
theorem w434 : Paths bank 76 18 307 9 :=
  onePath (lift r119 16 (by decide) w433)
theorem w435 : Paths bank 29 17 319 29 :=
  forget (insert (lift r65 16 (by decide) w434)
    (insert (lift r63 16 (by decide) w425)
    (single (lift r64 16 (by decide) w432)) (by decide)) (by decide))
theorem w436 : Paths bank 28 16 333 29 :=
  onePath (lift r62 15 (by decide) w435)
theorem w437 : Paths bank 35 18 319 29 :=
  forget (insert (lift r74 17 (by decide) w434)
    (insert (lift r72 17 (by decide) w425)
    (single (lift r73 17 (by decide) w432)) (by decide)) (by decide))
theorem w438 : Paths bank 34 16 333 29 :=
  onePath (lift r71 15 (by decide) w437)
theorem w439 : Paths bank 31 14 291 12 :=
  onePath (lift r68 11 (by decide) w338)
theorem w440 : Paths bank 30 16 307 12 :=
  onePath (lift r66 13 (by decide) w439)
theorem w441 : Paths bank 61 14 291 18 :=
  forget (insert (lift r109 13 (by decide) w380)
    (insert (lift r107 13 (by decide) w376)
    (single (lift r108 13 (by decide) w378)) (by decide)) (by decide))
theorem w442 : Paths bank 60 16 307 18 :=
  onePath (lift r106 13 (by decide) w441)
theorem w443 : Paths bank 77 15 291 18 :=
  forget (insert (lift r122 14 (by decide) w380)
    (insert (lift r120 14 (by decide) w376)
    (single (lift r121 14 (by decide) w378)) (by decide)) (by decide))
theorem w444 : Paths bank 76 16 307 18 :=
  onePath (lift r119 14 (by decide) w443)
theorem w445 : Paths bank 59 15 321 48 :=
  forget (insert (lift r105 14 (by decide) w444)
    (insert (lift r103 14 (by decide) w440)
    (single (lift r104 14 (by decide) w442)) (by decide)) (by decide))
theorem w446 : Paths bank 58 16 335 48 :=
  onePath (lift r102 14 (by decide) w445)
theorem w447 : Paths bank 71 16 321 48 :=
  forget (insert (lift r115 15 (by decide) w444)
    (insert (lift r113 15 (by decide) w440)
    (single (lift r114 15 (by decide) w442)) (by decide)) (by decide))
theorem w448 : Paths bank 70 16 335 48 :=
  onePath (lift r112 15 (by decide) w447)
theorem w449 : Paths bank 30 13 275 8 :=
  onePath (lift r66 10 (by decide) w291)
theorem w450 : Paths bank 61 11 259 12 :=
  forget (insert (lift r109 10 (by decide) w201)
    (insert (lift r107 10 (by decide) w192)
    (single (lift r108 10 (by decide) w199)) (by decide)) (by decide))
theorem w451 : Paths bank 60 13 275 12 :=
  onePath (lift r106 10 (by decide) w450)
theorem w452 : Paths bank 77 12 259 12 :=
  forget (insert (lift r122 11 (by decide) w201)
    (insert (lift r120 11 (by decide) w192)
    (single (lift r121 11 (by decide) w199)) (by decide)) (by decide))
theorem w453 : Paths bank 76 13 275 12 :=
  onePath (lift r119 11 (by decide) w452)
theorem w454 : Paths bank 143 13 293 32 :=
  forget (insert (lift r144 12 (by decide) w453)
    (insert (lift r142 12 (by decide) w449)
    (single (lift r143 12 (by decide) w451)) (by decide)) (by decide))
theorem w455 : Paths bank 142 13 309 32 :=
  onePath (lift r141 12 (by decide) w454)
theorem w456 : Paths bank 75 15 321 32 :=
  onePath (lift r118 12 (by decide) w455)
theorem w457 : Paths bank 377 16 335 32 :=
  onePath (lift r150 14 (by decide) w456)
theorem w458 : Paths bank 16 15 347 248 :=
  forget (insert (lift r47 14 (by decide) w448)
    (insert (lift r50 14 (by decide) w457)
    (insert (lift r46 14 (by decide) w446)
    (insert (lift r43 14 (by decide) w438)
    (insert (lift r38 14 (by decide) w384)
    (insert (lift r42 14 (by decide) w436)
    (insert (lift r41 14 (by decide) w419)
    (single (lift r39 14 (by decide) w417)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w459 : Paths bank 15 13 363 248 :=
  onePath (lift r37 12 (by decide) w458)
theorem w460 : Paths bank 4 16 347 248 :=
  forget (insert (lift r13 15 (by decide) w448)
    (insert (lift r16 15 (by decide) w457)
    (insert (lift r12 15 (by decide) w446)
    (insert (lift r9 15 (by decide) w438)
    (insert (lift r4 15 (by decide) w384)
    (insert (lift r8 15 (by decide) w436)
    (insert (lift r7 15 (by decide) w419)
    (single (lift r5 15 (by decide) w417)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w461 : Paths bank 21 13 363 248 :=
  onePath (lift r56 12 (by decide) w460)
theorem w462 : Paths bank 143 11 293 32 :=
  forget (insert (lift r144 10 (by decide) w298)
    (single (lift r143 10 (by decide) w296)) (by decide))
theorem w463 : Paths bank 142 11 309 32 :=
  onePath (lift r141 10 (by decide) w462)
theorem w464 : Paths bank 31 13 323 32 :=
  onePath (lift r68 10 (by decide) w463)
theorem w465 : Paths bank 30 15 339 32 :=
  onePath (lift r66 12 (by decide) w464)
theorem w466 : Paths bank 30 14 307 16 :=
  onePath (lift r66 11 (by decide) w343)
theorem w467 : Paths bank 61 12 291 32 :=
  forget (insert (lift r109 11 (by decide) w453)
    (insert (lift r107 11 (by decide) w449)
    (single (lift r108 11 (by decide) w451)) (by decide)) (by decide))
theorem w468 : Paths bank 60 14 307 32 :=
  onePath (lift r106 11 (by decide) w467)
theorem w469 : Paths bank 77 13 291 32 :=
  forget (insert (lift r122 12 (by decide) w453)
    (insert (lift r120 12 (by decide) w449)
    (single (lift r121 12 (by decide) w451)) (by decide)) (by decide))
theorem w470 : Paths bank 76 14 307 32 :=
  onePath (lift r119 12 (by decide) w469)
theorem w471 : Paths bank 61 13 323 80 :=
  forget (insert (lift r109 12 (by decide) w470)
    (insert (lift r107 12 (by decide) w466)
    (single (lift r108 12 (by decide) w468)) (by decide)) (by decide))
theorem w472 : Paths bank 60 15 339 80 :=
  onePath (lift r106 12 (by decide) w471)
theorem w473 : Paths bank 77 14 323 80 :=
  forget (insert (lift r122 13 (by decide) w470)
    (insert (lift r120 13 (by decide) w466)
    (single (lift r121 13 (by decide) w468)) (by decide)) (by decide))
theorem w474 : Paths bank 76 15 339 80 :=
  onePath (lift r119 13 (by decide) w473)
theorem w475 : Paths bank 29 14 351 192 :=
  forget (insert (lift r65 13 (by decide) w474)
    (insert (lift r63 13 (by decide) w465)
    (single (lift r64 13 (by decide) w472)) (by decide)) (by decide))
theorem w476 : Paths bank 28 13 365 192 :=
  onePath (lift r62 12 (by decide) w475)
theorem w477 : Paths bank 35 15 351 192 :=
  forget (insert (lift r74 14 (by decide) w474)
    (insert (lift r72 14 (by decide) w465)
    (single (lift r73 14 (by decide) w472)) (by decide)) (by decide))
theorem w478 : Paths bank 34 13 365 192 :=
  onePath (lift r71 12 (by decide) w477)
theorem w479 : Paths bank 61 11 323 64 :=
  forget (insert (lift r109 10 (by decide) w350)
    (single (lift r108 10 (by decide) w348)) (by decide))
theorem w480 : Paths bank 60 13 339 64 :=
  onePath (lift r106 10 (by decide) w479)
theorem w481 : Paths bank 77 12 323 64 :=
  forget (insert (lift r122 11 (by decide) w350)
    (single (lift r121 11 (by decide) w348)) (by decide))
theorem w482 : Paths bank 76 13 339 64 :=
  onePath (lift r119 11 (by decide) w481)
theorem w483 : Paths bank 59 12 353 128 :=
  forget (insert (lift r105 11 (by decide) w482)
    (single (lift r104 11 (by decide) w480)) (by decide))
theorem w484 : Paths bank 58 13 367 128 :=
  onePath (lift r102 11 (by decide) w483)
theorem w485 : Paths bank 71 13 353 128 :=
  forget (insert (lift r115 12 (by decide) w482)
    (single (lift r114 12 (by decide) w480)) (by decide))
theorem w486 : Paths bank 70 13 367 128 :=
  onePath (lift r112 12 (by decide) w485)
theorem w487 : Paths bank 16 12 379 1243 :=
  forget (insert (lift r47 11 (by decide) w486)
    (insert (lift r46 11 (by decide) w484)
    (insert (lift r43 11 (by decide) w478)
    (insert (lift r38 11 (by decide) w354)
    (insert (lift r42 11 (by decide) w476)
    (insert (lift r41 11 (by decide) w461)
    (single (lift r39 11 (by decide) w459)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w488 : Paths bank 15 10 395 1243 :=
  onePath (lift r37 9 (by decide) w487)
theorem w489 : Paths bank 4 13 379 1243 :=
  forget (insert (lift r13 12 (by decide) w486)
    (insert (lift r12 12 (by decide) w484)
    (insert (lift r9 12 (by decide) w478)
    (insert (lift r4 12 (by decide) w354)
    (insert (lift r8 12 (by decide) w476)
    (insert (lift r7 12 (by decide) w461)
    (single (lift r5 12 (by decide) w459)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w490 : Paths bank 21 10 395 1243 :=
  onePath (lift r56 9 (by decide) w489)
theorem w491 : Paths bank 16 9 411 2536 :=
  forget (insert (lift r38 8 (by decide) w306)
    (insert (lift r41 8 (by decide) w490)
    (single (lift r39 8 (by decide) w488)) (by decide)) (by decide))
theorem w492 : Paths bank 15 7 427 2536 :=
  onePath (lift r37 6 (by decide) w491)
theorem w493 : Paths bank 4 10 411 2536 :=
  forget (insert (lift r4 9 (by decide) w306)
    (insert (lift r7 9 (by decide) w490)
    (single (lift r5 9 (by decide) w488)) (by decide)) (by decide))
theorem w494 : Paths bank 21 7 427 2536 :=
  onePath (lift r56 6 (by decide) w493)
theorem w495 : Paths bank 16 6 443 5096 :=
  forget (insert (lift r38 5 (by decide) w272)
    (insert (lift r41 5 (by decide) w494)
    (single (lift r39 5 (by decide) w492)) (by decide)) (by decide))
theorem w496 : Paths bank 15 4 459 5096 :=
  onePath (lift r37 3 (by decide) w495)
theorem w497 : Paths bank 4 7 443 5096 :=
  forget (insert (lift r4 6 (by decide) w272)
    (insert (lift r7 6 (by decide) w494)
    (single (lift r5 6 (by decide) w492)) (by decide)) (by decide))
theorem w498 : Paths bank 21 4 459 5096 :=
  onePath (lift r56 3 (by decide) w497)
theorem w499 : Paths bank 16 3 475 10203 :=
  forget (insert (lift r38 2 (by decide) w255)
    (insert (lift r41 2 (by decide) w498)
    (single (lift r39 2 (by decide) w496)) (by decide)) (by decide))
theorem w500 : Paths bank 15 1 491 10203 :=
  onePath (lift r37 0 (by decide) w499)
theorem w501 : Paths bank 4 4 475 10203 :=
  forget (insert (lift r4 3 (by decide) w255)
    (insert (lift r7 3 (by decide) w498)
    (single (lift r5 3 (by decide) w496)) (by decide)) (by decide))
theorem w502 : Paths bank 21 1 491 10203 :=
  onePath (lift r56 0 (by decide) w501)
theorem w503 : Paths bank 4 1 507 20412 :=
  forget (insert (lift r4 0 (by decide) w242)
    (insert (lift r7 0 (by decide) w502)
    (single (lift r5 0 (by decide) w500)) (by decide)) (by decide))
theorem w504 : Paths bank 3 0 523 20412 :=
  onePath (lift r3 0 (by decide) w503)
theorem w505 : Paths bank 2 0 540 20412 :=
  onePath (lift r1 0 (by decide) w504)
theorem w506 : Paths bank 1 0 549 20412 :=
  onePath (lift r0 0 (by decide) w505)

theorem count552 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 552 20412 :=
  every_path hm ext periodic w506

theorem w507 : Paths bank 38 12 365 107 :=
  onePath (lift r82 11 (by decide) w353)
theorem w508 : Paths bank 37 12 381 107 :=
  onePath (lift r77 11 (by decide) w507)
theorem w509 : Paths bank 36 10 397 107 :=
  onePath (lift r76 9 (by decide) w508)
theorem w510 : Paths bank 6 11 413 107 :=
  onePath (lift r21 9 (by decide) w509)
theorem w511 : Paths bank 38 10 429 107 :=
  onePath (lift r82 9 (by decide) w510)
theorem w512 : Paths bank 37 10 445 107 :=
  onePath (lift r77 9 (by decide) w511)
theorem w513 : Paths bank 36 8 461 107 :=
  onePath (lift r76 7 (by decide) w512)
theorem w514 : Paths bank 6 9 477 107 :=
  onePath (lift r21 7 (by decide) w513)
theorem w515 : Paths bank 38 8 493 107 :=
  onePath (lift r82 7 (by decide) w514)
theorem w516 : Paths bank 37 8 509 107 :=
  onePath (lift r77 7 (by decide) w515)
theorem w517 : Paths bank 36 6 525 107 :=
  onePath (lift r76 5 (by decide) w516)
theorem w518 : Paths bank 6 7 541 107 :=
  onePath (lift r21 5 (by decide) w517)
theorem w519 : Paths bank 38 6 557 107 :=
  onePath (lift r82 5 (by decide) w518)
theorem w520 : Paths bank 37 6 573 107 :=
  onePath (lift r77 5 (by decide) w519)
theorem w521 : Paths bank 36 4 589 107 :=
  onePath (lift r76 3 (by decide) w520)
theorem w522 : Paths bank 6 5 605 107 :=
  onePath (lift r21 3 (by decide) w521)
theorem w523 : Paths bank 38 4 621 107 :=
  onePath (lift r82 3 (by decide) w522)
theorem w524 : Paths bank 37 4 637 107 :=
  onePath (lift r77 3 (by decide) w523)
theorem w525 : Paths bank 36 2 653 107 :=
  onePath (lift r76 1 (by decide) w524)
theorem w526 : Paths bank 6 3 669 107 :=
  onePath (lift r21 1 (by decide) w525)
theorem w527 : Paths bank 38 2 685 107 :=
  onePath (lift r82 1 (by decide) w526)
theorem w528 : Paths bank 37 2 701 107 :=
  onePath (lift r77 1 (by decide) w527)
theorem w529 : Paths bank 36 0 717 107 :=
  onePath (lift r75 0 (by decide) w528)
theorem w530 : Paths bank 6 1 733 107 :=
  onePath (lift r20 0 (by decide) w529)
theorem w531 : Paths bank 5 1 749 107 :=
  onePath (lift r17 0 (by decide) w530)
theorem w532 : Paths bank 38 15 333 36 :=
  onePath (lift r82 14 (by decide) w383)
theorem w533 : Paths bank 74 15 335 32 :=
  onePath (lift r116 14 (by decide) w456)
theorem w534 : Paths bank 140 15 337 32 :=
  onePath (lift r140 12 (by decide) w464)
theorem w535 : Paths bank 37 15 349 100 :=
  forget (insert (lift r80 14 (by decide) w534)
    (insert (lift r79 14 (by decide) w533)
    (single (lift r77 14 (by decide) w532)) (by decide)) (by decide))
theorem w536 : Paths bank 36 13 365 100 :=
  onePath (lift r76 12 (by decide) w535)
theorem w537 : Paths bank 374 13 355 128 :=
  forget (insert (lift r149 12 (by decide) w482)
    (single (lift r148 12 (by decide) w480)) (by decide))
theorem w538 : Paths bank 373 13 369 128 :=
  onePath (lift r146 12 (by decide) w537)
theorem w539 : Paths bank 6 14 381 228 :=
  forget (insert (lift r25 12 (by decide) w538)
    (single (lift r21 12 (by decide) w536)) (by decide))
theorem w540 : Paths bank 38 13 397 228 :=
  onePath (lift r82 12 (by decide) w539)
theorem w541 : Paths bank 37 13 413 228 :=
  onePath (lift r77 12 (by decide) w540)
theorem w542 : Paths bank 36 11 429 228 :=
  onePath (lift r76 10 (by decide) w541)
theorem w543 : Paths bank 6 12 445 228 :=
  onePath (lift r21 10 (by decide) w542)
theorem w544 : Paths bank 38 11 461 228 :=
  onePath (lift r82 10 (by decide) w543)
theorem w545 : Paths bank 37 11 477 228 :=
  onePath (lift r77 10 (by decide) w544)
theorem w546 : Paths bank 36 9 493 228 :=
  onePath (lift r76 8 (by decide) w545)
theorem w547 : Paths bank 6 10 509 228 :=
  onePath (lift r21 8 (by decide) w546)
theorem w548 : Paths bank 38 9 525 228 :=
  onePath (lift r82 8 (by decide) w547)
theorem w549 : Paths bank 37 9 541 228 :=
  onePath (lift r77 8 (by decide) w548)
theorem w550 : Paths bank 36 7 557 228 :=
  onePath (lift r76 6 (by decide) w549)
theorem w551 : Paths bank 6 8 573 228 :=
  onePath (lift r21 6 (by decide) w550)
theorem w552 : Paths bank 38 7 589 228 :=
  onePath (lift r82 6 (by decide) w551)
theorem w553 : Paths bank 37 7 605 228 :=
  onePath (lift r77 6 (by decide) w552)
theorem w554 : Paths bank 36 5 621 228 :=
  onePath (lift r76 4 (by decide) w553)
theorem w555 : Paths bank 6 6 637 228 :=
  onePath (lift r21 4 (by decide) w554)
theorem w556 : Paths bank 38 5 653 228 :=
  onePath (lift r82 4 (by decide) w555)
theorem w557 : Paths bank 37 5 669 228 :=
  onePath (lift r77 4 (by decide) w556)
theorem w558 : Paths bank 36 3 685 228 :=
  onePath (lift r76 2 (by decide) w557)
theorem w559 : Paths bank 6 4 701 228 :=
  onePath (lift r21 2 (by decide) w558)
theorem w560 : Paths bank 5 4 717 228 :=
  onePath (lift r17 3 (by decide) w559)
theorem w561 : Paths bank 69 14 293 12 :=
  onePath (lift r111 11 (by decide) w338)
theorem w562 : Paths bank 9 17 309 12 :=
  onePath (lift r31 13 (by decide) w561)
theorem w563 : Paths bank 8 17 321 12 :=
  onePath (lift r29 16 (by decide) w562)
theorem w564 : Paths bank 7 16 335 12 :=
  onePath (lift r28 15 (by decide) w563)
theorem w565 : Paths bank 38 18 301 4 :=
  onePath (lift r82 17 (by decide) w397)
theorem w566 : Paths bank 74 18 303 3 :=
  onePath (lift r116 17 (by decide) w414)
theorem w567 : Paths bank 140 18 305 11 :=
  onePath (lift r140 15 (by decide) w424)
theorem w568 : Paths bank 37 18 317 18 :=
  forget (insert (lift r80 17 (by decide) w567)
    (insert (lift r79 17 (by decide) w566)
    (single (lift r77 17 (by decide) w565)) (by decide)) (by decide))
theorem w569 : Paths bank 36 16 333 18 :=
  onePath (lift r76 15 (by decide) w568)
theorem w570 : Paths bank 69 12 293 16 :=
  onePath (lift r111 9 (by decide) w342)
theorem w571 : Paths bank 9 15 309 16 :=
  onePath (lift r31 11 (by decide) w570)
theorem w572 : Paths bank 41 15 323 16 :=
  onePath (lift r84 14 (by decide) w571)
theorem w573 : Paths bank 40 16 337 16 :=
  onePath (lift r83 14 (by decide) w572)
theorem w574 : Paths bank 374 16 323 48 :=
  forget (insert (lift r149 15 (by decide) w444)
    (insert (lift r147 15 (by decide) w440)
    (single (lift r148 15 (by decide) w442)) (by decide)) (by decide))
theorem w575 : Paths bank 373 16 337 48 :=
  onePath (lift r146 15 (by decide) w574)
theorem w576 : Paths bank 6 17 349 94 :=
  forget (insert (lift r22 15 (by decide) w573)
    (insert (lift r25 15 (by decide) w575)
    (insert (lift r19 15 (by decide) w564)
    (single (lift r21 15 (by decide) w569)) (by decide)) (by decide)) (by decide))
theorem w577 : Paths bank 38 16 365 94 :=
  onePath (lift r82 15 (by decide) w576)
theorem w578 : Paths bank 143 14 325 80 :=
  forget (insert (lift r144 13 (by decide) w470)
    (insert (lift r142 13 (by decide) w466)
    (single (lift r143 13 (by decide) w468)) (by decide)) (by decide))
theorem w579 : Paths bank 142 14 341 80 :=
  onePath (lift r141 13 (by decide) w578)
theorem w580 : Paths bank 75 16 353 80 :=
  onePath (lift r118 13 (by decide) w579)
theorem w581 : Paths bank 74 16 367 80 :=
  onePath (lift r116 15 (by decide) w580)
theorem w582 : Paths bank 143 12 325 64 :=
  forget (insert (lift r144 11 (by decide) w350)
    (single (lift r143 11 (by decide) w348)) (by decide))
theorem w583 : Paths bank 142 12 341 64 :=
  onePath (lift r141 11 (by decide) w582)
theorem w584 : Paths bank 31 14 355 64 :=
  onePath (lift r68 11 (by decide) w583)
theorem w585 : Paths bank 140 16 369 64 :=
  onePath (lift r140 13 (by decide) w584)
theorem w586 : Paths bank 37 16 381 238 :=
  forget (insert (lift r80 15 (by decide) w585)
    (insert (lift r79 15 (by decide) w581)
    (single (lift r77 15 (by decide) w577)) (by decide)) (by decide))
theorem w587 : Paths bank 36 14 397 238 :=
  onePath (lift r76 13 (by decide) w586)
theorem w588 : Paths bank 61 12 355 128 :=
  forget (insert (lift r109 11 (by decide) w482)
    (single (lift r108 11 (by decide) w480)) (by decide))
theorem w589 : Paths bank 60 14 371 128 :=
  onePath (lift r106 11 (by decide) w588)
theorem w590 : Paths bank 77 13 355 128 :=
  forget (insert (lift r122 12 (by decide) w482)
    (single (lift r121 12 (by decide) w480)) (by decide))
theorem w591 : Paths bank 76 14 371 128 :=
  onePath (lift r119 12 (by decide) w590)
theorem w592 : Paths bank 374 14 387 256 :=
  forget (insert (lift r149 13 (by decide) w591)
    (single (lift r148 13 (by decide) w589)) (by decide))
theorem w593 : Paths bank 373 14 401 256 :=
  onePath (lift r146 13 (by decide) w592)
theorem w594 : Paths bank 6 15 413 494 :=
  forget (insert (lift r25 13 (by decide) w593)
    (single (lift r21 13 (by decide) w587)) (by decide))
theorem w595 : Paths bank 38 14 429 494 :=
  onePath (lift r82 13 (by decide) w594)
theorem w596 : Paths bank 37 14 445 494 :=
  onePath (lift r77 13 (by decide) w595)
theorem w597 : Paths bank 36 12 461 494 :=
  onePath (lift r76 11 (by decide) w596)
theorem w598 : Paths bank 6 13 477 494 :=
  onePath (lift r21 11 (by decide) w597)
theorem w599 : Paths bank 38 12 493 494 :=
  onePath (lift r82 11 (by decide) w598)
theorem w600 : Paths bank 37 12 509 494 :=
  onePath (lift r77 11 (by decide) w599)
theorem w601 : Paths bank 36 10 525 494 :=
  onePath (lift r76 9 (by decide) w600)
theorem w602 : Paths bank 6 11 541 494 :=
  onePath (lift r21 9 (by decide) w601)
theorem w603 : Paths bank 38 10 557 494 :=
  onePath (lift r82 9 (by decide) w602)
theorem w604 : Paths bank 37 10 573 494 :=
  onePath (lift r77 9 (by decide) w603)
theorem w605 : Paths bank 36 8 589 494 :=
  onePath (lift r76 7 (by decide) w604)
theorem w606 : Paths bank 6 9 605 494 :=
  onePath (lift r21 7 (by decide) w605)
theorem w607 : Paths bank 38 8 621 494 :=
  onePath (lift r82 7 (by decide) w606)
theorem w608 : Paths bank 37 8 637 494 :=
  onePath (lift r77 7 (by decide) w607)
theorem w609 : Paths bank 36 6 653 494 :=
  onePath (lift r76 5 (by decide) w608)
theorem w610 : Paths bank 6 7 669 494 :=
  onePath (lift r21 5 (by decide) w609)
theorem w611 : Paths bank 5 7 685 494 :=
  onePath (lift r17 6 (by decide) w610)
theorem w612 : Paths bank 69 15 325 32 :=
  onePath (lift r111 12 (by decide) w455)
theorem w613 : Paths bank 9 18 341 32 :=
  onePath (lift r31 14 (by decide) w612)
theorem w614 : Paths bank 8 18 353 32 :=
  onePath (lift r29 17 (by decide) w613)
theorem w615 : Paths bank 7 17 367 32 :=
  onePath (lift r28 16 (by decide) w614)
theorem w616 : Paths bank 69 17 261 1 :=
  onePath (lift r110 15 (by decide) w360)
theorem w617 : Paths bank 9 20 277 1 :=
  onePath (lift r31 16 (by decide) w616)
theorem w618 : Paths bank 8 20 289 1 :=
  onePath (lift r29 19 (by decide) w617)
theorem w619 : Paths bank 7 19 303 1 :=
  onePath (lift r28 18 (by decide) w618)
theorem w620 : Paths bank 69 15 261 5 :=
  forget (insert (lift r110 13 (by decide) w364)
    (single (lift r111 12 (by decide) w366)) (by decide))
theorem w621 : Paths bank 9 18 277 5 :=
  onePath (lift r31 14 (by decide) w620)
theorem w622 : Paths bank 41 18 291 5 :=
  onePath (lift r84 17 (by decide) w621)
theorem w623 : Paths bank 40 19 305 5 :=
  onePath (lift r83 17 (by decide) w622)
theorem w624 : Paths bank 374 19 291 3 :=
  forget (insert (lift r149 18 (by decide) w404)
    (insert (lift r147 18 (by decide) w400)
    (single (lift r148 18 (by decide) w402)) (by decide)) (by decide))
theorem w625 : Paths bank 373 19 305 3 :=
  onePath (lift r146 18 (by decide) w624)
theorem w626 : Paths bank 6 20 317 9 :=
  forget (insert (lift r22 18 (by decide) w623)
    (insert (lift r25 18 (by decide) w625)
    (single (lift r19 18 (by decide) w619)) (by decide)) (by decide))
theorem w627 : Paths bank 38 19 333 9 :=
  onePath (lift r82 18 (by decide) w626)
theorem w628 : Paths bank 33 16 293 4 :=
  onePath (lift r70 15 (by decide) w356)
theorem w629 : Paths bank 32 18 309 4 :=
  onePath (lift r69 15 (by decide) w628)
theorem w630 : Paths bank 143 17 293 9 :=
  forget (insert (lift r144 16 (by decide) w430)
    (insert (lift r142 16 (by decide) w426)
    (single (lift r143 16 (by decide) w428)) (by decide)) (by decide))
theorem w631 : Paths bank 142 17 309 9 :=
  onePath (lift r141 16 (by decide) w630)
theorem w632 : Paths bank 75 19 321 13 :=
  forget (insert (lift r117 17 (by decide) w629)
    (single (lift r118 16 (by decide) w631)) (by decide))
theorem w633 : Paths bank 74 19 335 13 :=
  onePath (lift r116 18 (by decide) w632)
theorem w634 : Paths bank 33 14 293 8 :=
  onePath (lift r70 13 (by decide) w372)
theorem w635 : Paths bank 32 16 309 8 :=
  onePath (lift r69 13 (by decide) w634)
theorem w636 : Paths bank 143 15 293 18 :=
  forget (insert (lift r144 14 (by decide) w380)
    (insert (lift r142 14 (by decide) w376)
    (single (lift r143 14 (by decide) w378)) (by decide)) (by decide))
theorem w637 : Paths bank 142 15 309 18 :=
  onePath (lift r141 14 (by decide) w636)
theorem w638 : Paths bank 31 17 323 26 :=
  forget (insert (lift r67 15 (by decide) w635)
    (single (lift r68 14 (by decide) w637)) (by decide))
theorem w639 : Paths bank 140 19 337 26 :=
  onePath (lift r140 16 (by decide) w638)
theorem w640 : Paths bank 37 19 349 48 :=
  forget (insert (lift r80 18 (by decide) w639)
    (insert (lift r79 18 (by decide) w633)
    (single (lift r77 18 (by decide) w627)) (by decide)) (by decide))
theorem w641 : Paths bank 36 17 365 48 :=
  onePath (lift r76 16 (by decide) w640)
theorem w642 : Paths bank 69 13 325 32 :=
  onePath (lift r111 10 (by decide) w463)
theorem w643 : Paths bank 9 16 341 32 :=
  onePath (lift r31 12 (by decide) w642)
theorem w644 : Paths bank 41 16 355 32 :=
  onePath (lift r84 15 (by decide) w643)
theorem w645 : Paths bank 40 17 369 32 :=
  onePath (lift r83 15 (by decide) w644)
theorem w646 : Paths bank 31 15 323 32 :=
  onePath (lift r68 12 (by decide) w455)
theorem w647 : Paths bank 30 17 339 32 :=
  onePath (lift r66 14 (by decide) w646)
theorem w648 : Paths bank 61 15 323 48 :=
  forget (insert (lift r109 14 (by decide) w444)
    (insert (lift r107 14 (by decide) w440)
    (single (lift r108 14 (by decide) w442)) (by decide)) (by decide))
theorem w649 : Paths bank 60 17 339 48 :=
  onePath (lift r106 14 (by decide) w648)
theorem w650 : Paths bank 77 16 323 48 :=
  forget (insert (lift r122 15 (by decide) w444)
    (insert (lift r120 15 (by decide) w440)
    (single (lift r121 15 (by decide) w442)) (by decide)) (by decide))
theorem w651 : Paths bank 76 17 339 48 :=
  onePath (lift r119 15 (by decide) w650)
theorem w652 : Paths bank 374 17 355 128 :=
  forget (insert (lift r149 16 (by decide) w651)
    (insert (lift r147 16 (by decide) w647)
    (single (lift r148 16 (by decide) w649)) (by decide)) (by decide))
theorem w653 : Paths bank 373 17 369 128 :=
  onePath (lift r146 16 (by decide) w652)
theorem w654 : Paths bank 6 18 381 240 :=
  forget (insert (lift r22 16 (by decide) w645)
    (insert (lift r25 16 (by decide) w653)
    (insert (lift r19 16 (by decide) w615)
    (single (lift r21 16 (by decide) w641)) (by decide)) (by decide)) (by decide))
theorem w655 : Paths bank 38 17 397 240 :=
  onePath (lift r82 16 (by decide) w654)
theorem w656 : Paths bank 143 15 357 192 :=
  forget (insert (lift r144 14 (by decide) w474)
    (insert (lift r142 14 (by decide) w465)
    (single (lift r143 14 (by decide) w472)) (by decide)) (by decide))
theorem w657 : Paths bank 142 15 373 192 :=
  onePath (lift r141 14 (by decide) w656)
theorem w658 : Paths bank 75 17 385 192 :=
  onePath (lift r118 14 (by decide) w657)
theorem w659 : Paths bank 74 17 399 192 :=
  onePath (lift r116 16 (by decide) w658)
theorem w660 : Paths bank 143 13 357 128 :=
  forget (insert (lift r144 12 (by decide) w482)
    (single (lift r143 12 (by decide) w480)) (by decide))
theorem w661 : Paths bank 142 13 373 128 :=
  onePath (lift r141 12 (by decide) w660)
theorem w662 : Paths bank 31 15 387 128 :=
  onePath (lift r68 12 (by decide) w661)
theorem w663 : Paths bank 140 17 401 128 :=
  onePath (lift r140 14 (by decide) w662)
theorem w664 : Paths bank 37 17 413 560 :=
  forget (insert (lift r80 16 (by decide) w663)
    (insert (lift r79 16 (by decide) w659)
    (single (lift r77 16 (by decide) w655)) (by decide)) (by decide))
theorem w665 : Paths bank 36 15 429 560 :=
  onePath (lift r76 14 (by decide) w664)
theorem w666 : Paths bank 61 13 387 256 :=
  forget (insert (lift r109 12 (by decide) w591)
    (single (lift r108 12 (by decide) w589)) (by decide))
theorem w667 : Paths bank 60 15 403 256 :=
  onePath (lift r106 12 (by decide) w666)
theorem w668 : Paths bank 77 14 387 256 :=
  forget (insert (lift r122 13 (by decide) w591)
    (single (lift r121 13 (by decide) w589)) (by decide))
theorem w669 : Paths bank 76 15 403 256 :=
  onePath (lift r119 13 (by decide) w668)
theorem w670 : Paths bank 374 15 419 512 :=
  forget (insert (lift r149 14 (by decide) w669)
    (single (lift r148 14 (by decide) w667)) (by decide))
theorem w671 : Paths bank 373 15 433 512 :=
  onePath (lift r146 14 (by decide) w670)
theorem w672 : Paths bank 6 16 445 1072 :=
  forget (insert (lift r25 14 (by decide) w671)
    (single (lift r21 14 (by decide) w665)) (by decide))
theorem w673 : Paths bank 38 15 461 1072 :=
  onePath (lift r82 14 (by decide) w672)
theorem w674 : Paths bank 37 15 477 1072 :=
  onePath (lift r77 14 (by decide) w673)
theorem w675 : Paths bank 36 13 493 1072 :=
  onePath (lift r76 12 (by decide) w674)
theorem w676 : Paths bank 6 14 509 1072 :=
  onePath (lift r21 12 (by decide) w675)
theorem w677 : Paths bank 38 13 525 1072 :=
  onePath (lift r82 12 (by decide) w676)
theorem w678 : Paths bank 37 13 541 1072 :=
  onePath (lift r77 12 (by decide) w677)
theorem w679 : Paths bank 36 11 557 1072 :=
  onePath (lift r76 10 (by decide) w678)
theorem w680 : Paths bank 6 12 573 1072 :=
  onePath (lift r21 10 (by decide) w679)
theorem w681 : Paths bank 38 11 589 1072 :=
  onePath (lift r82 10 (by decide) w680)
theorem w682 : Paths bank 37 11 605 1072 :=
  onePath (lift r77 10 (by decide) w681)
theorem w683 : Paths bank 36 9 621 1072 :=
  onePath (lift r76 8 (by decide) w682)
theorem w684 : Paths bank 6 10 637 1072 :=
  onePath (lift r21 8 (by decide) w683)
theorem w685 : Paths bank 5 10 653 1072 :=
  onePath (lift r17 9 (by decide) w684)
theorem w686 : Paths bank 69 16 357 80 :=
  onePath (lift r111 13 (by decide) w579)
theorem w687 : Paths bank 9 19 373 80 :=
  onePath (lift r31 15 (by decide) w686)
theorem w688 : Paths bank 8 19 385 80 :=
  onePath (lift r29 18 (by decide) w687)
theorem w689 : Paths bank 7 18 399 80 :=
  onePath (lift r28 17 (by decide) w688)
theorem w690 : Paths bank 69 18 293 3 :=
  forget (insert (lift r110 16 (by decide) w410)
    (single (lift r111 15 (by decide) w413)) (by decide))
theorem w691 : Paths bank 9 21 309 3 :=
  onePath (lift r31 17 (by decide) w690)
theorem w692 : Paths bank 8 21 321 3 :=
  onePath (lift r29 20 (by decide) w691)
theorem w693 : Paths bank 7 20 335 3 :=
  onePath (lift r28 19 (by decide) w692)
theorem w694 : Paths bank 33 19 261 1 :=
  onePath (lift r70 18 (by decide) w386)
theorem w695 : Paths bank 32 21 277 1 :=
  onePath (lift r69 18 (by decide) w694)
theorem w696 : Paths bank 75 22 289 1 :=
  onePath (lift r117 20 (by decide) w695)
theorem w697 : Paths bank 74 22 303 1 :=
  onePath (lift r116 21 (by decide) w696)
theorem w698 : Paths bank 33 17 261 2 :=
  onePath (lift r70 16 (by decide) w390)
theorem w699 : Paths bank 32 19 277 2 :=
  onePath (lift r69 16 (by decide) w698)
theorem w700 : Paths bank 143 18 261 1 :=
  onePath (lift r142 17 (by decide) w394)
theorem w701 : Paths bank 142 18 277 1 :=
  onePath (lift r141 17 (by decide) w700)
theorem w702 : Paths bank 31 20 291 3 :=
  forget (insert (lift r67 18 (by decide) w699)
    (single (lift r68 17 (by decide) w701)) (by decide))
theorem w703 : Paths bank 140 22 305 3 :=
  onePath (lift r140 19 (by decide) w702)
theorem w704 : Paths bank 37 22 317 4 :=
  forget (insert (lift r80 21 (by decide) w703)
    (single (lift r79 21 (by decide) w697)) (by decide))
theorem w705 : Paths bank 36 20 333 4 :=
  onePath (lift r76 19 (by decide) w704)
theorem w706 : Paths bank 69 16 293 11 :=
  forget (insert (lift r110 14 (by decide) w421)
    (single (lift r111 13 (by decide) w423)) (by decide))
theorem w707 : Paths bank 9 19 309 11 :=
  onePath (lift r31 15 (by decide) w706)
theorem w708 : Paths bank 41 19 323 11 :=
  onePath (lift r84 18 (by decide) w707)
theorem w709 : Paths bank 40 20 337 11 :=
  onePath (lift r83 18 (by decide) w708)
theorem w710 : Paths bank 31 18 291 3 :=
  forget (insert (lift r67 16 (by decide) w410)
    (single (lift r68 15 (by decide) w413)) (by decide))
theorem w711 : Paths bank 30 20 307 3 :=
  onePath (lift r66 17 (by decide) w710)
theorem w712 : Paths bank 61 18 291 3 :=
  forget (insert (lift r109 17 (by decide) w404)
    (insert (lift r107 17 (by decide) w400)
    (single (lift r108 17 (by decide) w402)) (by decide)) (by decide))
theorem w713 : Paths bank 60 20 307 3 :=
  onePath (lift r106 17 (by decide) w712)
theorem w714 : Paths bank 77 19 291 3 :=
  forget (insert (lift r122 18 (by decide) w404)
    (insert (lift r120 18 (by decide) w400)
    (single (lift r121 18 (by decide) w402)) (by decide)) (by decide))
theorem w715 : Paths bank 76 20 307 3 :=
  onePath (lift r119 18 (by decide) w714)
theorem w716 : Paths bank 374 20 323 9 :=
  forget (insert (lift r149 19 (by decide) w715)
    (insert (lift r147 19 (by decide) w711)
    (single (lift r148 19 (by decide) w713)) (by decide)) (by decide))
theorem w717 : Paths bank 373 20 337 9 :=
  onePath (lift r146 19 (by decide) w716)
theorem w718 : Paths bank 6 21 349 27 :=
  forget (insert (lift r22 19 (by decide) w709)
    (insert (lift r25 19 (by decide) w717)
    (insert (lift r19 19 (by decide) w693)
    (single (lift r21 19 (by decide) w705)) (by decide)) (by decide)) (by decide))
theorem w719 : Paths bank 38 20 365 27 :=
  onePath (lift r82 19 (by decide) w718)
theorem w720 : Paths bank 33 17 325 12 :=
  onePath (lift r70 16 (by decide) w562)
theorem w721 : Paths bank 32 19 341 12 :=
  onePath (lift r69 16 (by decide) w720)
theorem w722 : Paths bank 143 18 325 29 :=
  forget (insert (lift r144 17 (by decide) w434)
    (insert (lift r142 17 (by decide) w425)
    (single (lift r143 17 (by decide) w432)) (by decide)) (by decide))
theorem w723 : Paths bank 142 18 341 29 :=
  onePath (lift r141 17 (by decide) w722)
theorem w724 : Paths bank 75 20 353 41 :=
  forget (insert (lift r117 18 (by decide) w721)
    (single (lift r118 17 (by decide) w723)) (by decide))
theorem w725 : Paths bank 74 20 367 41 :=
  onePath (lift r116 19 (by decide) w724)
theorem w726 : Paths bank 33 15 325 16 :=
  onePath (lift r70 14 (by decide) w571)
theorem w727 : Paths bank 32 17 341 16 :=
  onePath (lift r69 14 (by decide) w726)
theorem w728 : Paths bank 143 16 325 48 :=
  forget (insert (lift r144 15 (by decide) w444)
    (insert (lift r142 15 (by decide) w440)
    (single (lift r143 15 (by decide) w442)) (by decide)) (by decide))
theorem w729 : Paths bank 142 16 341 48 :=
  onePath (lift r141 15 (by decide) w728)
theorem w730 : Paths bank 31 18 355 64 :=
  forget (insert (lift r67 16 (by decide) w727)
    (single (lift r68 15 (by decide) w729)) (by decide))
theorem w731 : Paths bank 140 20 369 64 :=
  onePath (lift r140 17 (by decide) w730)
theorem w732 : Paths bank 37 20 381 132 :=
  forget (insert (lift r80 19 (by decide) w731)
    (insert (lift r79 19 (by decide) w725)
    (single (lift r77 19 (by decide) w719)) (by decide)) (by decide))
theorem w733 : Paths bank 36 18 397 132 :=
  onePath (lift r76 17 (by decide) w732)
theorem w734 : Paths bank 69 14 357 64 :=
  onePath (lift r111 11 (by decide) w583)
theorem w735 : Paths bank 9 17 373 64 :=
  onePath (lift r31 13 (by decide) w734)
theorem w736 : Paths bank 41 17 387 64 :=
  onePath (lift r84 16 (by decide) w735)
theorem w737 : Paths bank 40 18 401 64 :=
  onePath (lift r83 16 (by decide) w736)
theorem w738 : Paths bank 31 16 355 80 :=
  onePath (lift r68 13 (by decide) w579)
theorem w739 : Paths bank 30 18 371 80 :=
  onePath (lift r66 15 (by decide) w738)
theorem w740 : Paths bank 61 16 355 128 :=
  forget (insert (lift r109 15 (by decide) w651)
    (insert (lift r107 15 (by decide) w647)
    (single (lift r108 15 (by decide) w649)) (by decide)) (by decide))
theorem w741 : Paths bank 60 18 371 128 :=
  onePath (lift r106 15 (by decide) w740)
theorem w742 : Paths bank 77 17 355 128 :=
  forget (insert (lift r122 16 (by decide) w651)
    (insert (lift r120 16 (by decide) w647)
    (single (lift r121 16 (by decide) w649)) (by decide)) (by decide))
theorem w743 : Paths bank 76 18 371 128 :=
  onePath (lift r119 16 (by decide) w742)
theorem w744 : Paths bank 374 18 387 336 :=
  forget (insert (lift r149 17 (by decide) w743)
    (insert (lift r147 17 (by decide) w739)
    (single (lift r148 17 (by decide) w741)) (by decide)) (by decide))
theorem w745 : Paths bank 373 18 401 336 :=
  onePath (lift r146 17 (by decide) w744)
theorem w746 : Paths bank 6 19 413 612 :=
  forget (insert (lift r22 17 (by decide) w737)
    (insert (lift r25 17 (by decide) w745)
    (insert (lift r19 17 (by decide) w689)
    (single (lift r21 17 (by decide) w733)) (by decide)) (by decide)) (by decide))
theorem w747 : Paths bank 38 18 429 612 :=
  onePath (lift r82 17 (by decide) w746)
theorem w748 : Paths bank 30 16 371 64 :=
  onePath (lift r66 13 (by decide) w584)
theorem w749 : Paths bank 61 14 355 192 :=
  forget (insert (lift r109 13 (by decide) w474)
    (insert (lift r107 13 (by decide) w465)
    (single (lift r108 13 (by decide) w472)) (by decide)) (by decide))
theorem w750 : Paths bank 60 16 371 192 :=
  onePath (lift r106 13 (by decide) w749)
theorem w751 : Paths bank 77 15 355 192 :=
  forget (insert (lift r122 14 (by decide) w474)
    (insert (lift r120 14 (by decide) w465)
    (single (lift r121 14 (by decide) w472)) (by decide)) (by decide))
theorem w752 : Paths bank 76 16 371 192 :=
  onePath (lift r119 14 (by decide) w751)
theorem w753 : Paths bank 143 16 389 448 :=
  forget (insert (lift r144 15 (by decide) w752)
    (insert (lift r142 15 (by decide) w748)
    (single (lift r143 15 (by decide) w750)) (by decide)) (by decide))
theorem w754 : Paths bank 142 16 405 448 :=
  onePath (lift r141 15 (by decide) w753)
theorem w755 : Paths bank 75 18 417 448 :=
  onePath (lift r118 15 (by decide) w754)
theorem w756 : Paths bank 74 18 431 448 :=
  onePath (lift r116 17 (by decide) w755)
theorem w757 : Paths bank 143 14 389 256 :=
  forget (insert (lift r144 13 (by decide) w591)
    (single (lift r143 13 (by decide) w589)) (by decide))
theorem w758 : Paths bank 142 14 405 256 :=
  onePath (lift r141 13 (by decide) w757)
theorem w759 : Paths bank 31 16 419 256 :=
  onePath (lift r68 13 (by decide) w758)
theorem w760 : Paths bank 140 18 433 256 :=
  onePath (lift r140 15 (by decide) w759)
theorem w761 : Paths bank 37 18 445 1316 :=
  forget (insert (lift r80 17 (by decide) w760)
    (insert (lift r79 17 (by decide) w756)
    (single (lift r77 17 (by decide) w747)) (by decide)) (by decide))
theorem w762 : Paths bank 36 16 461 1316 :=
  onePath (lift r76 15 (by decide) w761)
theorem w763 : Paths bank 61 14 419 512 :=
  forget (insert (lift r109 13 (by decide) w669)
    (single (lift r108 13 (by decide) w667)) (by decide))
theorem w764 : Paths bank 60 16 435 512 :=
  onePath (lift r106 13 (by decide) w763)
theorem w765 : Paths bank 77 15 419 512 :=
  forget (insert (lift r122 14 (by decide) w669)
    (single (lift r121 14 (by decide) w667)) (by decide))
theorem w766 : Paths bank 76 16 435 512 :=
  onePath (lift r119 14 (by decide) w765)
theorem w767 : Paths bank 374 16 451 1024 :=
  forget (insert (lift r149 15 (by decide) w766)
    (single (lift r148 15 (by decide) w764)) (by decide))
theorem w768 : Paths bank 373 16 465 1024 :=
  onePath (lift r146 15 (by decide) w767)
theorem w769 : Paths bank 6 17 477 2340 :=
  forget (insert (lift r25 15 (by decide) w768)
    (single (lift r21 15 (by decide) w762)) (by decide))
theorem w770 : Paths bank 38 16 493 2340 :=
  onePath (lift r82 15 (by decide) w769)
theorem w771 : Paths bank 37 16 509 2340 :=
  onePath (lift r77 15 (by decide) w770)
theorem w772 : Paths bank 36 14 525 2340 :=
  onePath (lift r76 13 (by decide) w771)
theorem w773 : Paths bank 6 15 541 2340 :=
  onePath (lift r21 13 (by decide) w772)
theorem w774 : Paths bank 38 14 557 2340 :=
  onePath (lift r82 13 (by decide) w773)
theorem w775 : Paths bank 37 14 573 2340 :=
  onePath (lift r77 13 (by decide) w774)
theorem w776 : Paths bank 36 12 589 2340 :=
  onePath (lift r76 11 (by decide) w775)
theorem w777 : Paths bank 6 13 605 2340 :=
  onePath (lift r21 11 (by decide) w776)
theorem w778 : Paths bank 5 13 621 2340 :=
  onePath (lift r17 12 (by decide) w777)
theorem w779 : Paths bank 69 17 389 192 :=
  onePath (lift r111 14 (by decide) w657)
theorem w780 : Paths bank 9 20 405 192 :=
  onePath (lift r31 16 (by decide) w779)
theorem w781 : Paths bank 8 20 417 192 :=
  onePath (lift r29 19 (by decide) w780)
theorem w782 : Paths bank 7 19 431 192 :=
  onePath (lift r28 18 (by decide) w781)
theorem w783 : Paths bank 69 19 325 13 :=
  forget (insert (lift r110 17 (by decide) w629)
    (single (lift r111 16 (by decide) w631)) (by decide))
theorem w784 : Paths bank 9 22 341 13 :=
  onePath (lift r31 18 (by decide) w783)
theorem w785 : Paths bank 8 22 353 13 :=
  onePath (lift r29 21 (by decide) w784)
theorem w786 : Paths bank 7 21 367 13 :=
  onePath (lift r28 20 (by decide) w785)
theorem w787 : Paths bank 33 20 293 1 :=
  onePath (lift r70 19 (by decide) w617)
theorem w788 : Paths bank 32 22 309 1 :=
  onePath (lift r69 19 (by decide) w787)
theorem w789 : Paths bank 75 23 321 1 :=
  onePath (lift r117 21 (by decide) w788)
theorem w790 : Paths bank 74 23 335 1 :=
  onePath (lift r116 22 (by decide) w789)
theorem w791 : Paths bank 33 18 293 5 :=
  onePath (lift r70 17 (by decide) w621)
theorem w792 : Paths bank 32 20 309 5 :=
  onePath (lift r69 17 (by decide) w791)
theorem w793 : Paths bank 143 19 293 3 :=
  forget (insert (lift r144 18 (by decide) w404)
    (insert (lift r142 18 (by decide) w400)
    (single (lift r143 18 (by decide) w402)) (by decide)) (by decide))
theorem w794 : Paths bank 142 19 309 3 :=
  onePath (lift r141 18 (by decide) w793)
theorem w795 : Paths bank 31 21 323 8 :=
  forget (insert (lift r67 19 (by decide) w792)
    (single (lift r68 18 (by decide) w794)) (by decide))
theorem w796 : Paths bank 140 23 337 8 :=
  onePath (lift r140 20 (by decide) w795)
theorem w797 : Paths bank 37 23 349 9 :=
  forget (insert (lift r80 22 (by decide) w796)
    (single (lift r79 22 (by decide) w790)) (by decide))
theorem w798 : Paths bank 36 21 365 9 :=
  onePath (lift r76 20 (by decide) w797)
theorem w799 : Paths bank 69 17 325 26 :=
  forget (insert (lift r110 15 (by decide) w635)
    (single (lift r111 14 (by decide) w637)) (by decide))
theorem w800 : Paths bank 9 20 341 26 :=
  onePath (lift r31 16 (by decide) w799)
theorem w801 : Paths bank 41 20 355 26 :=
  onePath (lift r84 19 (by decide) w800)
theorem w802 : Paths bank 40 21 369 26 :=
  onePath (lift r83 19 (by decide) w801)
theorem w803 : Paths bank 31 19 323 13 :=
  forget (insert (lift r67 17 (by decide) w629)
    (single (lift r68 16 (by decide) w631)) (by decide))
theorem w804 : Paths bank 30 21 339 13 :=
  onePath (lift r66 18 (by decide) w803)
theorem w805 : Paths bank 61 19 323 9 :=
  forget (insert (lift r109 18 (by decide) w715)
    (insert (lift r107 18 (by decide) w711)
    (single (lift r108 18 (by decide) w713)) (by decide)) (by decide))
theorem w806 : Paths bank 60 21 339 9 :=
  onePath (lift r106 18 (by decide) w805)
theorem w807 : Paths bank 77 20 323 9 :=
  forget (insert (lift r122 19 (by decide) w715)
    (insert (lift r120 19 (by decide) w711)
    (single (lift r121 19 (by decide) w713)) (by decide)) (by decide))
theorem w808 : Paths bank 76 21 339 9 :=
  onePath (lift r119 19 (by decide) w807)
theorem w809 : Paths bank 374 21 355 31 :=
  forget (insert (lift r149 20 (by decide) w808)
    (insert (lift r147 20 (by decide) w804)
    (single (lift r148 20 (by decide) w806)) (by decide)) (by decide))
theorem w810 : Paths bank 373 21 369 31 :=
  onePath (lift r146 20 (by decide) w809)
theorem w811 : Paths bank 6 22 381 79 :=
  forget (insert (lift r22 20 (by decide) w802)
    (insert (lift r25 20 (by decide) w810)
    (insert (lift r19 20 (by decide) w786)
    (single (lift r21 20 (by decide) w798)) (by decide)) (by decide)) (by decide))
theorem w812 : Paths bank 38 21 397 79 :=
  onePath (lift r82 20 (by decide) w811)
theorem w813 : Paths bank 33 18 357 32 :=
  onePath (lift r70 17 (by decide) w613)
theorem w814 : Paths bank 32 20 373 32 :=
  onePath (lift r69 17 (by decide) w813)
theorem w815 : Paths bank 30 19 339 26 :=
  onePath (lift r66 16 (by decide) w638)
theorem w816 : Paths bank 61 17 323 29 :=
  forget (insert (lift r109 16 (by decide) w434)
    (insert (lift r107 16 (by decide) w425)
    (single (lift r108 16 (by decide) w432)) (by decide)) (by decide))
theorem w817 : Paths bank 60 19 339 29 :=
  onePath (lift r106 16 (by decide) w816)
theorem w818 : Paths bank 77 18 323 29 :=
  forget (insert (lift r122 17 (by decide) w434)
    (insert (lift r120 17 (by decide) w425)
    (single (lift r121 17 (by decide) w432)) (by decide)) (by decide))
theorem w819 : Paths bank 76 19 339 29 :=
  onePath (lift r119 17 (by decide) w818)
theorem w820 : Paths bank 143 19 357 84 :=
  forget (insert (lift r144 18 (by decide) w819)
    (insert (lift r142 18 (by decide) w815)
    (single (lift r143 18 (by decide) w817)) (by decide)) (by decide))
theorem w821 : Paths bank 142 19 373 84 :=
  onePath (lift r141 18 (by decide) w820)
theorem w822 : Paths bank 75 21 385 116 :=
  forget (insert (lift r117 19 (by decide) w814)
    (single (lift r118 18 (by decide) w821)) (by decide))
theorem w823 : Paths bank 74 21 399 116 :=
  onePath (lift r116 20 (by decide) w822)
theorem w824 : Paths bank 33 16 357 32 :=
  onePath (lift r70 15 (by decide) w643)
theorem w825 : Paths bank 32 18 373 32 :=
  onePath (lift r69 15 (by decide) w824)
theorem w826 : Paths bank 143 17 357 128 :=
  forget (insert (lift r144 16 (by decide) w651)
    (insert (lift r142 16 (by decide) w647)
    (single (lift r143 16 (by decide) w649)) (by decide)) (by decide))
theorem w827 : Paths bank 142 17 373 128 :=
  onePath (lift r141 16 (by decide) w826)
theorem w828 : Paths bank 31 19 387 160 :=
  forget (insert (lift r67 17 (by decide) w825)
    (single (lift r68 16 (by decide) w827)) (by decide))
theorem w829 : Paths bank 140 21 401 160 :=
  onePath (lift r140 18 (by decide) w828)
theorem w830 : Paths bank 37 21 413 355 :=
  forget (insert (lift r80 20 (by decide) w829)
    (insert (lift r79 20 (by decide) w823)
    (single (lift r77 20 (by decide) w812)) (by decide)) (by decide))
theorem w831 : Paths bank 36 19 429 355 :=
  onePath (lift r76 18 (by decide) w830)
theorem w832 : Paths bank 69 15 389 128 :=
  onePath (lift r111 12 (by decide) w661)
theorem w833 : Paths bank 9 18 405 128 :=
  onePath (lift r31 14 (by decide) w832)
theorem w834 : Paths bank 41 18 419 128 :=
  onePath (lift r84 17 (by decide) w833)
theorem w835 : Paths bank 40 19 433 128 :=
  onePath (lift r83 17 (by decide) w834)
theorem w836 : Paths bank 31 17 387 192 :=
  onePath (lift r68 14 (by decide) w657)
theorem w837 : Paths bank 30 19 403 192 :=
  onePath (lift r66 16 (by decide) w836)
theorem w838 : Paths bank 61 17 387 336 :=
  forget (insert (lift r109 16 (by decide) w743)
    (insert (lift r107 16 (by decide) w739)
    (single (lift r108 16 (by decide) w741)) (by decide)) (by decide))
theorem w839 : Paths bank 60 19 403 336 :=
  onePath (lift r106 16 (by decide) w838)
theorem w840 : Paths bank 77 18 387 336 :=
  forget (insert (lift r122 17 (by decide) w743)
    (insert (lift r120 17 (by decide) w739)
    (single (lift r121 17 (by decide) w741)) (by decide)) (by decide))
theorem w841 : Paths bank 76 19 403 336 :=
  onePath (lift r119 17 (by decide) w840)
theorem w842 : Paths bank 374 19 419 864 :=
  forget (insert (lift r149 18 (by decide) w841)
    (insert (lift r147 18 (by decide) w837)
    (single (lift r148 18 (by decide) w839)) (by decide)) (by decide))
theorem w843 : Paths bank 373 19 433 864 :=
  onePath (lift r146 18 (by decide) w842)
theorem w844 : Paths bank 6 20 445 1539 :=
  forget (insert (lift r22 18 (by decide) w835)
    (insert (lift r25 18 (by decide) w843)
    (insert (lift r19 18 (by decide) w782)
    (single (lift r21 18 (by decide) w831)) (by decide)) (by decide)) (by decide))
theorem w845 : Paths bank 38 19 461 1539 :=
  onePath (lift r82 18 (by decide) w844)
theorem w846 : Paths bank 30 17 403 128 :=
  onePath (lift r66 14 (by decide) w662)
theorem w847 : Paths bank 61 15 387 448 :=
  forget (insert (lift r109 14 (by decide) w752)
    (insert (lift r107 14 (by decide) w748)
    (single (lift r108 14 (by decide) w750)) (by decide)) (by decide))
theorem w848 : Paths bank 60 17 403 448 :=
  onePath (lift r106 14 (by decide) w847)
theorem w849 : Paths bank 77 16 387 448 :=
  forget (insert (lift r122 15 (by decide) w752)
    (insert (lift r120 15 (by decide) w748)
    (single (lift r121 15 (by decide) w750)) (by decide)) (by decide))
theorem w850 : Paths bank 76 17 403 448 :=
  onePath (lift r119 15 (by decide) w849)
theorem w851 : Paths bank 143 17 421 1024 :=
  forget (insert (lift r144 16 (by decide) w850)
    (insert (lift r142 16 (by decide) w846)
    (single (lift r143 16 (by decide) w848)) (by decide)) (by decide))
theorem w852 : Paths bank 142 17 437 1024 :=
  onePath (lift r141 16 (by decide) w851)
theorem w853 : Paths bank 75 19 449 1024 :=
  onePath (lift r118 16 (by decide) w852)
theorem w854 : Paths bank 74 19 463 1024 :=
  onePath (lift r116 18 (by decide) w853)
theorem w855 : Paths bank 143 15 421 512 :=
  forget (insert (lift r144 14 (by decide) w669)
    (single (lift r143 14 (by decide) w667)) (by decide))
theorem w856 : Paths bank 142 15 437 512 :=
  onePath (lift r141 14 (by decide) w855)
theorem w857 : Paths bank 31 17 451 512 :=
  onePath (lift r68 14 (by decide) w856)
theorem w858 : Paths bank 140 19 465 512 :=
  onePath (lift r140 16 (by decide) w857)
theorem w859 : Paths bank 37 19 477 3075 :=
  forget (insert (lift r80 18 (by decide) w858)
    (insert (lift r79 18 (by decide) w854)
    (single (lift r77 18 (by decide) w845)) (by decide)) (by decide))
theorem w860 : Paths bank 36 17 493 3075 :=
  onePath (lift r76 16 (by decide) w859)
theorem w861 : Paths bank 61 15 451 1024 :=
  forget (insert (lift r109 14 (by decide) w766)
    (single (lift r108 14 (by decide) w764)) (by decide))
theorem w862 : Paths bank 60 17 467 1024 :=
  onePath (lift r106 14 (by decide) w861)
theorem w863 : Paths bank 77 16 451 1024 :=
  forget (insert (lift r122 15 (by decide) w766)
    (single (lift r121 15 (by decide) w764)) (by decide))
theorem w864 : Paths bank 76 17 467 1024 :=
  onePath (lift r119 15 (by decide) w863)
theorem w865 : Paths bank 374 17 483 2048 :=
  forget (insert (lift r149 16 (by decide) w864)
    (single (lift r148 16 (by decide) w862)) (by decide))
theorem w866 : Paths bank 373 17 497 2048 :=
  onePath (lift r146 16 (by decide) w865)
theorem w867 : Paths bank 6 18 509 5123 :=
  forget (insert (lift r25 16 (by decide) w866)
    (single (lift r21 16 (by decide) w860)) (by decide))
theorem w868 : Paths bank 38 17 525 5123 :=
  onePath (lift r82 16 (by decide) w867)
theorem w869 : Paths bank 37 17 541 5123 :=
  onePath (lift r77 16 (by decide) w868)
theorem w870 : Paths bank 36 15 557 5123 :=
  onePath (lift r76 14 (by decide) w869)
theorem w871 : Paths bank 6 16 573 5123 :=
  onePath (lift r21 14 (by decide) w870)
theorem w872 : Paths bank 5 16 589 5123 :=
  onePath (lift r17 15 (by decide) w871)
theorem w873 : Paths bank 69 18 421 448 :=
  onePath (lift r111 15 (by decide) w754)
theorem w874 : Paths bank 9 21 437 448 :=
  onePath (lift r31 17 (by decide) w873)
theorem w875 : Paths bank 8 21 449 448 :=
  onePath (lift r29 20 (by decide) w874)
theorem w876 : Paths bank 7 20 463 448 :=
  onePath (lift r28 19 (by decide) w875)
theorem w877 : Paths bank 69 20 357 41 :=
  forget (insert (lift r110 18 (by decide) w721)
    (single (lift r111 17 (by decide) w723)) (by decide))
theorem w878 : Paths bank 9 23 373 41 :=
  onePath (lift r31 19 (by decide) w877)
theorem w879 : Paths bank 8 23 385 41 :=
  onePath (lift r29 22 (by decide) w878)
theorem w880 : Paths bank 7 22 399 41 :=
  onePath (lift r28 21 (by decide) w879)
theorem w881 : Paths bank 69 22 293 1 :=
  onePath (lift r110 20 (by decide) w695)
theorem w882 : Paths bank 9 25 309 1 :=
  onePath (lift r31 21 (by decide) w881)
theorem w883 : Paths bank 8 25 321 1 :=
  onePath (lift r29 24 (by decide) w882)
theorem w884 : Paths bank 7 24 335 1 :=
  onePath (lift r28 23 (by decide) w883)
theorem w885 : Paths bank 69 20 293 3 :=
  forget (insert (lift r110 18 (by decide) w699)
    (single (lift r111 17 (by decide) w701)) (by decide))
theorem w886 : Paths bank 9 23 309 3 :=
  onePath (lift r31 19 (by decide) w885)
theorem w887 : Paths bank 41 23 323 3 :=
  onePath (lift r84 22 (by decide) w886)
theorem w888 : Paths bank 40 24 337 3 :=
  onePath (lift r83 22 (by decide) w887)
theorem w889 : Paths bank 31 22 291 1 :=
  onePath (lift r67 20 (by decide) w695)
theorem w890 : Paths bank 30 24 307 1 :=
  onePath (lift r66 21 (by decide) w889)
theorem w891 : Paths bank 374 24 323 1 :=
  onePath (lift r147 23 (by decide) w890)
theorem w892 : Paths bank 373 24 337 1 :=
  onePath (lift r146 23 (by decide) w891)
theorem w893 : Paths bank 6 25 349 5 :=
  forget (insert (lift r22 23 (by decide) w888)
    (insert (lift r25 23 (by decide) w892)
    (single (lift r19 23 (by decide) w884)) (by decide)) (by decide))
theorem w894 : Paths bank 38 24 365 5 :=
  onePath (lift r82 23 (by decide) w893)
theorem w895 : Paths bank 33 21 325 3 :=
  onePath (lift r70 20 (by decide) w691)
theorem w896 : Paths bank 32 23 341 3 :=
  onePath (lift r69 20 (by decide) w895)
theorem w897 : Paths bank 30 22 307 3 :=
  onePath (lift r66 19 (by decide) w702)
theorem w898 : Paths bank 143 22 325 3 :=
  onePath (lift r142 21 (by decide) w897)
theorem w899 : Paths bank 142 22 341 3 :=
  onePath (lift r141 21 (by decide) w898)
theorem w900 : Paths bank 75 24 353 6 :=
  forget (insert (lift r117 22 (by decide) w896)
    (single (lift r118 21 (by decide) w899)) (by decide))
theorem w901 : Paths bank 74 24 367 6 :=
  onePath (lift r116 23 (by decide) w900)
theorem w902 : Paths bank 33 19 325 11 :=
  onePath (lift r70 18 (by decide) w707)
theorem w903 : Paths bank 32 21 341 11 :=
  onePath (lift r69 18 (by decide) w902)
theorem w904 : Paths bank 143 20 325 9 :=
  forget (insert (lift r144 19 (by decide) w715)
    (insert (lift r142 19 (by decide) w711)
    (single (lift r143 19 (by decide) w713)) (by decide)) (by decide))
theorem w905 : Paths bank 142 20 341 9 :=
  onePath (lift r141 19 (by decide) w904)
theorem w906 : Paths bank 31 22 355 20 :=
  forget (insert (lift r67 20 (by decide) w903)
    (single (lift r68 19 (by decide) w905)) (by decide))
theorem w907 : Paths bank 140 24 369 20 :=
  onePath (lift r140 21 (by decide) w906)
theorem w908 : Paths bank 37 24 381 31 :=
  forget (insert (lift r80 23 (by decide) w907)
    (insert (lift r79 23 (by decide) w901)
    (single (lift r77 23 (by decide) w894)) (by decide)) (by decide))
theorem w909 : Paths bank 36 22 397 31 :=
  onePath (lift r76 21 (by decide) w908)
theorem w910 : Paths bank 69 18 357 64 :=
  forget (insert (lift r110 16 (by decide) w727)
    (single (lift r111 15 (by decide) w729)) (by decide))
theorem w911 : Paths bank 9 21 373 64 :=
  onePath (lift r31 17 (by decide) w910)
theorem w912 : Paths bank 41 21 387 64 :=
  onePath (lift r84 20 (by decide) w911)
theorem w913 : Paths bank 40 22 401 64 :=
  onePath (lift r83 20 (by decide) w912)
theorem w914 : Paths bank 31 20 355 41 :=
  forget (insert (lift r67 18 (by decide) w721)
    (single (lift r68 17 (by decide) w723)) (by decide))
theorem w915 : Paths bank 30 22 371 41 :=
  onePath (lift r66 19 (by decide) w914)
theorem w916 : Paths bank 61 20 355 31 :=
  forget (insert (lift r109 19 (by decide) w808)
    (insert (lift r107 19 (by decide) w804)
    (single (lift r108 19 (by decide) w806)) (by decide)) (by decide))
theorem w917 : Paths bank 60 22 371 31 :=
  onePath (lift r106 19 (by decide) w916)
theorem w918 : Paths bank 77 21 355 31 :=
  forget (insert (lift r122 20 (by decide) w808)
    (insert (lift r120 20 (by decide) w804)
    (single (lift r121 20 (by decide) w806)) (by decide)) (by decide))
theorem w919 : Paths bank 76 22 371 31 :=
  onePath (lift r119 20 (by decide) w918)
theorem w920 : Paths bank 374 22 387 103 :=
  forget (insert (lift r149 21 (by decide) w919)
    (insert (lift r147 21 (by decide) w915)
    (single (lift r148 21 (by decide) w917)) (by decide)) (by decide))
theorem w921 : Paths bank 373 22 401 103 :=
  onePath (lift r146 21 (by decide) w920)
theorem w922 : Paths bank 6 23 413 239 :=
  forget (insert (lift r22 21 (by decide) w913)
    (insert (lift r25 21 (by decide) w921)
    (insert (lift r19 21 (by decide) w880)
    (single (lift r21 21 (by decide) w909)) (by decide)) (by decide)) (by decide))
theorem w923 : Paths bank 38 22 429 239 :=
  onePath (lift r82 21 (by decide) w922)
theorem w924 : Paths bank 33 19 389 80 :=
  onePath (lift r70 18 (by decide) w687)
theorem w925 : Paths bank 32 21 405 80 :=
  onePath (lift r69 18 (by decide) w924)
theorem w926 : Paths bank 30 20 371 64 :=
  onePath (lift r66 17 (by decide) w730)
theorem w927 : Paths bank 61 18 355 84 :=
  forget (insert (lift r109 17 (by decide) w819)
    (insert (lift r107 17 (by decide) w815)
    (single (lift r108 17 (by decide) w817)) (by decide)) (by decide))
theorem w928 : Paths bank 60 20 371 84 :=
  onePath (lift r106 17 (by decide) w927)
theorem w929 : Paths bank 77 19 355 84 :=
  forget (insert (lift r122 18 (by decide) w819)
    (insert (lift r120 18 (by decide) w815)
    (single (lift r121 18 (by decide) w817)) (by decide)) (by decide))
theorem w930 : Paths bank 76 20 371 84 :=
  onePath (lift r119 18 (by decide) w929)
theorem w931 : Paths bank 143 20 389 232 :=
  forget (insert (lift r144 19 (by decide) w930)
    (insert (lift r142 19 (by decide) w926)
    (single (lift r143 19 (by decide) w928)) (by decide)) (by decide))
theorem w932 : Paths bank 142 20 405 232 :=
  onePath (lift r141 19 (by decide) w931)
theorem w933 : Paths bank 75 22 417 312 :=
  forget (insert (lift r117 20 (by decide) w925)
    (single (lift r118 19 (by decide) w932)) (by decide))
theorem w934 : Paths bank 74 22 431 312 :=
  onePath (lift r116 21 (by decide) w933)
theorem w935 : Paths bank 33 17 389 64 :=
  onePath (lift r70 16 (by decide) w735)
theorem w936 : Paths bank 32 19 405 64 :=
  onePath (lift r69 16 (by decide) w935)
theorem w937 : Paths bank 143 18 389 336 :=
  forget (insert (lift r144 17 (by decide) w743)
    (insert (lift r142 17 (by decide) w739)
    (single (lift r143 17 (by decide) w741)) (by decide)) (by decide))
theorem w938 : Paths bank 142 18 405 336 :=
  onePath (lift r141 17 (by decide) w937)
theorem w939 : Paths bank 31 20 419 400 :=
  forget (insert (lift r67 18 (by decide) w936)
    (single (lift r68 17 (by decide) w938)) (by decide))
theorem w940 : Paths bank 140 22 433 400 :=
  onePath (lift r140 19 (by decide) w939)
theorem w941 : Paths bank 37 22 445 951 :=
  forget (insert (lift r80 21 (by decide) w940)
    (insert (lift r79 21 (by decide) w934)
    (single (lift r77 21 (by decide) w923)) (by decide)) (by decide))
theorem w942 : Paths bank 36 20 461 951 :=
  onePath (lift r76 19 (by decide) w941)
theorem w943 : Paths bank 69 16 421 256 :=
  onePath (lift r111 13 (by decide) w758)
theorem w944 : Paths bank 9 19 437 256 :=
  onePath (lift r31 15 (by decide) w943)
theorem w945 : Paths bank 41 19 451 256 :=
  onePath (lift r84 18 (by decide) w944)
theorem w946 : Paths bank 40 20 465 256 :=
  onePath (lift r83 18 (by decide) w945)
theorem w947 : Paths bank 31 18 419 448 :=
  onePath (lift r68 15 (by decide) w754)
theorem w948 : Paths bank 30 20 435 448 :=
  onePath (lift r66 17 (by decide) w947)
theorem w949 : Paths bank 61 18 419 864 :=
  forget (insert (lift r109 17 (by decide) w841)
    (insert (lift r107 17 (by decide) w837)
    (single (lift r108 17 (by decide) w839)) (by decide)) (by decide))
theorem w950 : Paths bank 60 20 435 864 :=
  onePath (lift r106 17 (by decide) w949)
theorem w951 : Paths bank 77 19 419 864 :=
  forget (insert (lift r122 18 (by decide) w841)
    (insert (lift r120 18 (by decide) w837)
    (single (lift r121 18 (by decide) w839)) (by decide)) (by decide))
theorem w952 : Paths bank 76 20 435 864 :=
  onePath (lift r119 18 (by decide) w951)
theorem w953 : Paths bank 374 20 451 2176 :=
  forget (insert (lift r149 19 (by decide) w952)
    (insert (lift r147 19 (by decide) w948)
    (single (lift r148 19 (by decide) w950)) (by decide)) (by decide))
theorem w954 : Paths bank 373 20 465 2176 :=
  onePath (lift r146 19 (by decide) w953)
theorem w955 : Paths bank 6 21 477 3831 :=
  forget (insert (lift r22 19 (by decide) w946)
    (insert (lift r25 19 (by decide) w954)
    (insert (lift r19 19 (by decide) w876)
    (single (lift r21 19 (by decide) w942)) (by decide)) (by decide)) (by decide))
theorem w956 : Paths bank 38 20 493 3831 :=
  onePath (lift r82 19 (by decide) w955)
theorem w957 : Paths bank 30 18 435 256 :=
  onePath (lift r66 15 (by decide) w759)
theorem w958 : Paths bank 61 16 419 1024 :=
  forget (insert (lift r109 15 (by decide) w850)
    (insert (lift r107 15 (by decide) w846)
    (single (lift r108 15 (by decide) w848)) (by decide)) (by decide))
theorem w959 : Paths bank 60 18 435 1024 :=
  onePath (lift r106 15 (by decide) w958)
theorem w960 : Paths bank 77 17 419 1024 :=
  forget (insert (lift r122 16 (by decide) w850)
    (insert (lift r120 16 (by decide) w846)
    (single (lift r121 16 (by decide) w848)) (by decide)) (by decide))
theorem w961 : Paths bank 76 18 435 1024 :=
  onePath (lift r119 16 (by decide) w960)
theorem w962 : Paths bank 143 18 453 2304 :=
  forget (insert (lift r144 17 (by decide) w961)
    (insert (lift r142 17 (by decide) w957)
    (single (lift r143 17 (by decide) w959)) (by decide)) (by decide))
theorem w963 : Paths bank 142 18 469 2304 :=
  onePath (lift r141 17 (by decide) w962)
theorem w964 : Paths bank 75 20 481 2304 :=
  onePath (lift r118 17 (by decide) w963)
theorem w965 : Paths bank 74 20 495 2304 :=
  onePath (lift r116 19 (by decide) w964)
theorem w966 : Paths bank 143 16 453 1024 :=
  forget (insert (lift r144 15 (by decide) w766)
    (single (lift r143 15 (by decide) w764)) (by decide))
theorem w967 : Paths bank 142 16 469 1024 :=
  onePath (lift r141 15 (by decide) w966)
theorem w968 : Paths bank 31 18 483 1024 :=
  onePath (lift r68 15 (by decide) w967)
theorem w969 : Paths bank 140 20 497 1024 :=
  onePath (lift r140 17 (by decide) w968)
theorem w970 : Paths bank 37 20 509 7159 :=
  forget (insert (lift r80 19 (by decide) w969)
    (insert (lift r79 19 (by decide) w965)
    (single (lift r77 19 (by decide) w956)) (by decide)) (by decide))
theorem w971 : Paths bank 36 18 525 7159 :=
  onePath (lift r76 17 (by decide) w970)
theorem w972 : Paths bank 61 16 483 2048 :=
  forget (insert (lift r109 15 (by decide) w864)
    (single (lift r108 15 (by decide) w862)) (by decide))
theorem w973 : Paths bank 60 18 499 2048 :=
  onePath (lift r106 15 (by decide) w972)
theorem w974 : Paths bank 77 17 483 2048 :=
  forget (insert (lift r122 16 (by decide) w864)
    (single (lift r121 16 (by decide) w862)) (by decide))
theorem w975 : Paths bank 76 18 499 2048 :=
  onePath (lift r119 16 (by decide) w974)
theorem w976 : Paths bank 374 18 515 4096 :=
  forget (insert (lift r149 17 (by decide) w975)
    (single (lift r148 17 (by decide) w973)) (by decide))
theorem w977 : Paths bank 373 18 529 4096 :=
  onePath (lift r146 17 (by decide) w976)
theorem w978 : Paths bank 6 19 541 11255 :=
  forget (insert (lift r25 17 (by decide) w977)
    (single (lift r21 17 (by decide) w971)) (by decide))
theorem w979 : Paths bank 5 19 557 11255 :=
  onePath (lift r17 18 (by decide) w978)
theorem w980 : Paths bank 69 19 453 1024 :=
  onePath (lift r111 16 (by decide) w852)
theorem w981 : Paths bank 9 22 469 1024 :=
  onePath (lift r31 18 (by decide) w980)
theorem w982 : Paths bank 8 22 481 1024 :=
  onePath (lift r29 21 (by decide) w981)
theorem w983 : Paths bank 7 21 495 1024 :=
  onePath (lift r28 20 (by decide) w982)
theorem w984 : Paths bank 69 21 389 116 :=
  forget (insert (lift r110 19 (by decide) w814)
    (single (lift r111 18 (by decide) w821)) (by decide))
theorem w985 : Paths bank 9 24 405 116 :=
  onePath (lift r31 20 (by decide) w984)
theorem w986 : Paths bank 8 24 417 116 :=
  onePath (lift r29 23 (by decide) w985)
theorem w987 : Paths bank 7 23 431 116 :=
  onePath (lift r28 22 (by decide) w986)
theorem w988 : Paths bank 69 23 325 1 :=
  onePath (lift r110 21 (by decide) w788)
theorem w989 : Paths bank 9 26 341 1 :=
  onePath (lift r31 22 (by decide) w988)
theorem w990 : Paths bank 8 26 353 1 :=
  onePath (lift r29 25 (by decide) w989)
theorem w991 : Paths bank 7 25 367 1 :=
  onePath (lift r28 24 (by decide) w990)
theorem w992 : Paths bank 69 21 325 8 :=
  forget (insert (lift r110 19 (by decide) w792)
    (single (lift r111 18 (by decide) w794)) (by decide))
theorem w993 : Paths bank 9 24 341 8 :=
  onePath (lift r31 20 (by decide) w992)
theorem w994 : Paths bank 41 24 355 8 :=
  onePath (lift r84 23 (by decide) w993)
theorem w995 : Paths bank 40 25 369 8 :=
  onePath (lift r83 23 (by decide) w994)
theorem w996 : Paths bank 31 23 323 1 :=
  onePath (lift r67 21 (by decide) w788)
theorem w997 : Paths bank 30 25 339 1 :=
  onePath (lift r66 22 (by decide) w996)
theorem w998 : Paths bank 61 23 323 1 :=
  onePath (lift r107 22 (by decide) w890)
theorem w999 : Paths bank 60 25 339 1 :=
  onePath (lift r106 22 (by decide) w998)
theorem w1000 : Paths bank 77 24 323 1 :=
  onePath (lift r120 23 (by decide) w890)
theorem w1001 : Paths bank 76 25 339 1 :=
  onePath (lift r119 23 (by decide) w1000)
theorem w1002 : Paths bank 374 25 355 3 :=
  forget (insert (lift r149 24 (by decide) w1001)
    (insert (lift r147 24 (by decide) w997)
    (single (lift r148 24 (by decide) w999)) (by decide)) (by decide))
theorem w1003 : Paths bank 373 25 369 3 :=
  onePath (lift r146 24 (by decide) w1002)
theorem w1004 : Paths bank 6 26 381 12 :=
  forget (insert (lift r22 24 (by decide) w995)
    (insert (lift r25 24 (by decide) w1003)
    (single (lift r19 24 (by decide) w991)) (by decide)) (by decide))
theorem w1005 : Paths bank 38 25 397 12 :=
  onePath (lift r82 24 (by decide) w1004)
theorem w1006 : Paths bank 33 22 357 13 :=
  onePath (lift r70 21 (by decide) w784)
theorem w1007 : Paths bank 32 24 373 13 :=
  onePath (lift r69 21 (by decide) w1006)
theorem w1008 : Paths bank 30 23 339 8 :=
  onePath (lift r66 20 (by decide) w795)
theorem w1009 : Paths bank 61 21 323 3 :=
  onePath (lift r107 20 (by decide) w897)
theorem w1010 : Paths bank 60 23 339 3 :=
  onePath (lift r106 20 (by decide) w1009)
theorem w1011 : Paths bank 77 22 323 3 :=
  onePath (lift r120 21 (by decide) w897)
theorem w1012 : Paths bank 76 23 339 3 :=
  onePath (lift r119 21 (by decide) w1011)
theorem w1013 : Paths bank 143 23 357 14 :=
  forget (insert (lift r144 22 (by decide) w1012)
    (insert (lift r142 22 (by decide) w1008)
    (single (lift r143 22 (by decide) w1010)) (by decide)) (by decide))
theorem w1014 : Paths bank 142 23 373 14 :=
  onePath (lift r141 22 (by decide) w1013)
theorem w1015 : Paths bank 75 25 385 27 :=
  forget (insert (lift r117 23 (by decide) w1007)
    (single (lift r118 22 (by decide) w1014)) (by decide))
theorem w1016 : Paths bank 74 25 399 27 :=
  onePath (lift r116 24 (by decide) w1015)
theorem w1017 : Paths bank 33 20 357 26 :=
  onePath (lift r70 19 (by decide) w800)
theorem w1018 : Paths bank 32 22 373 26 :=
  onePath (lift r69 19 (by decide) w1017)
theorem w1019 : Paths bank 143 21 357 31 :=
  forget (insert (lift r144 20 (by decide) w808)
    (insert (lift r142 20 (by decide) w804)
    (single (lift r143 20 (by decide) w806)) (by decide)) (by decide))
theorem w1020 : Paths bank 142 21 373 31 :=
  onePath (lift r141 20 (by decide) w1019)
theorem w1021 : Paths bank 31 23 387 57 :=
  forget (insert (lift r67 21 (by decide) w1018)
    (single (lift r68 20 (by decide) w1020)) (by decide))
theorem w1022 : Paths bank 140 25 401 57 :=
  onePath (lift r140 22 (by decide) w1021)
theorem w1023 : Paths bank 37 25 413 96 :=
  forget (insert (lift r80 24 (by decide) w1022)
    (insert (lift r79 24 (by decide) w1016)
    (single (lift r77 24 (by decide) w1005)) (by decide)) (by decide))
theorem w1024 : Paths bank 36 23 429 96 :=
  onePath (lift r76 22 (by decide) w1023)
theorem w1025 : Paths bank 69 19 389 160 :=
  forget (insert (lift r110 17 (by decide) w825)
    (single (lift r111 16 (by decide) w827)) (by decide))
theorem w1026 : Paths bank 9 22 405 160 :=
  onePath (lift r31 18 (by decide) w1025)
theorem w1027 : Paths bank 41 22 419 160 :=
  onePath (lift r84 21 (by decide) w1026)
theorem w1028 : Paths bank 40 23 433 160 :=
  onePath (lift r83 21 (by decide) w1027)
theorem w1029 : Paths bank 31 21 387 116 :=
  forget (insert (lift r67 19 (by decide) w814)
    (single (lift r68 18 (by decide) w821)) (by decide))
theorem w1030 : Paths bank 30 23 403 116 :=
  onePath (lift r66 20 (by decide) w1029)
theorem w1031 : Paths bank 61 21 387 103 :=
  forget (insert (lift r109 20 (by decide) w919)
    (insert (lift r107 20 (by decide) w915)
    (single (lift r108 20 (by decide) w917)) (by decide)) (by decide))
theorem w1032 : Paths bank 60 23 403 103 :=
  onePath (lift r106 20 (by decide) w1031)
theorem w1033 : Paths bank 77 22 387 103 :=
  forget (insert (lift r122 21 (by decide) w919)
    (insert (lift r120 21 (by decide) w915)
    (single (lift r121 21 (by decide) w917)) (by decide)) (by decide))
theorem w1034 : Paths bank 76 23 403 103 :=
  onePath (lift r119 21 (by decide) w1033)
theorem w1035 : Paths bank 374 23 419 322 :=
  forget (insert (lift r149 22 (by decide) w1034)
    (insert (lift r147 22 (by decide) w1030)
    (single (lift r148 22 (by decide) w1032)) (by decide)) (by decide))
theorem w1036 : Paths bank 373 23 433 322 :=
  onePath (lift r146 22 (by decide) w1035)
theorem w1037 : Paths bank 6 24 445 694 :=
  forget (insert (lift r22 22 (by decide) w1028)
    (insert (lift r25 22 (by decide) w1036)
    (insert (lift r19 22 (by decide) w987)
    (single (lift r21 22 (by decide) w1024)) (by decide)) (by decide)) (by decide))
theorem w1038 : Paths bank 38 23 461 694 :=
  onePath (lift r82 22 (by decide) w1037)
theorem w1039 : Paths bank 33 20 421 192 :=
  onePath (lift r70 19 (by decide) w780)
theorem w1040 : Paths bank 32 22 437 192 :=
  onePath (lift r69 19 (by decide) w1039)
theorem w1041 : Paths bank 30 21 403 160 :=
  onePath (lift r66 18 (by decide) w828)
theorem w1042 : Paths bank 61 19 387 232 :=
  forget (insert (lift r109 18 (by decide) w930)
    (insert (lift r107 18 (by decide) w926)
    (single (lift r108 18 (by decide) w928)) (by decide)) (by decide))
theorem w1043 : Paths bank 60 21 403 232 :=
  onePath (lift r106 18 (by decide) w1042)
theorem w1044 : Paths bank 77 20 387 232 :=
  forget (insert (lift r122 19 (by decide) w930)
    (insert (lift r120 19 (by decide) w926)
    (single (lift r121 19 (by decide) w928)) (by decide)) (by decide))
theorem w1045 : Paths bank 76 21 403 232 :=
  onePath (lift r119 19 (by decide) w1044)
theorem w1046 : Paths bank 143 21 421 624 :=
  forget (insert (lift r144 20 (by decide) w1045)
    (insert (lift r142 20 (by decide) w1041)
    (single (lift r143 20 (by decide) w1043)) (by decide)) (by decide))
theorem w1047 : Paths bank 142 21 437 624 :=
  onePath (lift r141 20 (by decide) w1046)
theorem w1048 : Paths bank 75 23 449 816 :=
  forget (insert (lift r117 21 (by decide) w1040)
    (single (lift r118 20 (by decide) w1047)) (by decide))
theorem w1049 : Paths bank 74 23 463 816 :=
  onePath (lift r116 22 (by decide) w1048)
theorem w1050 : Paths bank 33 18 421 128 :=
  onePath (lift r70 17 (by decide) w833)
theorem w1051 : Paths bank 32 20 437 128 :=
  onePath (lift r69 17 (by decide) w1050)
theorem w1052 : Paths bank 143 19 421 864 :=
  forget (insert (lift r144 18 (by decide) w841)
    (insert (lift r142 18 (by decide) w837)
    (single (lift r143 18 (by decide) w839)) (by decide)) (by decide))
theorem w1053 : Paths bank 142 19 437 864 :=
  onePath (lift r141 18 (by decide) w1052)
theorem w1054 : Paths bank 31 21 451 992 :=
  forget (insert (lift r67 19 (by decide) w1051)
    (single (lift r68 18 (by decide) w1053)) (by decide))
theorem w1055 : Paths bank 140 23 465 992 :=
  onePath (lift r140 20 (by decide) w1054)
theorem w1056 : Paths bank 37 23 477 2502 :=
  forget (insert (lift r80 22 (by decide) w1055)
    (insert (lift r79 22 (by decide) w1049)
    (single (lift r77 22 (by decide) w1038)) (by decide)) (by decide))
theorem w1057 : Paths bank 36 21 493 2502 :=
  onePath (lift r76 20 (by decide) w1056)
theorem w1058 : Paths bank 69 17 453 512 :=
  onePath (lift r111 14 (by decide) w856)
theorem w1059 : Paths bank 9 20 469 512 :=
  onePath (lift r31 16 (by decide) w1058)
theorem w1060 : Paths bank 41 20 483 512 :=
  onePath (lift r84 19 (by decide) w1059)
theorem w1061 : Paths bank 40 21 497 512 :=
  onePath (lift r83 19 (by decide) w1060)
theorem w1062 : Paths bank 31 19 451 1024 :=
  onePath (lift r68 16 (by decide) w852)
theorem w1063 : Paths bank 30 21 467 1024 :=
  onePath (lift r66 18 (by decide) w1062)
theorem w1064 : Paths bank 61 19 451 2176 :=
  forget (insert (lift r109 18 (by decide) w952)
    (insert (lift r107 18 (by decide) w948)
    (single (lift r108 18 (by decide) w950)) (by decide)) (by decide))
theorem w1065 : Paths bank 60 21 467 2176 :=
  onePath (lift r106 18 (by decide) w1064)
theorem w1066 : Paths bank 77 20 451 2176 :=
  forget (insert (lift r122 19 (by decide) w952)
    (insert (lift r120 19 (by decide) w948)
    (single (lift r121 19 (by decide) w950)) (by decide)) (by decide))
theorem w1067 : Paths bank 76 21 467 2176 :=
  onePath (lift r119 19 (by decide) w1066)
theorem w1068 : Paths bank 374 21 483 5376 :=
  forget (insert (lift r149 20 (by decide) w1067)
    (insert (lift r147 20 (by decide) w1063)
    (single (lift r148 20 (by decide) w1065)) (by decide)) (by decide))
theorem w1069 : Paths bank 373 21 497 5376 :=
  onePath (lift r146 20 (by decide) w1068)
theorem w1070 : Paths bank 6 22 509 9414 :=
  forget (insert (lift r22 20 (by decide) w1061)
    (insert (lift r25 20 (by decide) w1069)
    (insert (lift r19 20 (by decide) w983)
    (single (lift r21 20 (by decide) w1057)) (by decide)) (by decide)) (by decide))
theorem w1071 : Paths bank 5 22 525 9414 :=
  onePath (lift r17 21 (by decide) w1070)
theorem w1072 : Paths bank 69 22 421 312 :=
  forget (insert (lift r110 20 (by decide) w925)
    (single (lift r111 19 (by decide) w932)) (by decide))
theorem w1073 : Paths bank 9 25 437 312 :=
  onePath (lift r31 21 (by decide) w1072)
theorem w1074 : Paths bank 8 25 449 312 :=
  onePath (lift r29 24 (by decide) w1073)
theorem w1075 : Paths bank 7 24 463 312 :=
  onePath (lift r28 23 (by decide) w1074)
theorem w1076 : Paths bank 69 24 357 6 :=
  forget (insert (lift r110 22 (by decide) w896)
    (single (lift r111 21 (by decide) w899)) (by decide))
theorem w1077 : Paths bank 9 27 373 6 :=
  onePath (lift r31 23 (by decide) w1076)
theorem w1078 : Paths bank 8 27 385 6 :=
  onePath (lift r29 26 (by decide) w1077)
theorem w1079 : Paths bank 7 26 399 6 :=
  onePath (lift r28 25 (by decide) w1078)
theorem w1080 : Paths bank 33 25 325 1 :=
  onePath (lift r70 24 (by decide) w882)
theorem w1081 : Paths bank 32 27 341 1 :=
  onePath (lift r69 24 (by decide) w1080)
theorem w1082 : Paths bank 75 28 353 1 :=
  onePath (lift r117 26 (by decide) w1081)
theorem w1083 : Paths bank 74 28 367 1 :=
  onePath (lift r116 27 (by decide) w1082)
theorem w1084 : Paths bank 33 23 325 3 :=
  onePath (lift r70 22 (by decide) w886)
theorem w1085 : Paths bank 32 25 341 3 :=
  onePath (lift r69 22 (by decide) w1084)
theorem w1086 : Paths bank 143 24 325 1 :=
  onePath (lift r142 23 (by decide) w890)
theorem w1087 : Paths bank 142 24 341 1 :=
  onePath (lift r141 23 (by decide) w1086)
theorem w1088 : Paths bank 31 26 355 4 :=
  forget (insert (lift r67 24 (by decide) w1085)
    (single (lift r68 23 (by decide) w1087)) (by decide))
theorem w1089 : Paths bank 140 28 369 4 :=
  onePath (lift r140 25 (by decide) w1088)
theorem w1090 : Paths bank 37 28 381 5 :=
  forget (insert (lift r80 27 (by decide) w1089)
    (single (lift r79 27 (by decide) w1083)) (by decide))
theorem w1091 : Paths bank 36 26 397 5 :=
  onePath (lift r76 25 (by decide) w1090)
theorem w1092 : Paths bank 69 22 357 20 :=
  forget (insert (lift r110 20 (by decide) w903)
    (single (lift r111 19 (by decide) w905)) (by decide))
theorem w1093 : Paths bank 9 25 373 20 :=
  onePath (lift r31 21 (by decide) w1092)
theorem w1094 : Paths bank 41 25 387 20 :=
  onePath (lift r84 24 (by decide) w1093)
theorem w1095 : Paths bank 40 26 401 20 :=
  onePath (lift r83 24 (by decide) w1094)
theorem w1096 : Paths bank 31 24 355 6 :=
  forget (insert (lift r67 22 (by decide) w896)
    (single (lift r68 21 (by decide) w899)) (by decide))
theorem w1097 : Paths bank 30 26 371 6 :=
  onePath (lift r66 23 (by decide) w1096)
theorem w1098 : Paths bank 61 24 355 3 :=
  forget (insert (lift r109 23 (by decide) w1001)
    (insert (lift r107 23 (by decide) w997)
    (single (lift r108 23 (by decide) w999)) (by decide)) (by decide))
theorem w1099 : Paths bank 60 26 371 3 :=
  onePath (lift r106 23 (by decide) w1098)
theorem w1100 : Paths bank 77 25 355 3 :=
  forget (insert (lift r122 24 (by decide) w1001)
    (insert (lift r120 24 (by decide) w997)
    (single (lift r121 24 (by decide) w999)) (by decide)) (by decide))
theorem w1101 : Paths bank 76 26 371 3 :=
  onePath (lift r119 24 (by decide) w1100)
theorem w1102 : Paths bank 374 26 387 12 :=
  forget (insert (lift r149 25 (by decide) w1101)
    (insert (lift r147 25 (by decide) w1097)
    (single (lift r148 25 (by decide) w1099)) (by decide)) (by decide))
theorem w1103 : Paths bank 373 26 401 12 :=
  onePath (lift r146 25 (by decide) w1102)
theorem w1104 : Paths bank 6 27 413 43 :=
  forget (insert (lift r22 25 (by decide) w1095)
    (insert (lift r25 25 (by decide) w1103)
    (insert (lift r19 25 (by decide) w1079)
    (single (lift r21 25 (by decide) w1091)) (by decide)) (by decide)) (by decide))
theorem w1105 : Paths bank 38 26 429 43 :=
  onePath (lift r82 25 (by decide) w1104)
theorem w1106 : Paths bank 33 23 389 41 :=
  onePath (lift r70 22 (by decide) w878)
theorem w1107 : Paths bank 32 25 405 41 :=
  onePath (lift r69 22 (by decide) w1106)
theorem w1108 : Paths bank 30 24 371 20 :=
  onePath (lift r66 21 (by decide) w906)
theorem w1109 : Paths bank 61 22 355 14 :=
  forget (insert (lift r109 21 (by decide) w1012)
    (insert (lift r107 21 (by decide) w1008)
    (single (lift r108 21 (by decide) w1010)) (by decide)) (by decide))
theorem w1110 : Paths bank 60 24 371 14 :=
  onePath (lift r106 21 (by decide) w1109)
theorem w1111 : Paths bank 77 23 355 14 :=
  forget (insert (lift r122 22 (by decide) w1012)
    (insert (lift r120 22 (by decide) w1008)
    (single (lift r121 22 (by decide) w1010)) (by decide)) (by decide))
theorem w1112 : Paths bank 76 24 371 14 :=
  onePath (lift r119 22 (by decide) w1111)
theorem w1113 : Paths bank 143 24 389 48 :=
  forget (insert (lift r144 23 (by decide) w1112)
    (insert (lift r142 23 (by decide) w1108)
    (single (lift r143 23 (by decide) w1110)) (by decide)) (by decide))
theorem w1114 : Paths bank 142 24 405 48 :=
  onePath (lift r141 23 (by decide) w1113)
theorem w1115 : Paths bank 75 26 417 89 :=
  forget (insert (lift r117 24 (by decide) w1107)
    (single (lift r118 23 (by decide) w1114)) (by decide))
theorem w1116 : Paths bank 74 26 431 89 :=
  onePath (lift r116 25 (by decide) w1115)
theorem w1117 : Paths bank 33 21 389 64 :=
  onePath (lift r70 20 (by decide) w911)
theorem w1118 : Paths bank 32 23 405 64 :=
  onePath (lift r69 20 (by decide) w1117)
theorem w1119 : Paths bank 143 22 389 103 :=
  forget (insert (lift r144 21 (by decide) w919)
    (insert (lift r142 21 (by decide) w915)
    (single (lift r143 21 (by decide) w917)) (by decide)) (by decide))
theorem w1120 : Paths bank 142 22 405 103 :=
  onePath (lift r141 21 (by decide) w1119)
theorem w1121 : Paths bank 31 24 419 167 :=
  forget (insert (lift r67 22 (by decide) w1118)
    (single (lift r68 21 (by decide) w1120)) (by decide))
theorem w1122 : Paths bank 140 26 433 167 :=
  onePath (lift r140 23 (by decide) w1121)
theorem w1123 : Paths bank 37 26 445 299 :=
  forget (insert (lift r80 25 (by decide) w1122)
    (insert (lift r79 25 (by decide) w1116)
    (single (lift r77 25 (by decide) w1105)) (by decide)) (by decide))
theorem w1124 : Paths bank 36 24 461 299 :=
  onePath (lift r76 23 (by decide) w1123)
theorem w1125 : Paths bank 69 20 421 400 :=
  forget (insert (lift r110 18 (by decide) w936)
    (single (lift r111 17 (by decide) w938)) (by decide))
theorem w1126 : Paths bank 9 23 437 400 :=
  onePath (lift r31 19 (by decide) w1125)
theorem w1127 : Paths bank 41 23 451 400 :=
  onePath (lift r84 22 (by decide) w1126)
theorem w1128 : Paths bank 40 24 465 400 :=
  onePath (lift r83 22 (by decide) w1127)
theorem w1129 : Paths bank 31 22 419 312 :=
  forget (insert (lift r67 20 (by decide) w925)
    (single (lift r68 19 (by decide) w932)) (by decide))
theorem w1130 : Paths bank 30 24 435 312 :=
  onePath (lift r66 21 (by decide) w1129)
theorem w1131 : Paths bank 61 22 419 322 :=
  forget (insert (lift r109 21 (by decide) w1034)
    (insert (lift r107 21 (by decide) w1030)
    (single (lift r108 21 (by decide) w1032)) (by decide)) (by decide))
theorem w1132 : Paths bank 60 24 435 322 :=
  onePath (lift r106 21 (by decide) w1131)
theorem w1133 : Paths bank 77 23 419 322 :=
  forget (insert (lift r122 22 (by decide) w1034)
    (insert (lift r120 22 (by decide) w1030)
    (single (lift r121 22 (by decide) w1032)) (by decide)) (by decide))
theorem w1134 : Paths bank 76 24 435 322 :=
  onePath (lift r119 22 (by decide) w1133)
theorem w1135 : Paths bank 374 24 451 956 :=
  forget (insert (lift r149 23 (by decide) w1134)
    (insert (lift r147 23 (by decide) w1130)
    (single (lift r148 23 (by decide) w1132)) (by decide)) (by decide))
theorem w1136 : Paths bank 373 24 465 956 :=
  onePath (lift r146 23 (by decide) w1135)
theorem w1137 : Paths bank 6 25 477 1967 :=
  forget (insert (lift r22 23 (by decide) w1128)
    (insert (lift r25 23 (by decide) w1136)
    (insert (lift r19 23 (by decide) w1075)
    (single (lift r21 23 (by decide) w1124)) (by decide)) (by decide)) (by decide))
theorem w1138 : Paths bank 5 25 493 1967 :=
  onePath (lift r17 24 (by decide) w1137)
theorem w1139 : Paths bank 69 25 389 27 :=
  forget (insert (lift r110 23 (by decide) w1007)
    (single (lift r111 22 (by decide) w1014)) (by decide))
theorem w1140 : Paths bank 9 28 405 27 :=
  onePath (lift r31 24 (by decide) w1139)
theorem w1141 : Paths bank 8 28 417 27 :=
  onePath (lift r29 27 (by decide) w1140)
theorem w1142 : Paths bank 7 27 431 27 :=
  onePath (lift r28 26 (by decide) w1141)
theorem w1143 : Paths bank 33 26 357 1 :=
  onePath (lift r70 25 (by decide) w989)
theorem w1144 : Paths bank 32 28 373 1 :=
  onePath (lift r69 25 (by decide) w1143)
theorem w1145 : Paths bank 75 29 385 1 :=
  onePath (lift r117 27 (by decide) w1144)
theorem w1146 : Paths bank 74 29 399 1 :=
  onePath (lift r116 28 (by decide) w1145)
theorem w1147 : Paths bank 33 24 357 8 :=
  onePath (lift r70 23 (by decide) w993)
theorem w1148 : Paths bank 32 26 373 8 :=
  onePath (lift r69 23 (by decide) w1147)
theorem w1149 : Paths bank 143 25 357 3 :=
  forget (insert (lift r144 24 (by decide) w1001)
    (insert (lift r142 24 (by decide) w997)
    (single (lift r143 24 (by decide) w999)) (by decide)) (by decide))
theorem w1150 : Paths bank 142 25 373 3 :=
  onePath (lift r141 24 (by decide) w1149)
theorem w1151 : Paths bank 31 27 387 11 :=
  forget (insert (lift r67 25 (by decide) w1148)
    (single (lift r68 24 (by decide) w1150)) (by decide))
theorem w1152 : Paths bank 140 29 401 11 :=
  onePath (lift r140 26 (by decide) w1151)
theorem w1153 : Paths bank 37 29 413 12 :=
  forget (insert (lift r80 28 (by decide) w1152)
    (single (lift r79 28 (by decide) w1146)) (by decide))
theorem w1154 : Paths bank 36 27 429 12 :=
  onePath (lift r76 26 (by decide) w1153)
theorem w1155 : Paths bank 69 23 389 57 :=
  forget (insert (lift r110 21 (by decide) w1018)
    (single (lift r111 20 (by decide) w1020)) (by decide))
theorem w1156 : Paths bank 9 26 405 57 :=
  onePath (lift r31 22 (by decide) w1155)
theorem w1157 : Paths bank 41 26 419 57 :=
  onePath (lift r84 25 (by decide) w1156)
theorem w1158 : Paths bank 40 27 433 57 :=
  onePath (lift r83 25 (by decide) w1157)
theorem w1159 : Paths bank 31 25 387 27 :=
  forget (insert (lift r67 23 (by decide) w1007)
    (single (lift r68 22 (by decide) w1014)) (by decide))
theorem w1160 : Paths bank 30 27 403 27 :=
  onePath (lift r66 24 (by decide) w1159)
theorem w1161 : Paths bank 61 25 387 12 :=
  forget (insert (lift r109 24 (by decide) w1101)
    (insert (lift r107 24 (by decide) w1097)
    (single (lift r108 24 (by decide) w1099)) (by decide)) (by decide))
theorem w1162 : Paths bank 60 27 403 12 :=
  onePath (lift r106 24 (by decide) w1161)
theorem w1163 : Paths bank 77 26 387 12 :=
  forget (insert (lift r122 25 (by decide) w1101)
    (insert (lift r120 25 (by decide) w1097)
    (single (lift r121 25 (by decide) w1099)) (by decide)) (by decide))
theorem w1164 : Paths bank 76 27 403 12 :=
  onePath (lift r119 25 (by decide) w1163)
theorem w1165 : Paths bank 374 27 419 51 :=
  forget (insert (lift r149 26 (by decide) w1164)
    (insert (lift r147 26 (by decide) w1160)
    (single (lift r148 26 (by decide) w1162)) (by decide)) (by decide))
theorem w1166 : Paths bank 373 27 433 51 :=
  onePath (lift r146 26 (by decide) w1165)
theorem w1167 : Paths bank 6 28 445 147 :=
  forget (insert (lift r22 26 (by decide) w1158)
    (insert (lift r25 26 (by decide) w1166)
    (insert (lift r19 26 (by decide) w1142)
    (single (lift r21 26 (by decide) w1154)) (by decide)) (by decide)) (by decide))
theorem w1168 : Paths bank 5 28 461 147 :=
  onePath (lift r17 27 (by decide) w1167)
theorem w1169 : Paths bank 69 28 357 1 :=
  onePath (lift r110 26 (by decide) w1081)
theorem w1170 : Paths bank 9 31 373 1 :=
  onePath (lift r31 27 (by decide) w1169)
theorem w1171 : Paths bank 8 31 385 1 :=
  onePath (lift r29 30 (by decide) w1170)
theorem w1172 : Paths bank 7 30 399 1 :=
  onePath (lift r28 29 (by decide) w1171)
theorem w1173 : Paths bank 69 26 357 4 :=
  forget (insert (lift r110 24 (by decide) w1085)
    (single (lift r111 23 (by decide) w1087)) (by decide))
theorem w1174 : Paths bank 9 29 373 4 :=
  onePath (lift r31 25 (by decide) w1173)
theorem w1175 : Paths bank 41 29 387 4 :=
  onePath (lift r84 28 (by decide) w1174)
theorem w1176 : Paths bank 40 30 401 4 :=
  onePath (lift r83 28 (by decide) w1175)
theorem w1177 : Paths bank 31 28 355 1 :=
  onePath (lift r67 26 (by decide) w1081)
theorem w1178 : Paths bank 30 30 371 1 :=
  onePath (lift r66 27 (by decide) w1177)
theorem w1179 : Paths bank 374 30 387 1 :=
  onePath (lift r147 29 (by decide) w1178)
theorem w1180 : Paths bank 373 30 401 1 :=
  onePath (lift r146 29 (by decide) w1179)
theorem w1181 : Paths bank 6 31 413 6 :=
  forget (insert (lift r22 29 (by decide) w1176)
    (insert (lift r25 29 (by decide) w1180)
    (single (lift r19 29 (by decide) w1172)) (by decide)) (by decide))
theorem w1182 : Paths bank 5 31 429 6 :=
  onePath (lift r17 30 (by decide) w1181)
theorem w1183 : Paths bank 31 29 387 1 :=
  onePath (lift r67 27 (by decide) w1144)
theorem w1184 : Paths bank 30 31 403 1 :=
  onePath (lift r66 28 (by decide) w1183)
theorem w1185 : Paths bank 61 29 387 1 :=
  onePath (lift r107 28 (by decide) w1178)
theorem w1186 : Paths bank 60 31 403 1 :=
  onePath (lift r106 28 (by decide) w1185)
theorem w1187 : Paths bank 77 30 387 1 :=
  onePath (lift r120 29 (by decide) w1178)
theorem w1188 : Paths bank 76 31 403 1 :=
  onePath (lift r119 29 (by decide) w1187)
theorem w1189 : Paths bank 59 30 417 3 :=
  forget (insert (lift r105 29 (by decide) w1188)
    (insert (lift r103 29 (by decide) w1184)
    (single (lift r104 29 (by decide) w1186)) (by decide)) (by decide))
theorem w1190 : Paths bank 58 31 431 3 :=
  onePath (lift r102 29 (by decide) w1189)
theorem w1191 : Paths bank 71 31 417 3 :=
  forget (insert (lift r115 30 (by decide) w1188)
    (insert (lift r113 30 (by decide) w1184)
    (single (lift r114 30 (by decide) w1186)) (by decide)) (by decide))
theorem w1192 : Paths bank 70 31 431 3 :=
  onePath (lift r112 30 (by decide) w1191)
theorem w1193 : Paths bank 33 27 389 6 :=
  onePath (lift r70 26 (by decide) w1077)
theorem w1194 : Paths bank 32 29 405 6 :=
  onePath (lift r69 26 (by decide) w1193)
theorem w1195 : Paths bank 30 28 371 4 :=
  onePath (lift r66 25 (by decide) w1088)
theorem w1196 : Paths bank 143 28 389 4 :=
  onePath (lift r142 27 (by decide) w1195)
theorem w1197 : Paths bank 142 28 405 4 :=
  onePath (lift r141 27 (by decide) w1196)
theorem w1198 : Paths bank 75 30 417 10 :=
  forget (insert (lift r117 28 (by decide) w1194)
    (single (lift r118 27 (by decide) w1197)) (by decide))
theorem w1199 : Paths bank 377 31 431 10 :=
  onePath (lift r150 29 (by decide) w1198)
theorem w1200 : Paths bank 16 30 443 22 :=
  forget (insert (lift r47 29 (by decide) w1192)
    (insert (lift r50 29 (by decide) w1199)
    (insert (lift r46 29 (by decide) w1190)
    (single (lift r38 29 (by decide) w1182)) (by decide)) (by decide)) (by decide))
theorem w1201 : Paths bank 15 28 459 22 :=
  onePath (lift r37 27 (by decide) w1200)
theorem w1202 : Paths bank 4 31 443 22 :=
  forget (insert (lift r13 30 (by decide) w1192)
    (insert (lift r16 30 (by decide) w1199)
    (insert (lift r12 30 (by decide) w1190)
    (single (lift r4 30 (by decide) w1182)) (by decide)) (by decide)) (by decide))
theorem w1203 : Paths bank 21 28 459 22 :=
  onePath (lift r56 27 (by decide) w1202)
theorem w1204 : Paths bank 33 25 389 20 :=
  onePath (lift r70 24 (by decide) w1093)
theorem w1205 : Paths bank 32 27 405 20 :=
  onePath (lift r69 24 (by decide) w1204)
theorem w1206 : Paths bank 143 26 389 12 :=
  forget (insert (lift r144 25 (by decide) w1101)
    (insert (lift r142 25 (by decide) w1097)
    (single (lift r143 25 (by decide) w1099)) (by decide)) (by decide))
theorem w1207 : Paths bank 142 26 405 12 :=
  onePath (lift r141 25 (by decide) w1206)
theorem w1208 : Paths bank 31 28 419 32 :=
  forget (insert (lift r67 26 (by decide) w1205)
    (single (lift r68 25 (by decide) w1207)) (by decide))
theorem w1209 : Paths bank 30 30 435 32 :=
  onePath (lift r66 27 (by decide) w1208)
theorem w1210 : Paths bank 30 29 403 11 :=
  onePath (lift r66 26 (by decide) w1151)
theorem w1211 : Paths bank 61 27 387 4 :=
  onePath (lift r107 26 (by decide) w1195)
theorem w1212 : Paths bank 60 29 403 4 :=
  onePath (lift r106 26 (by decide) w1211)
theorem w1213 : Paths bank 77 28 387 4 :=
  onePath (lift r120 27 (by decide) w1195)
theorem w1214 : Paths bank 76 29 403 4 :=
  onePath (lift r119 27 (by decide) w1213)
theorem w1215 : Paths bank 61 28 419 19 :=
  forget (insert (lift r109 27 (by decide) w1214)
    (insert (lift r107 27 (by decide) w1210)
    (single (lift r108 27 (by decide) w1212)) (by decide)) (by decide))
theorem w1216 : Paths bank 60 30 435 19 :=
  onePath (lift r106 27 (by decide) w1215)
theorem w1217 : Paths bank 77 29 419 19 :=
  forget (insert (lift r122 28 (by decide) w1214)
    (insert (lift r120 28 (by decide) w1210)
    (single (lift r121 28 (by decide) w1212)) (by decide)) (by decide))
theorem w1218 : Paths bank 76 30 435 19 :=
  onePath (lift r119 28 (by decide) w1217)
theorem w1219 : Paths bank 29 29 447 70 :=
  forget (insert (lift r65 28 (by decide) w1218)
    (insert (lift r63 28 (by decide) w1209)
    (single (lift r64 28 (by decide) w1216)) (by decide)) (by decide))
theorem w1220 : Paths bank 28 28 461 70 :=
  onePath (lift r62 27 (by decide) w1219)
theorem w1221 : Paths bank 35 30 447 70 :=
  forget (insert (lift r74 29 (by decide) w1218)
    (insert (lift r72 29 (by decide) w1209)
    (single (lift r73 29 (by decide) w1216)) (by decide)) (by decide))
theorem w1222 : Paths bank 34 28 461 70 :=
  onePath (lift r71 27 (by decide) w1221)
theorem w1223 : Paths bank 31 26 419 89 :=
  forget (insert (lift r67 24 (by decide) w1107)
    (single (lift r68 23 (by decide) w1114)) (by decide))
theorem w1224 : Paths bank 30 28 435 89 :=
  onePath (lift r66 25 (by decide) w1223)
theorem w1225 : Paths bank 61 26 419 51 :=
  forget (insert (lift r109 25 (by decide) w1164)
    (insert (lift r107 25 (by decide) w1160)
    (single (lift r108 25 (by decide) w1162)) (by decide)) (by decide))
theorem w1226 : Paths bank 60 28 435 51 :=
  onePath (lift r106 25 (by decide) w1225)
theorem w1227 : Paths bank 77 27 419 51 :=
  forget (insert (lift r122 26 (by decide) w1164)
    (insert (lift r120 26 (by decide) w1160)
    (single (lift r121 26 (by decide) w1162)) (by decide)) (by decide))
theorem w1228 : Paths bank 76 28 435 51 :=
  onePath (lift r119 26 (by decide) w1227)
theorem w1229 : Paths bank 59 27 449 191 :=
  forget (insert (lift r105 26 (by decide) w1228)
    (insert (lift r103 26 (by decide) w1224)
    (single (lift r104 26 (by decide) w1226)) (by decide)) (by decide))
theorem w1230 : Paths bank 58 28 463 191 :=
  onePath (lift r102 26 (by decide) w1229)
theorem w1231 : Paths bank 71 28 449 191 :=
  forget (insert (lift r115 27 (by decide) w1228)
    (insert (lift r113 27 (by decide) w1224)
    (single (lift r114 27 (by decide) w1226)) (by decide)) (by decide))
theorem w1232 : Paths bank 70 28 463 191 :=
  onePath (lift r112 27 (by decide) w1231)
theorem w1233 : Paths bank 33 24 421 116 :=
  onePath (lift r70 23 (by decide) w985)
theorem w1234 : Paths bank 32 26 437 116 :=
  onePath (lift r69 23 (by decide) w1233)
theorem w1235 : Paths bank 30 25 403 57 :=
  onePath (lift r66 22 (by decide) w1021)
theorem w1236 : Paths bank 61 23 387 48 :=
  forget (insert (lift r109 22 (by decide) w1112)
    (insert (lift r107 22 (by decide) w1108)
    (single (lift r108 22 (by decide) w1110)) (by decide)) (by decide))
theorem w1237 : Paths bank 60 25 403 48 :=
  onePath (lift r106 22 (by decide) w1236)
theorem w1238 : Paths bank 77 24 387 48 :=
  forget (insert (lift r122 23 (by decide) w1112)
    (insert (lift r120 23 (by decide) w1108)
    (single (lift r121 23 (by decide) w1110)) (by decide)) (by decide))
theorem w1239 : Paths bank 76 25 403 48 :=
  onePath (lift r119 23 (by decide) w1238)
theorem w1240 : Paths bank 143 25 421 153 :=
  forget (insert (lift r144 24 (by decide) w1239)
    (insert (lift r142 24 (by decide) w1235)
    (single (lift r143 24 (by decide) w1237)) (by decide)) (by decide))
theorem w1241 : Paths bank 142 25 437 153 :=
  onePath (lift r141 24 (by decide) w1240)
theorem w1242 : Paths bank 75 27 449 269 :=
  forget (insert (lift r117 25 (by decide) w1234)
    (single (lift r118 24 (by decide) w1241)) (by decide))
theorem w1243 : Paths bank 377 28 463 269 :=
  onePath (lift r150 26 (by decide) w1242)
theorem w1244 : Paths bank 16 27 475 982 :=
  forget (insert (lift r47 26 (by decide) w1232)
    (insert (lift r50 26 (by decide) w1243)
    (insert (lift r46 26 (by decide) w1230)
    (insert (lift r43 26 (by decide) w1222)
    (insert (lift r38 26 (by decide) w1168)
    (insert (lift r42 26 (by decide) w1220)
    (insert (lift r41 26 (by decide) w1203)
    (single (lift r39 26 (by decide) w1201)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1245 : Paths bank 15 25 491 982 :=
  onePath (lift r37 24 (by decide) w1244)
theorem w1246 : Paths bank 4 28 475 982 :=
  forget (insert (lift r13 27 (by decide) w1232)
    (insert (lift r16 27 (by decide) w1243)
    (insert (lift r12 27 (by decide) w1230)
    (insert (lift r9 27 (by decide) w1222)
    (insert (lift r4 27 (by decide) w1168)
    (insert (lift r8 27 (by decide) w1220)
    (insert (lift r7 27 (by decide) w1203)
    (single (lift r5 27 (by decide) w1201)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1247 : Paths bank 21 25 491 982 :=
  onePath (lift r56 24 (by decide) w1246)
theorem w1248 : Paths bank 33 22 421 160 :=
  onePath (lift r70 21 (by decide) w1026)
theorem w1249 : Paths bank 32 24 437 160 :=
  onePath (lift r69 21 (by decide) w1248)
theorem w1250 : Paths bank 143 23 421 322 :=
  forget (insert (lift r144 22 (by decide) w1034)
    (insert (lift r142 22 (by decide) w1030)
    (single (lift r143 22 (by decide) w1032)) (by decide)) (by decide))
theorem w1251 : Paths bank 142 23 437 322 :=
  onePath (lift r141 22 (by decide) w1250)
theorem w1252 : Paths bank 31 25 451 482 :=
  forget (insert (lift r67 23 (by decide) w1249)
    (single (lift r68 22 (by decide) w1251)) (by decide))
theorem w1253 : Paths bank 30 27 467 482 :=
  onePath (lift r66 24 (by decide) w1252)
theorem w1254 : Paths bank 30 26 435 167 :=
  onePath (lift r66 23 (by decide) w1121)
theorem w1255 : Paths bank 61 24 419 153 :=
  forget (insert (lift r109 23 (by decide) w1239)
    (insert (lift r107 23 (by decide) w1235)
    (single (lift r108 23 (by decide) w1237)) (by decide)) (by decide))
theorem w1256 : Paths bank 60 26 435 153 :=
  onePath (lift r106 23 (by decide) w1255)
theorem w1257 : Paths bank 77 25 419 153 :=
  forget (insert (lift r122 24 (by decide) w1239)
    (insert (lift r120 24 (by decide) w1235)
    (single (lift r121 24 (by decide) w1237)) (by decide)) (by decide))
theorem w1258 : Paths bank 76 26 435 153 :=
  onePath (lift r119 24 (by decide) w1257)
theorem w1259 : Paths bank 61 25 451 473 :=
  forget (insert (lift r109 24 (by decide) w1258)
    (insert (lift r107 24 (by decide) w1254)
    (single (lift r108 24 (by decide) w1256)) (by decide)) (by decide))
theorem w1260 : Paths bank 60 27 467 473 :=
  onePath (lift r106 24 (by decide) w1259)
theorem w1261 : Paths bank 77 26 451 473 :=
  forget (insert (lift r122 25 (by decide) w1258)
    (insert (lift r120 25 (by decide) w1254)
    (single (lift r121 25 (by decide) w1256)) (by decide)) (by decide))
theorem w1262 : Paths bank 76 27 467 473 :=
  onePath (lift r119 25 (by decide) w1261)
theorem w1263 : Paths bank 29 26 479 1428 :=
  forget (insert (lift r65 25 (by decide) w1262)
    (insert (lift r63 25 (by decide) w1253)
    (single (lift r64 25 (by decide) w1260)) (by decide)) (by decide))
theorem w1264 : Paths bank 28 25 493 1428 :=
  onePath (lift r62 24 (by decide) w1263)
theorem w1265 : Paths bank 35 27 479 1428 :=
  forget (insert (lift r74 26 (by decide) w1262)
    (insert (lift r72 26 (by decide) w1253)
    (single (lift r73 26 (by decide) w1260)) (by decide)) (by decide))
theorem w1266 : Paths bank 34 25 493 1428 :=
  onePath (lift r71 24 (by decide) w1265)
theorem w1267 : Paths bank 31 23 451 816 :=
  forget (insert (lift r67 21 (by decide) w1040)
    (single (lift r68 20 (by decide) w1047)) (by decide))
theorem w1268 : Paths bank 30 25 467 816 :=
  onePath (lift r66 22 (by decide) w1267)
theorem w1269 : Paths bank 61 23 451 956 :=
  forget (insert (lift r109 22 (by decide) w1134)
    (insert (lift r107 22 (by decide) w1130)
    (single (lift r108 22 (by decide) w1132)) (by decide)) (by decide))
theorem w1270 : Paths bank 60 25 467 956 :=
  onePath (lift r106 22 (by decide) w1269)
theorem w1271 : Paths bank 77 24 451 956 :=
  forget (insert (lift r122 23 (by decide) w1134)
    (insert (lift r120 23 (by decide) w1130)
    (single (lift r121 23 (by decide) w1132)) (by decide)) (by decide))
theorem w1272 : Paths bank 76 25 467 956 :=
  onePath (lift r119 23 (by decide) w1271)
theorem w1273 : Paths bank 59 24 481 2728 :=
  forget (insert (lift r105 23 (by decide) w1272)
    (insert (lift r103 23 (by decide) w1268)
    (single (lift r104 23 (by decide) w1270)) (by decide)) (by decide))
theorem w1274 : Paths bank 58 25 495 2728 :=
  onePath (lift r102 23 (by decide) w1273)
theorem w1275 : Paths bank 71 25 481 2728 :=
  forget (insert (lift r115 24 (by decide) w1272)
    (insert (lift r113 24 (by decide) w1268)
    (single (lift r114 24 (by decide) w1270)) (by decide)) (by decide))
theorem w1276 : Paths bank 70 25 495 2728 :=
  onePath (lift r112 24 (by decide) w1275)
theorem w1277 : Paths bank 33 21 453 448 :=
  onePath (lift r70 20 (by decide) w874)
theorem w1278 : Paths bank 32 23 469 448 :=
  onePath (lift r69 20 (by decide) w1277)
theorem w1279 : Paths bank 30 22 435 400 :=
  onePath (lift r66 19 (by decide) w939)
theorem w1280 : Paths bank 61 20 419 624 :=
  forget (insert (lift r109 19 (by decide) w1045)
    (insert (lift r107 19 (by decide) w1041)
    (single (lift r108 19 (by decide) w1043)) (by decide)) (by decide))
theorem w1281 : Paths bank 60 22 435 624 :=
  onePath (lift r106 19 (by decide) w1280)
theorem w1282 : Paths bank 77 21 419 624 :=
  forget (insert (lift r122 20 (by decide) w1045)
    (insert (lift r120 20 (by decide) w1041)
    (single (lift r121 20 (by decide) w1043)) (by decide)) (by decide))
theorem w1283 : Paths bank 76 22 435 624 :=
  onePath (lift r119 20 (by decide) w1282)
theorem w1284 : Paths bank 143 22 453 1648 :=
  forget (insert (lift r144 21 (by decide) w1283)
    (insert (lift r142 21 (by decide) w1279)
    (single (lift r143 21 (by decide) w1281)) (by decide)) (by decide))
theorem w1285 : Paths bank 142 22 469 1648 :=
  onePath (lift r141 21 (by decide) w1284)
theorem w1286 : Paths bank 75 24 481 2096 :=
  forget (insert (lift r117 22 (by decide) w1278)
    (single (lift r118 21 (by decide) w1285)) (by decide))
theorem w1287 : Paths bank 377 25 495 2096 :=
  onePath (lift r150 23 (by decide) w1286)
theorem w1288 : Paths bank 16 24 507 14339 :=
  forget (insert (lift r47 23 (by decide) w1276)
    (insert (lift r50 23 (by decide) w1287)
    (insert (lift r46 23 (by decide) w1274)
    (insert (lift r43 23 (by decide) w1266)
    (insert (lift r38 23 (by decide) w1138)
    (insert (lift r42 23 (by decide) w1264)
    (insert (lift r41 23 (by decide) w1247)
    (single (lift r39 23 (by decide) w1245)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1289 : Paths bank 15 22 523 14339 :=
  onePath (lift r37 21 (by decide) w1288)
theorem w1290 : Paths bank 4 25 507 14339 :=
  forget (insert (lift r13 24 (by decide) w1276)
    (insert (lift r16 24 (by decide) w1287)
    (insert (lift r12 24 (by decide) w1274)
    (insert (lift r9 24 (by decide) w1266)
    (insert (lift r4 24 (by decide) w1138)
    (insert (lift r8 24 (by decide) w1264)
    (insert (lift r7 24 (by decide) w1247)
    (single (lift r5 24 (by decide) w1245)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1291 : Paths bank 21 22 523 14339 :=
  onePath (lift r56 21 (by decide) w1290)
theorem w1292 : Paths bank 33 19 453 256 :=
  onePath (lift r70 18 (by decide) w944)
theorem w1293 : Paths bank 32 21 469 256 :=
  onePath (lift r69 18 (by decide) w1292)
theorem w1294 : Paths bank 143 20 453 2176 :=
  forget (insert (lift r144 19 (by decide) w952)
    (insert (lift r142 19 (by decide) w948)
    (single (lift r143 19 (by decide) w950)) (by decide)) (by decide))
theorem w1295 : Paths bank 142 20 469 2176 :=
  onePath (lift r141 19 (by decide) w1294)
theorem w1296 : Paths bank 31 22 483 2432 :=
  forget (insert (lift r67 20 (by decide) w1293)
    (single (lift r68 19 (by decide) w1295)) (by decide))
theorem w1297 : Paths bank 30 24 499 2432 :=
  onePath (lift r66 21 (by decide) w1296)
theorem w1298 : Paths bank 30 23 467 992 :=
  onePath (lift r66 20 (by decide) w1054)
theorem w1299 : Paths bank 61 21 451 1648 :=
  forget (insert (lift r109 20 (by decide) w1283)
    (insert (lift r107 20 (by decide) w1279)
    (single (lift r108 20 (by decide) w1281)) (by decide)) (by decide))
theorem w1300 : Paths bank 60 23 467 1648 :=
  onePath (lift r106 20 (by decide) w1299)
theorem w1301 : Paths bank 77 22 451 1648 :=
  forget (insert (lift r122 21 (by decide) w1283)
    (insert (lift r120 21 (by decide) w1279)
    (single (lift r121 21 (by decide) w1281)) (by decide)) (by decide))
theorem w1302 : Paths bank 76 23 467 1648 :=
  onePath (lift r119 21 (by decide) w1301)
theorem w1303 : Paths bank 61 22 483 4288 :=
  forget (insert (lift r109 21 (by decide) w1302)
    (insert (lift r107 21 (by decide) w1298)
    (single (lift r108 21 (by decide) w1300)) (by decide)) (by decide))
theorem w1304 : Paths bank 60 24 499 4288 :=
  onePath (lift r106 21 (by decide) w1303)
theorem w1305 : Paths bank 77 23 483 4288 :=
  forget (insert (lift r122 22 (by decide) w1302)
    (insert (lift r120 22 (by decide) w1298)
    (single (lift r121 22 (by decide) w1300)) (by decide)) (by decide))
theorem w1306 : Paths bank 76 24 499 4288 :=
  onePath (lift r119 22 (by decide) w1305)
theorem w1307 : Paths bank 29 23 511 11008 :=
  forget (insert (lift r65 22 (by decide) w1306)
    (insert (lift r63 22 (by decide) w1297)
    (single (lift r64 22 (by decide) w1304)) (by decide)) (by decide))
theorem w1308 : Paths bank 28 22 525 11008 :=
  onePath (lift r62 21 (by decide) w1307)
theorem w1309 : Paths bank 35 24 511 11008 :=
  forget (insert (lift r74 23 (by decide) w1306)
    (insert (lift r72 23 (by decide) w1297)
    (single (lift r73 23 (by decide) w1304)) (by decide)) (by decide))
theorem w1310 : Paths bank 34 22 525 11008 :=
  onePath (lift r71 21 (by decide) w1309)
theorem w1311 : Paths bank 31 20 483 2304 :=
  onePath (lift r68 17 (by decide) w963)
theorem w1312 : Paths bank 30 22 499 2304 :=
  onePath (lift r66 19 (by decide) w1311)
theorem w1313 : Paths bank 61 20 483 5376 :=
  forget (insert (lift r109 19 (by decide) w1067)
    (insert (lift r107 19 (by decide) w1063)
    (single (lift r108 19 (by decide) w1065)) (by decide)) (by decide))
theorem w1314 : Paths bank 60 22 499 5376 :=
  onePath (lift r106 19 (by decide) w1313)
theorem w1315 : Paths bank 77 21 483 5376 :=
  forget (insert (lift r122 20 (by decide) w1067)
    (insert (lift r120 20 (by decide) w1063)
    (single (lift r121 20 (by decide) w1065)) (by decide)) (by decide))
theorem w1316 : Paths bank 76 22 499 5376 :=
  onePath (lift r119 20 (by decide) w1315)
theorem w1317 : Paths bank 59 21 513 13056 :=
  forget (insert (lift r105 20 (by decide) w1316)
    (insert (lift r103 20 (by decide) w1312)
    (single (lift r104 20 (by decide) w1314)) (by decide)) (by decide))
theorem w1318 : Paths bank 58 22 527 13056 :=
  onePath (lift r102 20 (by decide) w1317)
theorem w1319 : Paths bank 71 22 513 13056 :=
  forget (insert (lift r115 21 (by decide) w1316)
    (insert (lift r113 21 (by decide) w1312)
    (single (lift r114 21 (by decide) w1314)) (by decide)) (by decide))
theorem w1320 : Paths bank 70 22 527 13056 :=
  onePath (lift r112 21 (by decide) w1319)
theorem w1321 : Paths bank 30 19 467 512 :=
  onePath (lift r66 16 (by decide) w857)
theorem w1322 : Paths bank 61 17 451 2304 :=
  forget (insert (lift r109 16 (by decide) w961)
    (insert (lift r107 16 (by decide) w957)
    (single (lift r108 16 (by decide) w959)) (by decide)) (by decide))
theorem w1323 : Paths bank 60 19 467 2304 :=
  onePath (lift r106 16 (by decide) w1322)
theorem w1324 : Paths bank 77 18 451 2304 :=
  forget (insert (lift r122 17 (by decide) w961)
    (insert (lift r120 17 (by decide) w957)
    (single (lift r121 17 (by decide) w959)) (by decide)) (by decide))
theorem w1325 : Paths bank 76 19 467 2304 :=
  onePath (lift r119 17 (by decide) w1324)
theorem w1326 : Paths bank 143 19 485 5120 :=
  forget (insert (lift r144 18 (by decide) w1325)
    (insert (lift r142 18 (by decide) w1321)
    (single (lift r143 18 (by decide) w1323)) (by decide)) (by decide))
theorem w1327 : Paths bank 142 19 501 5120 :=
  onePath (lift r141 18 (by decide) w1326)
theorem w1328 : Paths bank 75 21 513 5120 :=
  onePath (lift r118 18 (by decide) w1327)
theorem w1329 : Paths bank 377 22 527 5120 :=
  onePath (lift r150 20 (by decide) w1328)
theorem w1330 : Paths bank 16 21 539 91340 :=
  forget (insert (lift r47 20 (by decide) w1320)
    (insert (lift r50 20 (by decide) w1329)
    (insert (lift r46 20 (by decide) w1318)
    (insert (lift r43 20 (by decide) w1310)
    (insert (lift r38 20 (by decide) w1071)
    (insert (lift r42 20 (by decide) w1308)
    (insert (lift r41 20 (by decide) w1291)
    (single (lift r39 20 (by decide) w1289)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1331 : Paths bank 15 19 555 91340 :=
  onePath (lift r37 18 (by decide) w1330)
theorem w1332 : Paths bank 4 22 539 91340 :=
  forget (insert (lift r13 21 (by decide) w1320)
    (insert (lift r16 21 (by decide) w1329)
    (insert (lift r12 21 (by decide) w1318)
    (insert (lift r9 21 (by decide) w1310)
    (insert (lift r4 21 (by decide) w1071)
    (insert (lift r8 21 (by decide) w1308)
    (insert (lift r7 21 (by decide) w1291)
    (single (lift r5 21 (by decide) w1289)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1333 : Paths bank 21 19 555 91340 :=
  onePath (lift r56 18 (by decide) w1332)
theorem w1334 : Paths bank 143 17 485 2048 :=
  forget (insert (lift r144 16 (by decide) w864)
    (single (lift r143 16 (by decide) w862)) (by decide))
theorem w1335 : Paths bank 142 17 501 2048 :=
  onePath (lift r141 16 (by decide) w1334)
theorem w1336 : Paths bank 31 19 515 2048 :=
  onePath (lift r68 16 (by decide) w1335)
theorem w1337 : Paths bank 30 21 531 2048 :=
  onePath (lift r66 18 (by decide) w1336)
theorem w1338 : Paths bank 30 20 499 1024 :=
  onePath (lift r66 17 (by decide) w968)
theorem w1339 : Paths bank 61 18 483 5120 :=
  forget (insert (lift r109 17 (by decide) w1325)
    (insert (lift r107 17 (by decide) w1321)
    (single (lift r108 17 (by decide) w1323)) (by decide)) (by decide))
theorem w1340 : Paths bank 60 20 499 5120 :=
  onePath (lift r106 17 (by decide) w1339)
theorem w1341 : Paths bank 77 19 483 5120 :=
  forget (insert (lift r122 18 (by decide) w1325)
    (insert (lift r120 18 (by decide) w1321)
    (single (lift r121 18 (by decide) w1323)) (by decide)) (by decide))
theorem w1342 : Paths bank 76 20 499 5120 :=
  onePath (lift r119 18 (by decide) w1341)
theorem w1343 : Paths bank 61 19 515 11264 :=
  forget (insert (lift r109 18 (by decide) w1342)
    (insert (lift r107 18 (by decide) w1338)
    (single (lift r108 18 (by decide) w1340)) (by decide)) (by decide))
theorem w1344 : Paths bank 60 21 531 11264 :=
  onePath (lift r106 18 (by decide) w1343)
theorem w1345 : Paths bank 77 20 515 11264 :=
  forget (insert (lift r122 19 (by decide) w1342)
    (insert (lift r120 19 (by decide) w1338)
    (single (lift r121 19 (by decide) w1340)) (by decide)) (by decide))
theorem w1346 : Paths bank 76 21 531 11264 :=
  onePath (lift r119 19 (by decide) w1345)
theorem w1347 : Paths bank 29 20 543 24576 :=
  forget (insert (lift r65 19 (by decide) w1346)
    (insert (lift r63 19 (by decide) w1337)
    (single (lift r64 19 (by decide) w1344)) (by decide)) (by decide))
theorem w1348 : Paths bank 28 19 557 24576 :=
  onePath (lift r62 18 (by decide) w1347)
theorem w1349 : Paths bank 35 21 543 24576 :=
  forget (insert (lift r74 20 (by decide) w1346)
    (insert (lift r72 20 (by decide) w1337)
    (single (lift r73 20 (by decide) w1344)) (by decide)) (by decide))
theorem w1350 : Paths bank 34 19 557 24576 :=
  onePath (lift r71 18 (by decide) w1349)
theorem w1351 : Paths bank 61 17 515 4096 :=
  forget (insert (lift r109 16 (by decide) w975)
    (single (lift r108 16 (by decide) w973)) (by decide))
theorem w1352 : Paths bank 60 19 531 4096 :=
  onePath (lift r106 16 (by decide) w1351)
theorem w1353 : Paths bank 77 18 515 4096 :=
  forget (insert (lift r122 17 (by decide) w975)
    (single (lift r121 17 (by decide) w973)) (by decide))
theorem w1354 : Paths bank 76 19 531 4096 :=
  onePath (lift r119 17 (by decide) w1353)
theorem w1355 : Paths bank 59 18 545 8192 :=
  forget (insert (lift r105 17 (by decide) w1354)
    (single (lift r104 17 (by decide) w1352)) (by decide))
theorem w1356 : Paths bank 58 19 559 8192 :=
  onePath (lift r102 17 (by decide) w1355)
theorem w1357 : Paths bank 71 19 545 8192 :=
  forget (insert (lift r115 18 (by decide) w1354)
    (single (lift r114 18 (by decide) w1352)) (by decide))
theorem w1358 : Paths bank 70 19 559 8192 :=
  onePath (lift r112 18 (by decide) w1357)
theorem w1359 : Paths bank 16 18 571 259471 :=
  forget (insert (lift r47 17 (by decide) w1358)
    (insert (lift r46 17 (by decide) w1356)
    (insert (lift r43 17 (by decide) w1350)
    (insert (lift r38 17 (by decide) w979)
    (insert (lift r42 17 (by decide) w1348)
    (insert (lift r41 17 (by decide) w1333)
    (single (lift r39 17 (by decide) w1331)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1360 : Paths bank 15 16 587 259471 :=
  onePath (lift r37 15 (by decide) w1359)
theorem w1361 : Paths bank 4 19 571 259471 :=
  forget (insert (lift r13 18 (by decide) w1358)
    (insert (lift r12 18 (by decide) w1356)
    (insert (lift r9 18 (by decide) w1350)
    (insert (lift r4 18 (by decide) w979)
    (insert (lift r8 18 (by decide) w1348)
    (insert (lift r7 18 (by decide) w1333)
    (single (lift r5 18 (by decide) w1331)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1362 : Paths bank 21 16 587 259471 :=
  onePath (lift r56 15 (by decide) w1361)
theorem w1363 : Paths bank 16 15 603 524065 :=
  forget (insert (lift r38 14 (by decide) w872)
    (insert (lift r41 14 (by decide) w1362)
    (single (lift r39 14 (by decide) w1360)) (by decide)) (by decide))
theorem w1364 : Paths bank 15 13 619 524065 :=
  onePath (lift r37 12 (by decide) w1363)
theorem w1365 : Paths bank 4 16 603 524065 :=
  forget (insert (lift r4 15 (by decide) w872)
    (insert (lift r7 15 (by decide) w1362)
    (single (lift r5 15 (by decide) w1360)) (by decide)) (by decide))
theorem w1366 : Paths bank 21 13 619 524065 :=
  onePath (lift r56 12 (by decide) w1365)
theorem w1367 : Paths bank 16 12 635 1050470 :=
  forget (insert (lift r38 11 (by decide) w778)
    (insert (lift r41 11 (by decide) w1366)
    (single (lift r39 11 (by decide) w1364)) (by decide)) (by decide))
theorem w1368 : Paths bank 15 10 651 1050470 :=
  onePath (lift r37 9 (by decide) w1367)
theorem w1369 : Paths bank 4 13 635 1050470 :=
  forget (insert (lift r4 12 (by decide) w778)
    (insert (lift r7 12 (by decide) w1366)
    (single (lift r5 12 (by decide) w1364)) (by decide)) (by decide))
theorem w1370 : Paths bank 21 10 651 1050470 :=
  onePath (lift r56 9 (by decide) w1369)
theorem w1371 : Paths bank 16 9 667 2102012 :=
  forget (insert (lift r38 8 (by decide) w685)
    (insert (lift r41 8 (by decide) w1370)
    (single (lift r39 8 (by decide) w1368)) (by decide)) (by decide))
theorem w1372 : Paths bank 15 7 683 2102012 :=
  onePath (lift r37 6 (by decide) w1371)
theorem w1373 : Paths bank 4 10 667 2102012 :=
  forget (insert (lift r4 9 (by decide) w685)
    (insert (lift r7 9 (by decide) w1370)
    (single (lift r5 9 (by decide) w1368)) (by decide)) (by decide))
theorem w1374 : Paths bank 21 7 683 2102012 :=
  onePath (lift r56 6 (by decide) w1373)
theorem w1375 : Paths bank 16 6 699 4204518 :=
  forget (insert (lift r38 5 (by decide) w611)
    (insert (lift r41 5 (by decide) w1374)
    (single (lift r39 5 (by decide) w1372)) (by decide)) (by decide))
theorem w1376 : Paths bank 15 4 715 4204518 :=
  onePath (lift r37 3 (by decide) w1375)
theorem w1377 : Paths bank 4 7 699 4204518 :=
  forget (insert (lift r4 6 (by decide) w611)
    (insert (lift r7 6 (by decide) w1374)
    (single (lift r5 6 (by decide) w1372)) (by decide)) (by decide))
theorem w1378 : Paths bank 21 4 715 4204518 :=
  onePath (lift r56 3 (by decide) w1377)
theorem w1379 : Paths bank 16 3 731 8409264 :=
  forget (insert (lift r38 2 (by decide) w560)
    (insert (lift r41 2 (by decide) w1378)
    (single (lift r39 2 (by decide) w1376)) (by decide)) (by decide))
theorem w1380 : Paths bank 15 1 747 8409264 :=
  onePath (lift r37 0 (by decide) w1379)
theorem w1381 : Paths bank 4 4 731 8409264 :=
  forget (insert (lift r4 3 (by decide) w560)
    (insert (lift r7 3 (by decide) w1378)
    (single (lift r5 3 (by decide) w1376)) (by decide)) (by decide))
theorem w1382 : Paths bank 21 1 747 8409264 :=
  onePath (lift r56 0 (by decide) w1381)
theorem w1383 : Paths bank 4 1 763 16818635 :=
  forget (insert (lift r4 0 (by decide) w531)
    (insert (lift r7 0 (by decide) w1382)
    (single (lift r5 0 (by decide) w1380)) (by decide)) (by decide))
theorem w1384 : Paths bank 3 0 779 16818635 :=
  onePath (lift r3 0 (by decide) w1383)
theorem w1385 : Paths bank 2 0 796 16818635 :=
  onePath (lift r1 0 (by decide) w1384)
theorem w1386 : Paths bank 1 0 805 16818635 :=
  onePath (lift r0 0 (by decide) w1385)

theorem count808 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 808 16818635 :=
  every_path hm ext periodic w1386

end Diagonal.Choice.Detour.Network.First
#print axioms Diagonal.Choice.Detour.Network.First.count360
#print axioms Diagonal.Choice.Detour.Network.First.count424
#print axioms Diagonal.Choice.Detour.Network.First.count552
#print axioms Diagonal.Choice.Detour.Network.First.count808
