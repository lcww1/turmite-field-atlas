import Third

/-! Positive branches of the dynamic programme. -/
namespace Diagonal.Choice.Detour.Network.Third
set_option maxRecDepth 8192
set_option maxHeartbeats 5000000

theorem r0 : Rule bank 1 2 0 0 false 9 712 :=
  rule rowCore0 (List.getElem_mem (l:=bank) (n:=0) (by decide))
theorem r1 : Rule bank 2 3 0 0 false 17 196766 :=
  rule rowCore1 (List.getElem_mem (l:=bank) (n:=1) (by decide))
theorem r3 : Rule bank 3 4 0 1 false 16 74119 :=
  rule rowCore3 (List.getElem_mem (l:=bank) (n:=3) (by decide))
theorem r5 : Rule bank 4 15 1 1 true 16 74503 :=
  rule rowCore5 (List.getElem_mem (l:=bank) (n:=5) (by decide))
theorem r37 : Rule bank 15 16 1 3 true 16 104707 :=
  rule rowCore37 (List.getElem_mem (l:=bank) (n:=37) (by decide))
theorem r39 : Rule bank 16 15 1 2 true 16 100615 :=
  rule rowCore39 (List.getElem_mem (l:=bank) (n:=39) (by decide))
theorem r46 : Rule bank 16 58 1 2 true 12 6727 :=
  rule rowCore46 (List.getElem_mem (l:=bank) (n:=46) (by decide))
theorem r102 : Rule bank 58 59 2 1 true 14 26765 :=
  rule rowCore102 (List.getElem_mem (l:=bank) (n:=102) (by decide))
theorem r161 : Rule bank 59 518 1 2 true 16 100494 :=
  rule rowReturn4 (List.getElem_mem (l:=bank) (n:=161) (by decide))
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
theorem w1 : Paths bank 647 0 2 1 :=
  onePath (lift r185 0 (by decide) done)
theorem w2 : Paths bank 646 0 6 1 :=
  onePath (lift r184 0 (by decide) w1)
theorem w3 : Paths bank 645 0 13 1 :=
  onePath (lift r183 0 (by decide) w2)
theorem w4 : Paths bank 644 0 22 1 :=
  onePath (lift r182 0 (by decide) w3)
theorem w5 : Paths bank 643 0 35 1 :=
  onePath (lift r181 0 (by decide) w4)
theorem w6 : Paths bank 642 0 49 1 :=
  onePath (lift r180 0 (by decide) w5)
theorem w7 : Paths bank 641 0 63 1 :=
  onePath (lift r179 0 (by decide) w6)
theorem w8 : Paths bank 640 0 82 1 :=
  onePath (lift r178 0 (by decide) w7)
theorem w9 : Paths bank 523 1 104 1 :=
  onePath (lift r177 0 (by decide) w8)
theorem w10 : Paths bank 522 3 124 1 :=
  onePath (lift r173 0 (by decide) w9)
theorem w11 : Paths bank 521 3 148 1 :=
  onePath (lift r172 2 (by decide) w10)
theorem w12 : Paths bank 520 4 174 1 :=
  onePath (lift r171 2 (by decide) w11)
theorem w13 : Paths bank 519 5 196 1 :=
  onePath (lift r170 3 (by decide) w12)
theorem w14 : Paths bank 518 7 217 1 :=
  onePath (lift r169 4 (by decide) w13)
theorem w15 : Paths bank 59 6 233 1 :=
  onePath (lift r161 5 (by decide) w14)
theorem w16 : Paths bank 58 7 247 1 :=
  onePath (lift r102 5 (by decide) w15)
theorem r47 : Rule bank 16 70 1 2 true 12 6295 :=
  rule rowCore47 (List.getElem_mem (l:=bank) (n:=47) (by decide))
theorem r112 : Rule bank 70 71 1 1 true 14 18605 :=
  rule rowCore112 (List.getElem_mem (l:=bank) (n:=112) (by decide))
theorem r163 : Rule bank 71 518 1 1 true 16 74382 :=
  rule rowReturn6 (List.getElem_mem (l:=bank) (n:=163) (by decide))
theorem w17 : Paths bank 71 7 233 1 :=
  onePath (lift r163 6 (by decide) w14)
theorem w18 : Paths bank 70 7 247 1 :=
  onePath (lift r112 6 (by decide) w17)
theorem w19 : Paths bank 16 6 259 2 :=
  forget (insert (lift r47 5 (by decide) w18)
    (single (lift r46 5 (by decide) w16)) (by decide))
theorem w20 : Paths bank 15 4 275 2 :=
  onePath (lift r37 3 (by decide) w19)
theorem r41 : Rule bank 16 21 1 2 true 16 98887 :=
  rule rowCore41 (List.getElem_mem (l:=bank) (n:=41) (by decide))
theorem r56 : Rule bank 21 4 1 4 true 16 74179 :=
  rule rowCore56 (List.getElem_mem (l:=bank) (n:=56) (by decide))
theorem r12 : Rule bank 4 58 1 1 true 12 4807 :=
  rule rowCore12 (List.getElem_mem (l:=bank) (n:=12) (by decide))
theorem r13 : Rule bank 4 70 1 1 true 12 4663 :=
  rule rowCore13 (List.getElem_mem (l:=bank) (n:=13) (by decide))
theorem w21 : Paths bank 4 7 259 2 :=
  forget (insert (lift r13 6 (by decide) w18)
    (single (lift r12 6 (by decide) w16)) (by decide))
theorem w22 : Paths bank 21 4 275 2 :=
  onePath (lift r56 3 (by decide) w21)
theorem w23 : Paths bank 16 3 291 4 :=
  forget (insert (lift r41 2 (by decide) w22)
    (single (lift r39 2 (by decide) w20)) (by decide))
theorem w24 : Paths bank 15 1 307 4 :=
  onePath (lift r37 0 (by decide) w23)
theorem r7 : Rule bank 4 21 1 1 true 16 73927 :=
  rule rowCore7 (List.getElem_mem (l:=bank) (n:=7) (by decide))
theorem w25 : Paths bank 4 4 291 4 :=
  forget (insert (lift r7 3 (by decide) w22)
    (single (lift r5 3 (by decide) w20)) (by decide))
theorem w26 : Paths bank 21 1 307 4 :=
  onePath (lift r56 0 (by decide) w25)
theorem w27 : Paths bank 4 1 323 8 :=
  forget (insert (lift r7 0 (by decide) w26)
    (single (lift r5 0 (by decide) w24)) (by decide))
theorem w28 : Paths bank 3 0 339 8 :=
  onePath (lift r3 0 (by decide) w27)
theorem w29 : Paths bank 2 0 356 8 :=
  onePath (lift r1 0 (by decide) w28)
theorem w30 : Paths bank 1 0 365 8 :=
  onePath (lift r0 0 (by decide) w29)

theorem count368 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 368 8 :=
  every_path hm ext periodic w30

theorem r48 : Rule bank 16 90 1 2 true 13 12583 :=
  rule rowCore48 (List.getElem_mem (l:=bank) (n:=48) (by decide))
theorem r128 : Rule bank 90 91 1 2 true 14 18523 :=
  rule rowCore128 (List.getElem_mem (l:=bank) (n:=128) (by decide))
theorem r165 : Rule bank 91 518 1 1 true 15 37262 :=
  rule rowReturn8 (List.getElem_mem (l:=bank) (n:=165) (by decide))
theorem r174 : Rule bank 523 524 2 1 true 20 1222826 :=
  rule rowReturn17 (List.getElem_mem (l:=bank) (n:=174) (by decide))
theorem r175 : Rule bank 524 525 2 1 true 20 1354026 :=
  rule rowReturn18 (List.getElem_mem (l:=bank) (n:=175) (by decide))
theorem r176 : Rule bank 525 522 1 1 true 20 1222826 :=
  rule rowReturn19 (List.getElem_mem (l:=bank) (n:=176) (by decide))
theorem w31 : Paths bank 525 3 144 1 :=
  onePath (lift r176 2 (by decide) w10)
theorem w32 : Paths bank 524 4 164 1 :=
  onePath (lift r175 2 (by decide) w31)
theorem w33 : Paths bank 523 5 184 1 :=
  onePath (lift r174 3 (by decide) w32)
theorem w34 : Paths bank 522 7 204 1 :=
  onePath (lift r173 4 (by decide) w33)
theorem w35 : Paths bank 521 7 228 1 :=
  onePath (lift r172 6 (by decide) w34)
theorem w36 : Paths bank 520 8 254 1 :=
  onePath (lift r171 6 (by decide) w35)
theorem w37 : Paths bank 519 9 276 1 :=
  onePath (lift r170 7 (by decide) w36)
theorem w38 : Paths bank 518 11 297 1 :=
  onePath (lift r169 8 (by decide) w37)
theorem w39 : Paths bank 91 11 312 1 :=
  onePath (lift r165 10 (by decide) w38)
theorem w40 : Paths bank 90 10 326 1 :=
  onePath (lift r128 9 (by decide) w39)
theorem r49 : Rule bank 16 94 1 2 true 13 13447 :=
  rule rowCore49 (List.getElem_mem (l:=bank) (n:=49) (by decide))
theorem r132 : Rule bank 94 95 1 1 true 14 24859 :=
  rule rowCore132 (List.getElem_mem (l:=bank) (n:=132) (by decide))
theorem r166 : Rule bank 95 518 1 2 true 15 50318 :=
  rule rowReturn9 (List.getElem_mem (l:=bank) (n:=166) (by decide))
theorem w41 : Paths bank 95 10 312 1 :=
  onePath (lift r166 9 (by decide) w38)
theorem w42 : Paths bank 94 10 326 1 :=
  onePath (lift r132 9 (by decide) w41)
theorem w43 : Paths bank 16 9 339 2 :=
  forget (insert (lift r48 8 (by decide) w40)
    (single (lift r49 8 (by decide) w42)) (by decide))
theorem w44 : Paths bank 15 7 355 2 :=
  onePath (lift r37 6 (by decide) w43)
theorem r14 : Rule bank 4 90 1 1 true 13 9319 :=
  rule rowCore14 (List.getElem_mem (l:=bank) (n:=14) (by decide))
theorem r15 : Rule bank 4 94 1 1 true 13 9607 :=
  rule rowCore15 (List.getElem_mem (l:=bank) (n:=15) (by decide))
theorem w45 : Paths bank 4 10 339 2 :=
  forget (insert (lift r14 9 (by decide) w40)
    (single (lift r15 9 (by decide) w42)) (by decide))
theorem w46 : Paths bank 21 7 355 2 :=
  onePath (lift r56 6 (by decide) w45)
theorem w47 : Paths bank 16 6 371 4 :=
  forget (insert (lift r41 5 (by decide) w46)
    (single (lift r39 5 (by decide) w44)) (by decide))
theorem w48 : Paths bank 15 4 387 4 :=
  onePath (lift r37 3 (by decide) w47)
theorem w49 : Paths bank 4 7 371 4 :=
  forget (insert (lift r7 6 (by decide) w46)
    (single (lift r5 6 (by decide) w44)) (by decide))
theorem w50 : Paths bank 21 4 387 4 :=
  onePath (lift r56 3 (by decide) w49)
theorem w51 : Paths bank 16 3 403 8 :=
  forget (insert (lift r41 2 (by decide) w50)
    (single (lift r39 2 (by decide) w48)) (by decide))
theorem w52 : Paths bank 15 1 419 8 :=
  onePath (lift r37 0 (by decide) w51)
theorem w53 : Paths bank 4 4 403 8 :=
  forget (insert (lift r7 3 (by decide) w50)
    (single (lift r5 3 (by decide) w48)) (by decide))
theorem w54 : Paths bank 21 1 419 8 :=
  onePath (lift r56 0 (by decide) w53)
theorem w55 : Paths bank 4 1 435 16 :=
  forget (insert (lift r7 0 (by decide) w54)
    (single (lift r5 0 (by decide) w52)) (by decide))
theorem w56 : Paths bank 3 0 451 16 :=
  onePath (lift r3 0 (by decide) w55)
theorem r2 : Rule bank 2 23 0 0 false 15 49310 :=
  rule rowCore2 (List.getElem_mem (l:=bank) (n:=2) (by decide))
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
theorem r42 : Rule bank 16 28 1 2 true 14 25735 :=
  rule rowCore42 (List.getElem_mem (l:=bank) (n:=42) (by decide))
theorem r62 : Rule bank 28 29 1 2 true 14 25739 :=
  rule rowCore62 (List.getElem_mem (l:=bank) (n:=62) (by decide))
theorem r64 : Rule bank 29 60 1 2 true 12 6727 :=
  rule rowCore64 (List.getElem_mem (l:=bank) (n:=64) (by decide))
theorem r106 : Rule bank 60 61 3 1 true 16 110872 :=
  rule rowCore106 (List.getElem_mem (l:=bank) (n:=106) (by decide))
theorem r108 : Rule bank 61 60 1 2 true 16 106780 :=
  rule rowCore108 (List.getElem_mem (l:=bank) (n:=108) (by decide))
theorem r162 : Rule bank 61 518 1 2 true 18 401692 :=
  rule rowReturn5 (List.getElem_mem (l:=bank) (n:=162) (by decide))
theorem w57 : Paths bank 61 6 235 1 :=
  onePath (lift r162 5 (by decide) w14)
theorem w58 : Paths bank 60 8 251 1 :=
  onePath (lift r106 5 (by decide) w57)
theorem r109 : Rule bank 61 76 1 2 true 16 100444 :=
  rule rowCore109 (List.getElem_mem (l:=bank) (n:=109) (by decide))
theorem r119 : Rule bank 76 77 2 1 true 16 74584 :=
  rule rowCore119 (List.getElem_mem (l:=bank) (n:=119) (by decide))
theorem r164 : Rule bank 77 518 1 1 true 18 297244 :=
  rule rowReturn7 (List.getElem_mem (l:=bank) (n:=164) (by decide))
theorem w59 : Paths bank 77 7 235 1 :=
  onePath (lift r164 6 (by decide) w14)
theorem w60 : Paths bank 76 8 251 1 :=
  onePath (lift r119 6 (by decide) w59)
theorem w61 : Paths bank 61 7 267 2 :=
  forget (insert (lift r109 6 (by decide) w60)
    (single (lift r108 6 (by decide) w58)) (by decide))
theorem w62 : Paths bank 60 9 283 2 :=
  onePath (lift r106 6 (by decide) w61)
theorem r65 : Rule bank 29 76 1 2 true 12 6295 :=
  rule rowCore65 (List.getElem_mem (l:=bank) (n:=65) (by decide))
theorem r121 : Rule bank 77 60 1 1 true 16 76060 :=
  rule rowCore121 (List.getElem_mem (l:=bank) (n:=121) (by decide))
theorem r122 : Rule bank 77 76 1 1 true 16 74332 :=
  rule rowCore122 (List.getElem_mem (l:=bank) (n:=122) (by decide))
theorem w63 : Paths bank 77 8 267 2 :=
  forget (insert (lift r122 7 (by decide) w60)
    (single (lift r121 7 (by decide) w58)) (by decide))
theorem w64 : Paths bank 76 9 283 2 :=
  onePath (lift r119 7 (by decide) w63)
theorem w65 : Paths bank 29 8 295 4 :=
  forget (insert (lift r65 7 (by decide) w64)
    (single (lift r64 7 (by decide) w62)) (by decide))
theorem w66 : Paths bank 28 7 309 4 :=
  onePath (lift r62 6 (by decide) w65)
theorem r43 : Rule bank 16 34 1 2 true 14 24871 :=
  rule rowCore43 (List.getElem_mem (l:=bank) (n:=43) (by decide))
theorem r71 : Rule bank 34 35 1 3 true 14 18539 :=
  rule rowCore71 (List.getElem_mem (l:=bank) (n:=71) (by decide))
theorem r73 : Rule bank 35 60 1 1 true 12 4807 :=
  rule rowCore73 (List.getElem_mem (l:=bank) (n:=73) (by decide))
theorem r74 : Rule bank 35 76 1 1 true 12 4663 :=
  rule rowCore74 (List.getElem_mem (l:=bank) (n:=74) (by decide))
theorem w67 : Paths bank 35 9 295 4 :=
  forget (insert (lift r74 8 (by decide) w64)
    (single (lift r73 8 (by decide) w62)) (by decide))
theorem w68 : Paths bank 34 7 309 4 :=
  onePath (lift r71 6 (by decide) w67)
theorem w69 : Paths bank 16 6 323 8 :=
  forget (insert (lift r43 5 (by decide) w68)
    (single (lift r42 5 (by decide) w66)) (by decide))
theorem w70 : Paths bank 15 4 339 8 :=
  onePath (lift r37 3 (by decide) w69)
theorem r8 : Rule bank 4 28 1 1 true 14 18823 :=
  rule rowCore8 (List.getElem_mem (l:=bank) (n:=8) (by decide))
theorem r9 : Rule bank 4 34 1 1 true 14 18535 :=
  rule rowCore9 (List.getElem_mem (l:=bank) (n:=9) (by decide))
theorem w71 : Paths bank 4 7 323 8 :=
  forget (insert (lift r9 6 (by decide) w68)
    (single (lift r8 6 (by decide) w66)) (by decide))
theorem w72 : Paths bank 21 4 339 8 :=
  onePath (lift r56 3 (by decide) w71)
theorem w73 : Paths bank 16 3 355 16 :=
  forget (insert (lift r41 2 (by decide) w72)
    (single (lift r39 2 (by decide) w70)) (by decide))
theorem w74 : Paths bank 15 1 371 16 :=
  onePath (lift r37 0 (by decide) w73)
theorem w75 : Paths bank 4 4 355 16 :=
  forget (insert (lift r7 3 (by decide) w72)
    (single (lift r5 3 (by decide) w70)) (by decide))
theorem w76 : Paths bank 21 1 371 16 :=
  onePath (lift r56 0 (by decide) w75)
theorem w77 : Paths bank 4 1 387 32 :=
  forget (insert (lift r7 0 (by decide) w76)
    (single (lift r5 0 (by decide) w74)) (by decide))
theorem w78 : Paths bank 27 0 403 32 :=
  onePath (lift r61 0 (by decide) w77)
theorem w79 : Paths bank 26 0 417 32 :=
  onePath (lift r60 0 (by decide) w78)
theorem w80 : Paths bank 25 0 423 32 :=
  onePath (lift r59 0 (by decide) w79)
theorem w81 : Paths bank 24 0 435 32 :=
  onePath (lift r58 0 (by decide) w80)
theorem w82 : Paths bank 23 0 453 32 :=
  onePath (lift r57 0 (by decide) w81)
theorem w83 : Paths bank 2 0 468 48 :=
  forget (insert (lift r2 0 (by decide) w82)
    (single (lift r1 0 (by decide) w56)) (by decide))
theorem w84 : Paths bank 1 0 477 48 :=
  onePath (lift r0 0 (by decide) w83)

theorem count480 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 480 48 :=
  every_path hm ext periodic w84

theorem r40 : Rule bank 16 17 1 2 true 13 12871 :=
  rule rowCore40 (List.getElem_mem (l:=bank) (n:=40) (by decide))
theorem r51 : Rule bank 17 18 2 2 true 14 25227 :=
  rule rowCore51 (List.getElem_mem (l:=bank) (n:=51) (by decide))
theorem r53 : Rule bank 18 385 4 2 true 10 1225 :=
  rule rowCore53 (List.getElem_mem (l:=bank) (n:=53) (by decide))
theorem r151 : Rule bank 385 386 2 2 true 14 22606 :=
  rule rowCore151 (List.getElem_mem (l:=bank) (n:=151) (by decide))
theorem r153 : Rule bank 386 60 1 1 true 17 215216 :=
  rule rowCore153 (List.getElem_mem (l:=bank) (n:=153) (by decide))
theorem r154 : Rule bank 386 76 1 1 true 17 201392 :=
  rule rowCore154 (List.getElem_mem (l:=bank) (n:=154) (by decide))
theorem w85 : Paths bank 386 8 268 2 :=
  forget (insert (lift r154 7 (by decide) w60)
    (single (lift r153 7 (by decide) w58)) (by decide))
theorem w86 : Paths bank 385 8 282 2 :=
  onePath (lift r151 6 (by decide) w85)
theorem w87 : Paths bank 18 10 292 2 :=
  onePath (lift r53 6 (by decide) w86)
theorem w88 : Paths bank 17 10 306 2 :=
  onePath (lift r51 8 (by decide) w87)
theorem w89 : Paths bank 16 9 319 2 :=
  onePath (lift r40 8 (by decide) w88)
theorem w90 : Paths bank 15 7 335 2 :=
  onePath (lift r37 6 (by decide) w89)
theorem r6 : Rule bank 4 17 1 1 true 13 9415 :=
  rule rowCore6 (List.getElem_mem (l:=bank) (n:=6) (by decide))
theorem w91 : Paths bank 4 10 319 2 :=
  onePath (lift r6 9 (by decide) w88)
theorem w92 : Paths bank 21 7 335 2 :=
  onePath (lift r56 6 (by decide) w91)
theorem r44 : Rule bank 16 42 1 2 true 15 49447 :=
  rule rowCore44 (List.getElem_mem (l:=bank) (n:=44) (by decide))
theorem r85 : Rule bank 42 43 1 4 true 14 18547 :=
  rule rowCore85 (List.getElem_mem (l:=bank) (n:=85) (by decide))
theorem r86 : Rule bank 43 44 0 0 true 10 1165 :=
  rule rowCore86 (List.getElem_mem (l:=bank) (n:=86) (by decide))
theorem r88 : Rule bank 44 45 2 1 true 14 18646 :=
  rule rowCore88 (List.getElem_mem (l:=bank) (n:=88) (by decide))
theorem r90 : Rule bank 45 60 1 1 true 15 38030 :=
  rule rowCore90 (List.getElem_mem (l:=bank) (n:=90) (by decide))
theorem r91 : Rule bank 45 76 1 1 true 15 37166 :=
  rule rowCore91 (List.getElem_mem (l:=bank) (n:=91) (by decide))
theorem w93 : Paths bank 45 9 298 4 :=
  forget (insert (lift r91 8 (by decide) w64)
    (single (lift r90 8 (by decide) w62)) (by decide))
theorem w94 : Paths bank 44 10 312 4 :=
  onePath (lift r88 8 (by decide) w93)
theorem r87 : Rule bank 43 46 0 0 true 10 1201 :=
  rule rowCore87 (List.getElem_mem (l:=bank) (n:=87) (by decide))
theorem r92 : Rule bank 46 47 3 1 true 14 27718 :=
  rule rowCore92 (List.getElem_mem (l:=bank) (n:=92) (by decide))
theorem r94 : Rule bank 47 60 1 2 true 15 53390 :=
  rule rowCore94 (List.getElem_mem (l:=bank) (n:=94) (by decide))
theorem r95 : Rule bank 47 76 1 2 true 15 50222 :=
  rule rowCore95 (List.getElem_mem (l:=bank) (n:=95) (by decide))
theorem w95 : Paths bank 47 8 298 4 :=
  forget (insert (lift r95 7 (by decide) w64)
    (single (lift r94 7 (by decide) w62)) (by decide))
theorem w96 : Paths bank 46 10 312 4 :=
  onePath (lift r92 7 (by decide) w95)
theorem w97 : Paths bank 43 10 322 8 :=
  forget (insert (lift r86 10 (by decide) w94)
    (single (lift r87 10 (by decide) w96)) (by decide))
theorem w98 : Paths bank 42 7 336 8 :=
  onePath (lift r85 6 (by decide) w97)
theorem r45 : Rule bank 16 48 1 2 true 15 50311 :=
  rule rowCore45 (List.getElem_mem (l:=bank) (n:=45) (by decide))
theorem r96 : Rule bank 48 49 1 3 true 14 26179 :=
  rule rowCore96 (List.getElem_mem (l:=bank) (n:=96) (by decide))
theorem r97 : Rule bank 49 44 0 1 true 10 1573 :=
  rule rowCore97 (List.getElem_mem (l:=bank) (n:=97) (by decide))
theorem r98 : Rule bank 49 46 0 1 true 10 1681 :=
  rule rowCore98 (List.getElem_mem (l:=bank) (n:=98) (by decide))
theorem w99 : Paths bank 49 9 322 8 :=
  forget (insert (lift r97 9 (by decide) w94)
    (single (lift r98 9 (by decide) w96)) (by decide))
theorem w100 : Paths bank 48 7 336 8 :=
  onePath (lift r96 6 (by decide) w99)
theorem w101 : Paths bank 16 6 351 20 :=
  forget (insert (lift r44 5 (by decide) w98)
    (insert (lift r45 5 (by decide) w100)
    (insert (lift r41 5 (by decide) w92)
    (single (lift r39 5 (by decide) w90)) (by decide)) (by decide)) (by decide))
theorem w102 : Paths bank 15 4 367 20 :=
  onePath (lift r37 3 (by decide) w101)
theorem r10 : Rule bank 4 42 1 1 true 15 36967 :=
  rule rowCore10 (List.getElem_mem (l:=bank) (n:=10) (by decide))
theorem r11 : Rule bank 4 48 1 1 true 15 37255 :=
  rule rowCore11 (List.getElem_mem (l:=bank) (n:=11) (by decide))
theorem w103 : Paths bank 4 7 351 20 :=
  forget (insert (lift r10 6 (by decide) w98)
    (insert (lift r11 6 (by decide) w100)
    (insert (lift r7 6 (by decide) w92)
    (single (lift r5 6 (by decide) w90)) (by decide)) (by decide)) (by decide))
theorem w104 : Paths bank 21 4 367 20 :=
  onePath (lift r56 3 (by decide) w103)
theorem w105 : Paths bank 16 3 383 40 :=
  forget (insert (lift r41 2 (by decide) w104)
    (single (lift r39 2 (by decide) w102)) (by decide))
theorem w106 : Paths bank 15 1 399 40 :=
  onePath (lift r37 0 (by decide) w105)
theorem w107 : Paths bank 4 4 383 40 :=
  forget (insert (lift r7 3 (by decide) w104)
    (single (lift r5 3 (by decide) w102)) (by decide))
theorem w108 : Paths bank 21 1 399 40 :=
  onePath (lift r56 0 (by decide) w107)
theorem w109 : Paths bank 4 1 415 80 :=
  forget (insert (lift r7 0 (by decide) w108)
    (single (lift r5 0 (by decide) w106)) (by decide))
theorem w110 : Paths bank 3 0 431 80 :=
  onePath (lift r3 0 (by decide) w109)
theorem w111 : Paths bank 2 0 448 80 :=
  onePath (lift r1 0 (by decide) w110)
theorem w112 : Paths bank 1 0 457 80 :=
  onePath (lift r0 0 (by decide) w111)

theorem count460 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 460 80 :=
  every_path hm ext periodic w112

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
theorem r81 : Rule bank 37 239 1 1 true 15 37777 :=
  rule rowCore81 (List.getElem_mem (l:=bank) (n:=81) (by decide))
theorem r145 : Rule bank 239 18 1 2 true 14 17803 :=
  rule rowCore145 (List.getElem_mem (l:=bank) (n:=145) (by decide))
theorem r152 : Rule bank 386 30 1 1 true 17 206000 :=
  rule rowCore152 (List.getElem_mem (l:=bank) (n:=152) (by decide))
theorem r66 : Rule bank 30 31 3 1 true 16 102024 :=
  rule rowCore66 (List.getElem_mem (l:=bank) (n:=66) (by decide))
theorem r68 : Rule bank 31 142 3 1 true 14 20242 :=
  rule rowCore68 (List.getElem_mem (l:=bank) (n:=68) (by decide))
theorem r141 : Rule bank 142 143 1 1 true 16 90190 :=
  rule rowCore141 (List.getElem_mem (l:=bank) (n:=141) (by decide))
theorem r143 : Rule bank 143 60 1 1 true 18 428208 :=
  rule rowCore143 (List.getElem_mem (l:=bank) (n:=143) (by decide))
theorem r144 : Rule bank 143 76 1 1 true 18 402096 :=
  rule rowCore144 (List.getElem_mem (l:=bank) (n:=144) (by decide))
theorem w113 : Paths bank 143 9 301 4 :=
  forget (insert (lift r144 8 (by decide) w64)
    (single (lift r143 8 (by decide) w62)) (by decide))
theorem w114 : Paths bank 142 9 317 4 :=
  onePath (lift r141 8 (by decide) w113)
theorem w115 : Paths bank 31 11 331 4 :=
  onePath (lift r68 8 (by decide) w114)
theorem w116 : Paths bank 30 13 347 4 :=
  onePath (lift r66 10 (by decide) w115)
theorem r107 : Rule bank 61 30 1 2 true 16 102556 :=
  rule rowCore107 (List.getElem_mem (l:=bank) (n:=107) (by decide))
theorem w117 : Paths bank 143 8 269 2 :=
  forget (insert (lift r144 7 (by decide) w60)
    (single (lift r143 7 (by decide) w58)) (by decide))
theorem w118 : Paths bank 142 8 285 2 :=
  onePath (lift r141 7 (by decide) w117)
theorem w119 : Paths bank 31 10 299 2 :=
  onePath (lift r68 7 (by decide) w118)
theorem w120 : Paths bank 30 12 315 2 :=
  onePath (lift r66 9 (by decide) w119)
theorem w121 : Paths bank 61 11 331 2 :=
  onePath (lift r107 10 (by decide) w120)
theorem w122 : Paths bank 60 13 347 2 :=
  onePath (lift r106 10 (by decide) w121)
theorem r120 : Rule bank 77 30 1 1 true 16 74908 :=
  rule rowCore120 (List.getElem_mem (l:=bank) (n:=120) (by decide))
theorem w123 : Paths bank 77 12 331 2 :=
  onePath (lift r120 11 (by decide) w120)
theorem w124 : Paths bank 76 13 347 2 :=
  onePath (lift r119 11 (by decide) w123)
theorem w125 : Paths bank 386 13 364 8 :=
  forget (insert (lift r154 12 (by decide) w124)
    (insert (lift r152 12 (by decide) w116)
    (single (lift r153 12 (by decide) w122)) (by decide)) (by decide))
theorem w126 : Paths bank 385 13 378 8 :=
  onePath (lift r151 11 (by decide) w125)
theorem w127 : Paths bank 18 15 388 8 :=
  onePath (lift r53 11 (by decide) w126)
theorem w128 : Paths bank 239 14 402 8 :=
  onePath (lift r145 13 (by decide) w127)
theorem w129 : Paths bank 37 14 417 8 :=
  onePath (lift r81 13 (by decide) w128)
theorem w130 : Paths bank 36 12 433 8 :=
  onePath (lift r76 11 (by decide) w129)
theorem w131 : Paths bank 6 13 449 8 :=
  onePath (lift r21 11 (by decide) w130)
theorem w132 : Paths bank 38 12 465 8 :=
  onePath (lift r82 11 (by decide) w131)
theorem w133 : Paths bank 37 12 481 8 :=
  onePath (lift r77 11 (by decide) w132)
theorem w134 : Paths bank 36 10 497 8 :=
  onePath (lift r76 9 (by decide) w133)
theorem w135 : Paths bank 6 11 513 8 :=
  onePath (lift r21 9 (by decide) w134)
theorem w136 : Paths bank 38 10 529 8 :=
  onePath (lift r82 9 (by decide) w135)
theorem w137 : Paths bank 37 10 545 8 :=
  onePath (lift r77 9 (by decide) w136)
theorem w138 : Paths bank 36 8 561 8 :=
  onePath (lift r76 7 (by decide) w137)
theorem w139 : Paths bank 6 9 577 8 :=
  onePath (lift r21 7 (by decide) w138)
theorem w140 : Paths bank 38 8 593 8 :=
  onePath (lift r82 7 (by decide) w139)
theorem w141 : Paths bank 37 8 609 8 :=
  onePath (lift r77 7 (by decide) w140)
theorem w142 : Paths bank 36 6 625 8 :=
  onePath (lift r76 5 (by decide) w141)
theorem w143 : Paths bank 6 7 641 8 :=
  onePath (lift r21 5 (by decide) w142)
theorem w144 : Paths bank 38 6 657 8 :=
  onePath (lift r82 5 (by decide) w143)
theorem w145 : Paths bank 37 6 673 8 :=
  onePath (lift r77 5 (by decide) w144)
theorem w146 : Paths bank 36 4 689 8 :=
  onePath (lift r76 3 (by decide) w145)
theorem w147 : Paths bank 6 5 705 8 :=
  onePath (lift r21 3 (by decide) w146)
theorem w148 : Paths bank 38 4 721 8 :=
  onePath (lift r82 3 (by decide) w147)
theorem w149 : Paths bank 37 4 737 8 :=
  onePath (lift r77 3 (by decide) w148)
theorem w150 : Paths bank 36 2 753 8 :=
  onePath (lift r76 1 (by decide) w149)
theorem w151 : Paths bank 6 3 769 8 :=
  onePath (lift r21 1 (by decide) w150)
theorem w152 : Paths bank 38 2 785 8 :=
  onePath (lift r82 1 (by decide) w151)
theorem w153 : Paths bank 37 2 801 8 :=
  onePath (lift r77 1 (by decide) w152)
theorem w154 : Paths bank 36 0 817 8 :=
  onePath (lift r75 0 (by decide) w153)
theorem w155 : Paths bank 6 1 833 8 :=
  onePath (lift r20 0 (by decide) w154)
theorem w156 : Paths bank 5 1 849 8 :=
  onePath (lift r17 0 (by decide) w155)
theorem r38 : Rule bank 16 5 1 2 true 14 25159 :=
  rule rowCore38 (List.getElem_mem (l:=bank) (n:=38) (by decide))
theorem r23 : Rule bank 6 80 2 1 true 15 37777 :=
  rule rowCore23 (List.getElem_mem (l:=bank) (n:=23) (by decide))
theorem r123 : Rule bank 80 81 1 3 true 14 20899 :=
  rule rowCore123 (List.getElem_mem (l:=bank) (n:=123) (by decide))
theorem r124 : Rule bank 81 82 2 2 true 10 1189 :=
  rule rowCore124 (List.getElem_mem (l:=bank) (n:=124) (by decide))
theorem r125 : Rule bank 82 83 4 1 true 14 18190 :=
  rule rowCore125 (List.getElem_mem (l:=bank) (n:=125) (by decide))
theorem r127 : Rule bank 83 142 3 1 true 15 40484 :=
  rule rowCore127 (List.getElem_mem (l:=bank) (n:=127) (by decide))
theorem r142 : Rule bank 143 30 1 1 true 18 410800 :=
  rule rowCore142 (List.getElem_mem (l:=bank) (n:=142) (by decide))
theorem w157 : Paths bank 143 12 333 2 :=
  onePath (lift r142 11 (by decide) w120)
theorem w158 : Paths bank 142 12 349 2 :=
  onePath (lift r141 11 (by decide) w157)
theorem w159 : Paths bank 83 14 364 2 :=
  onePath (lift r127 11 (by decide) w158)
theorem w160 : Paths bank 82 17 378 2 :=
  onePath (lift r125 13 (by decide) w159)
theorem w161 : Paths bank 81 17 388 2 :=
  onePath (lift r124 15 (by decide) w160)
theorem w162 : Paths bank 80 15 402 2 :=
  onePath (lift r123 14 (by decide) w161)
theorem w163 : Paths bank 6 16 417 2 :=
  onePath (lift r23 14 (by decide) w162)
theorem w164 : Paths bank 38 15 433 2 :=
  onePath (lift r82 14 (by decide) w163)
theorem w165 : Paths bank 61 8 299 4 :=
  forget (insert (lift r109 7 (by decide) w64)
    (single (lift r108 7 (by decide) w62)) (by decide))
theorem w166 : Paths bank 60 10 315 4 :=
  onePath (lift r106 7 (by decide) w165)
theorem w167 : Paths bank 77 9 299 4 :=
  forget (insert (lift r122 8 (by decide) w64)
    (single (lift r121 8 (by decide) w62)) (by decide))
theorem w168 : Paths bank 76 10 315 4 :=
  onePath (lift r119 8 (by decide) w167)
theorem w169 : Paths bank 143 10 333 8 :=
  forget (insert (lift r144 9 (by decide) w168)
    (single (lift r143 9 (by decide) w166)) (by decide))
theorem w170 : Paths bank 142 10 349 8 :=
  onePath (lift r141 9 (by decide) w169)
theorem w171 : Paths bank 31 12 363 8 :=
  onePath (lift r68 9 (by decide) w170)
theorem w172 : Paths bank 30 14 379 8 :=
  onePath (lift r66 11 (by decide) w171)
theorem w173 : Paths bank 61 12 363 8 :=
  forget (insert (lift r109 11 (by decide) w124)
    (insert (lift r107 11 (by decide) w116)
    (single (lift r108 11 (by decide) w122)) (by decide)) (by decide))
theorem w174 : Paths bank 60 14 379 8 :=
  onePath (lift r106 11 (by decide) w173)
theorem w175 : Paths bank 77 13 363 8 :=
  forget (insert (lift r122 12 (by decide) w124)
    (insert (lift r120 12 (by decide) w116)
    (single (lift r121 12 (by decide) w122)) (by decide)) (by decide))
theorem w176 : Paths bank 76 14 379 8 :=
  onePath (lift r119 12 (by decide) w175)
theorem w177 : Paths bank 386 14 396 24 :=
  forget (insert (lift r154 13 (by decide) w176)
    (insert (lift r152 13 (by decide) w172)
    (single (lift r153 13 (by decide) w174)) (by decide)) (by decide))
theorem w178 : Paths bank 385 14 410 24 :=
  onePath (lift r151 12 (by decide) w177)
theorem w179 : Paths bank 18 16 420 24 :=
  onePath (lift r53 12 (by decide) w178)
theorem w180 : Paths bank 239 15 434 24 :=
  onePath (lift r145 14 (by decide) w179)
theorem w181 : Paths bank 37 15 449 26 :=
  forget (insert (lift r81 14 (by decide) w180)
    (single (lift r77 14 (by decide) w164)) (by decide))
theorem w182 : Paths bank 36 13 465 26 :=
  onePath (lift r76 12 (by decide) w181)
theorem w183 : Paths bank 6 14 481 26 :=
  onePath (lift r21 12 (by decide) w182)
theorem w184 : Paths bank 38 13 497 26 :=
  onePath (lift r82 12 (by decide) w183)
theorem w185 : Paths bank 37 13 513 26 :=
  onePath (lift r77 12 (by decide) w184)
theorem w186 : Paths bank 36 11 529 26 :=
  onePath (lift r76 10 (by decide) w185)
theorem w187 : Paths bank 6 12 545 26 :=
  onePath (lift r21 10 (by decide) w186)
theorem w188 : Paths bank 38 11 561 26 :=
  onePath (lift r82 10 (by decide) w187)
theorem w189 : Paths bank 37 11 577 26 :=
  onePath (lift r77 10 (by decide) w188)
theorem w190 : Paths bank 36 9 593 26 :=
  onePath (lift r76 8 (by decide) w189)
theorem w191 : Paths bank 6 10 609 26 :=
  onePath (lift r21 8 (by decide) w190)
theorem w192 : Paths bank 38 9 625 26 :=
  onePath (lift r82 8 (by decide) w191)
theorem w193 : Paths bank 37 9 641 26 :=
  onePath (lift r77 8 (by decide) w192)
theorem w194 : Paths bank 36 7 657 26 :=
  onePath (lift r76 6 (by decide) w193)
theorem w195 : Paths bank 6 8 673 26 :=
  onePath (lift r21 6 (by decide) w194)
theorem w196 : Paths bank 38 7 689 26 :=
  onePath (lift r82 6 (by decide) w195)
theorem w197 : Paths bank 37 7 705 26 :=
  onePath (lift r77 6 (by decide) w196)
theorem w198 : Paths bank 36 5 721 26 :=
  onePath (lift r76 4 (by decide) w197)
theorem w199 : Paths bank 6 6 737 26 :=
  onePath (lift r21 4 (by decide) w198)
theorem w200 : Paths bank 38 5 753 26 :=
  onePath (lift r82 4 (by decide) w199)
theorem w201 : Paths bank 37 5 769 26 :=
  onePath (lift r77 4 (by decide) w200)
theorem w202 : Paths bank 36 3 785 26 :=
  onePath (lift r76 2 (by decide) w201)
theorem w203 : Paths bank 6 4 801 26 :=
  onePath (lift r21 2 (by decide) w202)
theorem w204 : Paths bank 5 4 817 26 :=
  onePath (lift r17 3 (by decide) w203)
theorem w205 : Paths bank 143 13 365 8 :=
  forget (insert (lift r144 12 (by decide) w124)
    (insert (lift r142 12 (by decide) w116)
    (single (lift r143 12 (by decide) w122)) (by decide)) (by decide))
theorem w206 : Paths bank 142 13 381 8 :=
  onePath (lift r141 12 (by decide) w205)
theorem w207 : Paths bank 83 15 396 8 :=
  onePath (lift r127 12 (by decide) w206)
theorem w208 : Paths bank 82 18 410 8 :=
  onePath (lift r125 14 (by decide) w207)
theorem w209 : Paths bank 81 18 420 8 :=
  onePath (lift r124 16 (by decide) w208)
theorem w210 : Paths bank 80 16 434 8 :=
  onePath (lift r123 15 (by decide) w209)
theorem w211 : Paths bank 6 17 449 8 :=
  onePath (lift r23 15 (by decide) w210)
theorem w212 : Paths bank 38 16 465 8 :=
  onePath (lift r82 15 (by decide) w211)
theorem w213 : Paths bank 61 9 331 8 :=
  forget (insert (lift r109 8 (by decide) w168)
    (single (lift r108 8 (by decide) w166)) (by decide))
theorem w214 : Paths bank 60 11 347 8 :=
  onePath (lift r106 8 (by decide) w213)
theorem w215 : Paths bank 77 10 331 8 :=
  forget (insert (lift r122 9 (by decide) w168)
    (single (lift r121 9 (by decide) w166)) (by decide))
theorem w216 : Paths bank 76 11 347 8 :=
  onePath (lift r119 9 (by decide) w215)
theorem w217 : Paths bank 143 11 365 16 :=
  forget (insert (lift r144 10 (by decide) w216)
    (single (lift r143 10 (by decide) w214)) (by decide))
theorem w218 : Paths bank 142 11 381 16 :=
  onePath (lift r141 10 (by decide) w217)
theorem w219 : Paths bank 31 13 395 16 :=
  onePath (lift r68 10 (by decide) w218)
theorem w220 : Paths bank 30 15 411 16 :=
  onePath (lift r66 12 (by decide) w219)
theorem w221 : Paths bank 61 13 395 24 :=
  forget (insert (lift r109 12 (by decide) w176)
    (insert (lift r107 12 (by decide) w172)
    (single (lift r108 12 (by decide) w174)) (by decide)) (by decide))
theorem w222 : Paths bank 60 15 411 24 :=
  onePath (lift r106 12 (by decide) w221)
theorem w223 : Paths bank 77 14 395 24 :=
  forget (insert (lift r122 13 (by decide) w176)
    (insert (lift r120 13 (by decide) w172)
    (single (lift r121 13 (by decide) w174)) (by decide)) (by decide))
theorem w224 : Paths bank 76 15 411 24 :=
  onePath (lift r119 13 (by decide) w223)
theorem w225 : Paths bank 386 15 428 64 :=
  forget (insert (lift r154 14 (by decide) w224)
    (insert (lift r152 14 (by decide) w220)
    (single (lift r153 14 (by decide) w222)) (by decide)) (by decide))
theorem w226 : Paths bank 385 15 442 64 :=
  onePath (lift r151 13 (by decide) w225)
theorem w227 : Paths bank 18 17 452 64 :=
  onePath (lift r53 13 (by decide) w226)
theorem w228 : Paths bank 239 16 466 64 :=
  onePath (lift r145 15 (by decide) w227)
theorem w229 : Paths bank 37 16 481 72 :=
  forget (insert (lift r81 15 (by decide) w228)
    (single (lift r77 15 (by decide) w212)) (by decide))
theorem w230 : Paths bank 36 14 497 72 :=
  onePath (lift r76 13 (by decide) w229)
theorem w231 : Paths bank 6 15 513 72 :=
  onePath (lift r21 13 (by decide) w230)
theorem w232 : Paths bank 38 14 529 72 :=
  onePath (lift r82 13 (by decide) w231)
theorem w233 : Paths bank 37 14 545 72 :=
  onePath (lift r77 13 (by decide) w232)
theorem w234 : Paths bank 36 12 561 72 :=
  onePath (lift r76 11 (by decide) w233)
theorem w235 : Paths bank 6 13 577 72 :=
  onePath (lift r21 11 (by decide) w234)
theorem w236 : Paths bank 38 12 593 72 :=
  onePath (lift r82 11 (by decide) w235)
theorem w237 : Paths bank 37 12 609 72 :=
  onePath (lift r77 11 (by decide) w236)
theorem w238 : Paths bank 36 10 625 72 :=
  onePath (lift r76 9 (by decide) w237)
theorem w239 : Paths bank 6 11 641 72 :=
  onePath (lift r21 9 (by decide) w238)
theorem w240 : Paths bank 38 10 657 72 :=
  onePath (lift r82 9 (by decide) w239)
theorem w241 : Paths bank 37 10 673 72 :=
  onePath (lift r77 9 (by decide) w240)
theorem w242 : Paths bank 36 8 689 72 :=
  onePath (lift r76 7 (by decide) w241)
theorem w243 : Paths bank 6 9 705 72 :=
  onePath (lift r21 7 (by decide) w242)
theorem w244 : Paths bank 38 8 721 72 :=
  onePath (lift r82 7 (by decide) w243)
theorem w245 : Paths bank 37 8 737 72 :=
  onePath (lift r77 7 (by decide) w244)
theorem w246 : Paths bank 36 6 753 72 :=
  onePath (lift r76 5 (by decide) w245)
theorem w247 : Paths bank 6 7 769 72 :=
  onePath (lift r21 5 (by decide) w246)
theorem w248 : Paths bank 5 7 785 72 :=
  onePath (lift r17 6 (by decide) w247)
theorem r52 : Rule bank 18 19 3 2 true 10 1189 :=
  rule rowCore52 (List.getElem_mem (l:=bank) (n:=52) (by decide))
theorem r54 : Rule bank 19 20 3 1 true 14 21286 :=
  rule rowCore54 (List.getElem_mem (l:=bank) (n:=54) (by decide))
theorem r55 : Rule bank 20 9 1 1 true 15 38676 :=
  rule rowCore55 (List.getElem_mem (l:=bank) (n:=55) (by decide))
theorem r31 : Rule bank 9 69 4 1 true 16 72718 :=
  rule rowCore31 (List.getElem_mem (l:=bank) (n:=31) (by decide))
theorem r111 : Rule bank 69 142 3 1 true 16 80932 :=
  rule rowCore111 (List.getElem_mem (l:=bank) (n:=111) (by decide))
theorem w249 : Paths bank 69 14 365 2 :=
  onePath (lift r111 11 (by decide) w158)
theorem w250 : Paths bank 9 17 381 2 :=
  onePath (lift r31 13 (by decide) w249)
theorem w251 : Paths bank 20 17 396 2 :=
  onePath (lift r55 16 (by decide) w250)
theorem w252 : Paths bank 19 19 410 2 :=
  onePath (lift r54 16 (by decide) w251)
theorem r67 : Rule bank 31 32 2 1 true 14 19338 :=
  rule rowCore67 (List.getElem_mem (l:=bank) (n:=67) (by decide))
theorem r69 : Rule bank 32 33 3 1 true 16 85030 :=
  rule rowCore69 (List.getElem_mem (l:=bank) (n:=69) (by decide))
theorem r70 : Rule bank 33 9 1 1 true 16 77332 :=
  rule rowCore70 (List.getElem_mem (l:=bank) (n:=70) (by decide))
theorem w253 : Paths bank 69 10 301 2 :=
  onePath (lift r111 7 (by decide) w118)
theorem w254 : Paths bank 9 13 317 2 :=
  onePath (lift r31 9 (by decide) w253)
theorem w255 : Paths bank 33 13 333 2 :=
  onePath (lift r70 12 (by decide) w254)
theorem w256 : Paths bank 32 15 349 2 :=
  onePath (lift r69 12 (by decide) w255)
theorem w257 : Paths bank 31 16 363 2 :=
  onePath (lift r67 14 (by decide) w256)
theorem w258 : Paths bank 30 18 379 2 :=
  onePath (lift r66 15 (by decide) w257)
theorem w259 : Paths bank 386 18 396 2 :=
  onePath (lift r152 17 (by decide) w258)
theorem w260 : Paths bank 385 18 410 2 :=
  onePath (lift r151 16 (by decide) w259)
theorem w261 : Paths bank 18 20 420 4 :=
  forget (insert (lift r52 17 (by decide) w252)
    (single (lift r53 16 (by decide) w260)) (by decide))
theorem w262 : Paths bank 239 19 434 4 :=
  onePath (lift r145 18 (by decide) w261)
theorem w263 : Paths bank 37 19 449 4 :=
  onePath (lift r81 18 (by decide) w262)
theorem w264 : Paths bank 36 17 465 4 :=
  onePath (lift r76 16 (by decide) w263)
theorem w265 : Paths bank 143 14 397 24 :=
  forget (insert (lift r144 13 (by decide) w176)
    (insert (lift r142 13 (by decide) w172)
    (single (lift r143 13 (by decide) w174)) (by decide)) (by decide))
theorem w266 : Paths bank 142 14 413 24 :=
  onePath (lift r141 13 (by decide) w265)
theorem w267 : Paths bank 83 16 428 24 :=
  onePath (lift r127 13 (by decide) w266)
theorem w268 : Paths bank 82 19 442 24 :=
  onePath (lift r125 15 (by decide) w267)
theorem w269 : Paths bank 81 19 452 24 :=
  onePath (lift r124 17 (by decide) w268)
theorem w270 : Paths bank 80 17 466 24 :=
  onePath (lift r123 16 (by decide) w269)
theorem w271 : Paths bank 6 18 481 28 :=
  forget (insert (lift r23 16 (by decide) w270)
    (single (lift r21 16 (by decide) w264)) (by decide))
theorem w272 : Paths bank 38 17 497 28 :=
  onePath (lift r82 16 (by decide) w271)
theorem w273 : Paths bank 61 10 363 16 :=
  forget (insert (lift r109 9 (by decide) w216)
    (single (lift r108 9 (by decide) w214)) (by decide))
theorem w274 : Paths bank 60 12 379 16 :=
  onePath (lift r106 9 (by decide) w273)
theorem w275 : Paths bank 77 11 363 16 :=
  forget (insert (lift r122 10 (by decide) w216)
    (single (lift r121 10 (by decide) w214)) (by decide))
theorem w276 : Paths bank 76 12 379 16 :=
  onePath (lift r119 10 (by decide) w275)
theorem w277 : Paths bank 143 12 397 32 :=
  forget (insert (lift r144 11 (by decide) w276)
    (single (lift r143 11 (by decide) w274)) (by decide))
theorem w278 : Paths bank 142 12 413 32 :=
  onePath (lift r141 11 (by decide) w277)
theorem w279 : Paths bank 31 14 427 32 :=
  onePath (lift r68 11 (by decide) w278)
theorem w280 : Paths bank 30 16 443 32 :=
  onePath (lift r66 13 (by decide) w279)
theorem w281 : Paths bank 61 14 427 64 :=
  forget (insert (lift r109 13 (by decide) w224)
    (insert (lift r107 13 (by decide) w220)
    (single (lift r108 13 (by decide) w222)) (by decide)) (by decide))
theorem w282 : Paths bank 60 16 443 64 :=
  onePath (lift r106 13 (by decide) w281)
theorem w283 : Paths bank 77 15 427 64 :=
  forget (insert (lift r122 14 (by decide) w224)
    (insert (lift r120 14 (by decide) w220)
    (single (lift r121 14 (by decide) w222)) (by decide)) (by decide))
theorem w284 : Paths bank 76 16 443 64 :=
  onePath (lift r119 14 (by decide) w283)
theorem w285 : Paths bank 386 16 460 160 :=
  forget (insert (lift r154 15 (by decide) w284)
    (insert (lift r152 15 (by decide) w280)
    (single (lift r153 15 (by decide) w282)) (by decide)) (by decide))
theorem w286 : Paths bank 385 16 474 160 :=
  onePath (lift r151 14 (by decide) w285)
theorem w287 : Paths bank 18 18 484 160 :=
  onePath (lift r53 14 (by decide) w286)
theorem w288 : Paths bank 239 17 498 160 :=
  onePath (lift r145 16 (by decide) w287)
theorem w289 : Paths bank 37 17 513 188 :=
  forget (insert (lift r81 16 (by decide) w288)
    (single (lift r77 16 (by decide) w272)) (by decide))
theorem w290 : Paths bank 36 15 529 188 :=
  onePath (lift r76 14 (by decide) w289)
theorem w291 : Paths bank 6 16 545 188 :=
  onePath (lift r21 14 (by decide) w290)
theorem w292 : Paths bank 38 15 561 188 :=
  onePath (lift r82 14 (by decide) w291)
theorem w293 : Paths bank 37 15 577 188 :=
  onePath (lift r77 14 (by decide) w292)
theorem w294 : Paths bank 36 13 593 188 :=
  onePath (lift r76 12 (by decide) w293)
theorem w295 : Paths bank 6 14 609 188 :=
  onePath (lift r21 12 (by decide) w294)
theorem w296 : Paths bank 38 13 625 188 :=
  onePath (lift r82 12 (by decide) w295)
theorem w297 : Paths bank 37 13 641 188 :=
  onePath (lift r77 12 (by decide) w296)
theorem w298 : Paths bank 36 11 657 188 :=
  onePath (lift r76 10 (by decide) w297)
theorem w299 : Paths bank 6 12 673 188 :=
  onePath (lift r21 10 (by decide) w298)
theorem w300 : Paths bank 38 11 689 188 :=
  onePath (lift r82 10 (by decide) w299)
theorem w301 : Paths bank 37 11 705 188 :=
  onePath (lift r77 10 (by decide) w300)
theorem w302 : Paths bank 36 9 721 188 :=
  onePath (lift r76 8 (by decide) w301)
theorem w303 : Paths bank 6 10 737 188 :=
  onePath (lift r21 8 (by decide) w302)
theorem w304 : Paths bank 5 10 753 188 :=
  onePath (lift r17 9 (by decide) w303)
theorem w305 : Paths bank 69 15 397 8 :=
  onePath (lift r111 12 (by decide) w206)
theorem w306 : Paths bank 9 18 413 8 :=
  onePath (lift r31 14 (by decide) w305)
theorem w307 : Paths bank 20 18 428 8 :=
  onePath (lift r55 17 (by decide) w306)
theorem w308 : Paths bank 19 20 442 8 :=
  onePath (lift r54 17 (by decide) w307)
theorem w309 : Paths bank 69 11 333 4 :=
  onePath (lift r111 8 (by decide) w114)
theorem w310 : Paths bank 9 14 349 4 :=
  onePath (lift r31 10 (by decide) w309)
theorem w311 : Paths bank 33 14 365 4 :=
  onePath (lift r70 13 (by decide) w310)
theorem w312 : Paths bank 32 16 381 4 :=
  onePath (lift r69 13 (by decide) w311)
theorem w313 : Paths bank 31 17 395 4 :=
  onePath (lift r67 15 (by decide) w312)
theorem w314 : Paths bank 30 19 411 4 :=
  onePath (lift r66 16 (by decide) w313)
theorem w315 : Paths bank 61 17 395 2 :=
  onePath (lift r107 16 (by decide) w258)
theorem w316 : Paths bank 60 19 411 2 :=
  onePath (lift r106 16 (by decide) w315)
theorem w317 : Paths bank 77 18 395 2 :=
  onePath (lift r120 17 (by decide) w258)
theorem w318 : Paths bank 76 19 411 2 :=
  onePath (lift r119 17 (by decide) w317)
theorem w319 : Paths bank 386 19 428 8 :=
  forget (insert (lift r154 18 (by decide) w318)
    (insert (lift r152 18 (by decide) w314)
    (single (lift r153 18 (by decide) w316)) (by decide)) (by decide))
theorem w320 : Paths bank 385 19 442 8 :=
  onePath (lift r151 17 (by decide) w319)
theorem w321 : Paths bank 18 21 452 16 :=
  forget (insert (lift r52 18 (by decide) w308)
    (single (lift r53 17 (by decide) w320)) (by decide))
theorem w322 : Paths bank 239 20 466 16 :=
  onePath (lift r145 19 (by decide) w321)
theorem w323 : Paths bank 37 20 481 16 :=
  onePath (lift r81 19 (by decide) w322)
theorem w324 : Paths bank 36 18 497 16 :=
  onePath (lift r76 17 (by decide) w323)
theorem w325 : Paths bank 143 15 429 64 :=
  forget (insert (lift r144 14 (by decide) w224)
    (insert (lift r142 14 (by decide) w220)
    (single (lift r143 14 (by decide) w222)) (by decide)) (by decide))
theorem w326 : Paths bank 142 15 445 64 :=
  onePath (lift r141 14 (by decide) w325)
theorem w327 : Paths bank 83 17 460 64 :=
  onePath (lift r127 14 (by decide) w326)
theorem w328 : Paths bank 82 20 474 64 :=
  onePath (lift r125 16 (by decide) w327)
theorem w329 : Paths bank 81 20 484 64 :=
  onePath (lift r124 18 (by decide) w328)
theorem w330 : Paths bank 80 18 498 64 :=
  onePath (lift r123 17 (by decide) w329)
theorem w331 : Paths bank 6 19 513 80 :=
  forget (insert (lift r23 17 (by decide) w330)
    (single (lift r21 17 (by decide) w324)) (by decide))
theorem w332 : Paths bank 38 18 529 80 :=
  onePath (lift r82 17 (by decide) w331)
theorem w333 : Paths bank 61 11 395 32 :=
  forget (insert (lift r109 10 (by decide) w276)
    (single (lift r108 10 (by decide) w274)) (by decide))
theorem w334 : Paths bank 60 13 411 32 :=
  onePath (lift r106 10 (by decide) w333)
theorem w335 : Paths bank 77 12 395 32 :=
  forget (insert (lift r122 11 (by decide) w276)
    (single (lift r121 11 (by decide) w274)) (by decide))
theorem w336 : Paths bank 76 13 411 32 :=
  onePath (lift r119 11 (by decide) w335)
theorem w337 : Paths bank 143 13 429 64 :=
  forget (insert (lift r144 12 (by decide) w336)
    (single (lift r143 12 (by decide) w334)) (by decide))
theorem w338 : Paths bank 142 13 445 64 :=
  onePath (lift r141 12 (by decide) w337)
theorem w339 : Paths bank 31 15 459 64 :=
  onePath (lift r68 12 (by decide) w338)
theorem w340 : Paths bank 30 17 475 64 :=
  onePath (lift r66 14 (by decide) w339)
theorem w341 : Paths bank 61 15 459 160 :=
  forget (insert (lift r109 14 (by decide) w284)
    (insert (lift r107 14 (by decide) w280)
    (single (lift r108 14 (by decide) w282)) (by decide)) (by decide))
theorem w342 : Paths bank 60 17 475 160 :=
  onePath (lift r106 14 (by decide) w341)
theorem w343 : Paths bank 77 16 459 160 :=
  forget (insert (lift r122 15 (by decide) w284)
    (insert (lift r120 15 (by decide) w280)
    (single (lift r121 15 (by decide) w282)) (by decide)) (by decide))
theorem w344 : Paths bank 76 17 475 160 :=
  onePath (lift r119 15 (by decide) w343)
theorem w345 : Paths bank 386 17 492 384 :=
  forget (insert (lift r154 16 (by decide) w344)
    (insert (lift r152 16 (by decide) w340)
    (single (lift r153 16 (by decide) w342)) (by decide)) (by decide))
theorem w346 : Paths bank 385 17 506 384 :=
  onePath (lift r151 15 (by decide) w345)
theorem w347 : Paths bank 18 19 516 384 :=
  onePath (lift r53 15 (by decide) w346)
theorem w348 : Paths bank 239 18 530 384 :=
  onePath (lift r145 17 (by decide) w347)
theorem w349 : Paths bank 37 18 545 464 :=
  forget (insert (lift r81 17 (by decide) w348)
    (single (lift r77 17 (by decide) w332)) (by decide))
theorem w350 : Paths bank 36 16 561 464 :=
  onePath (lift r76 15 (by decide) w349)
theorem w351 : Paths bank 6 17 577 464 :=
  onePath (lift r21 15 (by decide) w350)
theorem w352 : Paths bank 38 16 593 464 :=
  onePath (lift r82 15 (by decide) w351)
theorem w353 : Paths bank 37 16 609 464 :=
  onePath (lift r77 15 (by decide) w352)
theorem w354 : Paths bank 36 14 625 464 :=
  onePath (lift r76 13 (by decide) w353)
theorem w355 : Paths bank 6 15 641 464 :=
  onePath (lift r21 13 (by decide) w354)
theorem w356 : Paths bank 38 14 657 464 :=
  onePath (lift r82 13 (by decide) w355)
theorem w357 : Paths bank 37 14 673 464 :=
  onePath (lift r77 13 (by decide) w356)
theorem w358 : Paths bank 36 12 689 464 :=
  onePath (lift r76 11 (by decide) w357)
theorem w359 : Paths bank 6 13 705 464 :=
  onePath (lift r21 11 (by decide) w358)
theorem w360 : Paths bank 5 13 721 464 :=
  onePath (lift r17 12 (by decide) w359)
theorem r126 : Rule bank 83 32 2 1 true 15 38676 :=
  rule rowCore126 (List.getElem_mem (l:=bank) (n:=126) (by decide))
theorem w361 : Paths bank 33 17 397 2 :=
  onePath (lift r70 16 (by decide) w250)
theorem w362 : Paths bank 32 19 413 2 :=
  onePath (lift r69 16 (by decide) w361)
theorem w363 : Paths bank 143 18 397 2 :=
  onePath (lift r142 17 (by decide) w258)
theorem w364 : Paths bank 142 18 413 2 :=
  onePath (lift r141 17 (by decide) w363)
theorem w365 : Paths bank 83 20 428 4 :=
  forget (insert (lift r126 18 (by decide) w362)
    (single (lift r127 17 (by decide) w364)) (by decide))
theorem w366 : Paths bank 82 23 442 4 :=
  onePath (lift r125 19 (by decide) w365)
theorem w367 : Paths bank 81 23 452 4 :=
  onePath (lift r124 21 (by decide) w366)
theorem w368 : Paths bank 80 21 466 4 :=
  onePath (lift r123 20 (by decide) w367)
theorem w369 : Paths bank 6 22 481 4 :=
  onePath (lift r23 20 (by decide) w368)
theorem w370 : Paths bank 38 21 497 4 :=
  onePath (lift r82 20 (by decide) w369)
theorem w371 : Paths bank 69 16 429 24 :=
  onePath (lift r111 13 (by decide) w266)
theorem w372 : Paths bank 9 19 445 24 :=
  onePath (lift r31 15 (by decide) w371)
theorem w373 : Paths bank 20 19 460 24 :=
  onePath (lift r55 18 (by decide) w372)
theorem w374 : Paths bank 19 21 474 24 :=
  onePath (lift r54 18 (by decide) w373)
theorem w375 : Paths bank 69 12 365 8 :=
  onePath (lift r111 9 (by decide) w170)
theorem w376 : Paths bank 9 15 381 8 :=
  onePath (lift r31 11 (by decide) w375)
theorem w377 : Paths bank 33 15 397 8 :=
  onePath (lift r70 14 (by decide) w376)
theorem w378 : Paths bank 32 17 413 8 :=
  onePath (lift r69 14 (by decide) w377)
theorem w379 : Paths bank 31 14 363 2 :=
  onePath (lift r68 11 (by decide) w158)
theorem w380 : Paths bank 30 16 379 2 :=
  onePath (lift r66 13 (by decide) w379)
theorem w381 : Paths bank 143 16 397 2 :=
  onePath (lift r142 15 (by decide) w380)
theorem w382 : Paths bank 142 16 413 2 :=
  onePath (lift r141 15 (by decide) w381)
theorem w383 : Paths bank 31 18 427 10 :=
  forget (insert (lift r67 16 (by decide) w378)
    (single (lift r68 15 (by decide) w382)) (by decide))
theorem w384 : Paths bank 30 20 443 10 :=
  onePath (lift r66 17 (by decide) w383)
theorem w385 : Paths bank 61 18 427 8 :=
  forget (insert (lift r109 17 (by decide) w318)
    (insert (lift r107 17 (by decide) w314)
    (single (lift r108 17 (by decide) w316)) (by decide)) (by decide))
theorem w386 : Paths bank 60 20 443 8 :=
  onePath (lift r106 17 (by decide) w385)
theorem w387 : Paths bank 77 19 427 8 :=
  forget (insert (lift r122 18 (by decide) w318)
    (insert (lift r120 18 (by decide) w314)
    (single (lift r121 18 (by decide) w316)) (by decide)) (by decide))
theorem w388 : Paths bank 76 20 443 8 :=
  onePath (lift r119 18 (by decide) w387)
theorem w389 : Paths bank 386 20 460 26 :=
  forget (insert (lift r154 19 (by decide) w388)
    (insert (lift r152 19 (by decide) w384)
    (single (lift r153 19 (by decide) w386)) (by decide)) (by decide))
theorem w390 : Paths bank 385 20 474 26 :=
  onePath (lift r151 18 (by decide) w389)
theorem w391 : Paths bank 18 22 484 50 :=
  forget (insert (lift r52 19 (by decide) w374)
    (single (lift r53 18 (by decide) w390)) (by decide))
theorem w392 : Paths bank 239 21 498 50 :=
  onePath (lift r145 20 (by decide) w391)
theorem w393 : Paths bank 37 21 513 54 :=
  forget (insert (lift r81 20 (by decide) w392)
    (single (lift r77 20 (by decide) w370)) (by decide))
theorem w394 : Paths bank 36 19 529 54 :=
  onePath (lift r76 18 (by decide) w393)
theorem w395 : Paths bank 143 16 461 160 :=
  forget (insert (lift r144 15 (by decide) w284)
    (insert (lift r142 15 (by decide) w280)
    (single (lift r143 15 (by decide) w282)) (by decide)) (by decide))
theorem w396 : Paths bank 142 16 477 160 :=
  onePath (lift r141 15 (by decide) w395)
theorem w397 : Paths bank 83 18 492 160 :=
  onePath (lift r127 15 (by decide) w396)
theorem w398 : Paths bank 82 21 506 160 :=
  onePath (lift r125 17 (by decide) w397)
theorem w399 : Paths bank 81 21 516 160 :=
  onePath (lift r124 19 (by decide) w398)
theorem w400 : Paths bank 80 19 530 160 :=
  onePath (lift r123 18 (by decide) w399)
theorem w401 : Paths bank 6 20 545 214 :=
  forget (insert (lift r23 18 (by decide) w400)
    (single (lift r21 18 (by decide) w394)) (by decide))
theorem w402 : Paths bank 38 19 561 214 :=
  onePath (lift r82 18 (by decide) w401)
theorem w403 : Paths bank 61 12 427 64 :=
  forget (insert (lift r109 11 (by decide) w336)
    (single (lift r108 11 (by decide) w334)) (by decide))
theorem w404 : Paths bank 60 14 443 64 :=
  onePath (lift r106 11 (by decide) w403)
theorem w405 : Paths bank 77 13 427 64 :=
  forget (insert (lift r122 12 (by decide) w336)
    (single (lift r121 12 (by decide) w334)) (by decide))
theorem w406 : Paths bank 76 14 443 64 :=
  onePath (lift r119 12 (by decide) w405)
theorem w407 : Paths bank 143 14 461 128 :=
  forget (insert (lift r144 13 (by decide) w406)
    (single (lift r143 13 (by decide) w404)) (by decide))
theorem w408 : Paths bank 142 14 477 128 :=
  onePath (lift r141 13 (by decide) w407)
theorem w409 : Paths bank 31 16 491 128 :=
  onePath (lift r68 13 (by decide) w408)
theorem w410 : Paths bank 30 18 507 128 :=
  onePath (lift r66 15 (by decide) w409)
theorem w411 : Paths bank 61 16 491 384 :=
  forget (insert (lift r109 15 (by decide) w344)
    (insert (lift r107 15 (by decide) w340)
    (single (lift r108 15 (by decide) w342)) (by decide)) (by decide))
theorem w412 : Paths bank 60 18 507 384 :=
  onePath (lift r106 15 (by decide) w411)
theorem w413 : Paths bank 77 17 491 384 :=
  forget (insert (lift r122 16 (by decide) w344)
    (insert (lift r120 16 (by decide) w340)
    (single (lift r121 16 (by decide) w342)) (by decide)) (by decide))
theorem w414 : Paths bank 76 18 507 384 :=
  onePath (lift r119 16 (by decide) w413)
theorem w415 : Paths bank 386 18 524 896 :=
  forget (insert (lift r154 17 (by decide) w414)
    (insert (lift r152 17 (by decide) w410)
    (single (lift r153 17 (by decide) w412)) (by decide)) (by decide))
theorem w416 : Paths bank 385 18 538 896 :=
  onePath (lift r151 16 (by decide) w415)
theorem w417 : Paths bank 18 20 548 896 :=
  onePath (lift r53 16 (by decide) w416)
theorem w418 : Paths bank 239 19 562 896 :=
  onePath (lift r145 18 (by decide) w417)
theorem w419 : Paths bank 37 19 577 1110 :=
  forget (insert (lift r81 18 (by decide) w418)
    (single (lift r77 18 (by decide) w402)) (by decide))
theorem w420 : Paths bank 36 17 593 1110 :=
  onePath (lift r76 16 (by decide) w419)
theorem w421 : Paths bank 6 18 609 1110 :=
  onePath (lift r21 16 (by decide) w420)
theorem w422 : Paths bank 38 17 625 1110 :=
  onePath (lift r82 16 (by decide) w421)
theorem w423 : Paths bank 37 17 641 1110 :=
  onePath (lift r77 16 (by decide) w422)
theorem w424 : Paths bank 36 15 657 1110 :=
  onePath (lift r76 14 (by decide) w423)
theorem w425 : Paths bank 6 16 673 1110 :=
  onePath (lift r21 14 (by decide) w424)
theorem w426 : Paths bank 5 16 689 1110 :=
  onePath (lift r17 15 (by decide) w425)
theorem w427 : Paths bank 33 18 429 8 :=
  onePath (lift r70 17 (by decide) w306)
theorem w428 : Paths bank 32 20 445 8 :=
  onePath (lift r69 17 (by decide) w427)
theorem w429 : Paths bank 143 19 429 8 :=
  forget (insert (lift r144 18 (by decide) w318)
    (insert (lift r142 18 (by decide) w314)
    (single (lift r143 18 (by decide) w316)) (by decide)) (by decide))
theorem w430 : Paths bank 142 19 445 8 :=
  onePath (lift r141 18 (by decide) w429)
theorem w431 : Paths bank 83 21 460 16 :=
  forget (insert (lift r126 19 (by decide) w428)
    (single (lift r127 18 (by decide) w430)) (by decide))
theorem w432 : Paths bank 82 24 474 16 :=
  onePath (lift r125 20 (by decide) w431)
theorem w433 : Paths bank 81 24 484 16 :=
  onePath (lift r124 22 (by decide) w432)
theorem w434 : Paths bank 80 22 498 16 :=
  onePath (lift r123 21 (by decide) w433)
theorem w435 : Paths bank 6 23 513 16 :=
  onePath (lift r23 21 (by decide) w434)
theorem w436 : Paths bank 38 22 529 16 :=
  onePath (lift r82 21 (by decide) w435)
theorem w437 : Paths bank 69 17 461 64 :=
  onePath (lift r111 14 (by decide) w326)
theorem w438 : Paths bank 9 20 477 64 :=
  onePath (lift r31 16 (by decide) w437)
theorem w439 : Paths bank 20 20 492 64 :=
  onePath (lift r55 19 (by decide) w438)
theorem w440 : Paths bank 19 22 506 64 :=
  onePath (lift r54 19 (by decide) w439)
theorem w441 : Paths bank 69 13 397 16 :=
  onePath (lift r111 10 (by decide) w218)
theorem w442 : Paths bank 9 16 413 16 :=
  onePath (lift r31 12 (by decide) w441)
theorem w443 : Paths bank 33 16 429 16 :=
  onePath (lift r70 15 (by decide) w442)
theorem w444 : Paths bank 32 18 445 16 :=
  onePath (lift r69 15 (by decide) w443)
theorem w445 : Paths bank 31 15 395 8 :=
  onePath (lift r68 12 (by decide) w206)
theorem w446 : Paths bank 30 17 411 8 :=
  onePath (lift r66 14 (by decide) w445)
theorem w447 : Paths bank 61 15 395 2 :=
  onePath (lift r107 14 (by decide) w380)
theorem w448 : Paths bank 60 17 411 2 :=
  onePath (lift r106 14 (by decide) w447)
theorem w449 : Paths bank 77 16 395 2 :=
  onePath (lift r120 15 (by decide) w380)
theorem w450 : Paths bank 76 17 411 2 :=
  onePath (lift r119 15 (by decide) w449)
theorem w451 : Paths bank 143 17 429 12 :=
  forget (insert (lift r144 16 (by decide) w450)
    (insert (lift r142 16 (by decide) w446)
    (single (lift r143 16 (by decide) w448)) (by decide)) (by decide))
theorem w452 : Paths bank 142 17 445 12 :=
  onePath (lift r141 16 (by decide) w451)
theorem w453 : Paths bank 31 19 459 28 :=
  forget (insert (lift r67 17 (by decide) w444)
    (single (lift r68 16 (by decide) w452)) (by decide))
theorem w454 : Paths bank 30 21 475 28 :=
  onePath (lift r66 18 (by decide) w453)
theorem w455 : Paths bank 61 19 459 26 :=
  forget (insert (lift r109 18 (by decide) w388)
    (insert (lift r107 18 (by decide) w384)
    (single (lift r108 18 (by decide) w386)) (by decide)) (by decide))
theorem w456 : Paths bank 60 21 475 26 :=
  onePath (lift r106 18 (by decide) w455)
theorem w457 : Paths bank 77 20 459 26 :=
  forget (insert (lift r122 19 (by decide) w388)
    (insert (lift r120 19 (by decide) w384)
    (single (lift r121 19 (by decide) w386)) (by decide)) (by decide))
theorem w458 : Paths bank 76 21 475 26 :=
  onePath (lift r119 19 (by decide) w457)
theorem w459 : Paths bank 386 21 492 80 :=
  forget (insert (lift r154 20 (by decide) w458)
    (insert (lift r152 20 (by decide) w454)
    (single (lift r153 20 (by decide) w456)) (by decide)) (by decide))
theorem w460 : Paths bank 385 21 506 80 :=
  onePath (lift r151 19 (by decide) w459)
theorem w461 : Paths bank 18 23 516 144 :=
  forget (insert (lift r52 20 (by decide) w440)
    (single (lift r53 19 (by decide) w460)) (by decide))
theorem w462 : Paths bank 239 22 530 144 :=
  onePath (lift r145 21 (by decide) w461)
theorem w463 : Paths bank 37 22 545 160 :=
  forget (insert (lift r81 21 (by decide) w462)
    (single (lift r77 21 (by decide) w436)) (by decide))
theorem w464 : Paths bank 36 20 561 160 :=
  onePath (lift r76 19 (by decide) w463)
theorem w465 : Paths bank 143 17 493 384 :=
  forget (insert (lift r144 16 (by decide) w344)
    (insert (lift r142 16 (by decide) w340)
    (single (lift r143 16 (by decide) w342)) (by decide)) (by decide))
theorem w466 : Paths bank 142 17 509 384 :=
  onePath (lift r141 16 (by decide) w465)
theorem w467 : Paths bank 83 19 524 384 :=
  onePath (lift r127 16 (by decide) w466)
theorem w468 : Paths bank 82 22 538 384 :=
  onePath (lift r125 18 (by decide) w467)
theorem w469 : Paths bank 81 22 548 384 :=
  onePath (lift r124 20 (by decide) w468)
theorem w470 : Paths bank 80 20 562 384 :=
  onePath (lift r123 19 (by decide) w469)
theorem w471 : Paths bank 6 21 577 544 :=
  forget (insert (lift r23 19 (by decide) w470)
    (single (lift r21 19 (by decide) w464)) (by decide))
theorem w472 : Paths bank 38 20 593 544 :=
  onePath (lift r82 19 (by decide) w471)
theorem w473 : Paths bank 61 13 459 128 :=
  forget (insert (lift r109 12 (by decide) w406)
    (single (lift r108 12 (by decide) w404)) (by decide))
theorem w474 : Paths bank 60 15 475 128 :=
  onePath (lift r106 12 (by decide) w473)
theorem w475 : Paths bank 77 14 459 128 :=
  forget (insert (lift r122 13 (by decide) w406)
    (single (lift r121 13 (by decide) w404)) (by decide))
theorem w476 : Paths bank 76 15 475 128 :=
  onePath (lift r119 13 (by decide) w475)
theorem w477 : Paths bank 143 15 493 256 :=
  forget (insert (lift r144 14 (by decide) w476)
    (single (lift r143 14 (by decide) w474)) (by decide))
theorem w478 : Paths bank 142 15 509 256 :=
  onePath (lift r141 14 (by decide) w477)
theorem w479 : Paths bank 31 17 523 256 :=
  onePath (lift r68 14 (by decide) w478)
theorem w480 : Paths bank 30 19 539 256 :=
  onePath (lift r66 16 (by decide) w479)
theorem w481 : Paths bank 61 17 523 896 :=
  forget (insert (lift r109 16 (by decide) w414)
    (insert (lift r107 16 (by decide) w410)
    (single (lift r108 16 (by decide) w412)) (by decide)) (by decide))
theorem w482 : Paths bank 60 19 539 896 :=
  onePath (lift r106 16 (by decide) w481)
theorem w483 : Paths bank 77 18 523 896 :=
  forget (insert (lift r122 17 (by decide) w414)
    (insert (lift r120 17 (by decide) w410)
    (single (lift r121 17 (by decide) w412)) (by decide)) (by decide))
theorem w484 : Paths bank 76 19 539 896 :=
  onePath (lift r119 17 (by decide) w483)
theorem w485 : Paths bank 386 19 556 2048 :=
  forget (insert (lift r154 18 (by decide) w484)
    (insert (lift r152 18 (by decide) w480)
    (single (lift r153 18 (by decide) w482)) (by decide)) (by decide))
theorem w486 : Paths bank 385 19 570 2048 :=
  onePath (lift r151 17 (by decide) w485)
theorem w487 : Paths bank 18 21 580 2048 :=
  onePath (lift r53 17 (by decide) w486)
theorem w488 : Paths bank 239 20 594 2048 :=
  onePath (lift r145 19 (by decide) w487)
theorem w489 : Paths bank 37 20 609 2592 :=
  forget (insert (lift r81 19 (by decide) w488)
    (single (lift r77 19 (by decide) w472)) (by decide))
theorem w490 : Paths bank 36 18 625 2592 :=
  onePath (lift r76 17 (by decide) w489)
theorem w491 : Paths bank 6 19 641 2592 :=
  onePath (lift r21 17 (by decide) w490)
theorem w492 : Paths bank 5 19 657 2592 :=
  onePath (lift r17 18 (by decide) w491)
theorem r110 : Rule bank 69 32 2 1 true 16 77332 :=
  rule rowCore110 (List.getElem_mem (l:=bank) (n:=110) (by decide))
theorem w493 : Paths bank 69 20 429 4 :=
  forget (insert (lift r110 18 (by decide) w362)
    (single (lift r111 17 (by decide) w364)) (by decide))
theorem w494 : Paths bank 9 23 445 4 :=
  onePath (lift r31 19 (by decide) w493)
theorem w495 : Paths bank 20 23 460 4 :=
  onePath (lift r55 22 (by decide) w494)
theorem w496 : Paths bank 19 25 474 4 :=
  onePath (lift r54 22 (by decide) w495)
theorem w497 : Paths bank 69 16 365 2 :=
  onePath (lift r110 14 (by decide) w256)
theorem w498 : Paths bank 9 19 381 2 :=
  onePath (lift r31 15 (by decide) w497)
theorem w499 : Paths bank 33 19 397 2 :=
  onePath (lift r70 18 (by decide) w498)
theorem w500 : Paths bank 32 21 413 2 :=
  onePath (lift r69 18 (by decide) w499)
theorem w501 : Paths bank 31 22 427 2 :=
  onePath (lift r67 20 (by decide) w500)
theorem w502 : Paths bank 30 24 443 2 :=
  onePath (lift r66 21 (by decide) w501)
theorem w503 : Paths bank 386 24 460 2 :=
  onePath (lift r152 23 (by decide) w502)
theorem w504 : Paths bank 385 24 474 2 :=
  onePath (lift r151 22 (by decide) w503)
theorem w505 : Paths bank 18 26 484 6 :=
  forget (insert (lift r52 23 (by decide) w496)
    (single (lift r53 22 (by decide) w504)) (by decide))
theorem w506 : Paths bank 239 25 498 6 :=
  onePath (lift r145 24 (by decide) w505)
theorem w507 : Paths bank 37 25 513 6 :=
  onePath (lift r81 24 (by decide) w506)
theorem w508 : Paths bank 36 23 529 6 :=
  onePath (lift r76 22 (by decide) w507)
theorem w509 : Paths bank 33 19 461 24 :=
  onePath (lift r70 18 (by decide) w372)
theorem w510 : Paths bank 32 21 477 24 :=
  onePath (lift r69 18 (by decide) w509)
theorem w511 : Paths bank 143 20 461 26 :=
  forget (insert (lift r144 19 (by decide) w388)
    (insert (lift r142 19 (by decide) w384)
    (single (lift r143 19 (by decide) w386)) (by decide)) (by decide))
theorem w512 : Paths bank 142 20 477 26 :=
  onePath (lift r141 19 (by decide) w511)
theorem w513 : Paths bank 83 22 492 50 :=
  forget (insert (lift r126 20 (by decide) w510)
    (single (lift r127 19 (by decide) w512)) (by decide))
theorem w514 : Paths bank 82 25 506 50 :=
  onePath (lift r125 21 (by decide) w513)
theorem w515 : Paths bank 81 25 516 50 :=
  onePath (lift r124 23 (by decide) w514)
theorem w516 : Paths bank 80 23 530 50 :=
  onePath (lift r123 22 (by decide) w515)
theorem w517 : Paths bank 6 24 545 56 :=
  forget (insert (lift r23 22 (by decide) w516)
    (single (lift r21 22 (by decide) w508)) (by decide))
theorem w518 : Paths bank 38 23 561 56 :=
  onePath (lift r82 22 (by decide) w517)
theorem w519 : Paths bank 69 18 493 160 :=
  onePath (lift r111 15 (by decide) w396)
theorem w520 : Paths bank 9 21 509 160 :=
  onePath (lift r31 17 (by decide) w519)
theorem w521 : Paths bank 20 21 524 160 :=
  onePath (lift r55 20 (by decide) w520)
theorem w522 : Paths bank 19 23 538 160 :=
  onePath (lift r54 20 (by decide) w521)
theorem w523 : Paths bank 69 14 429 32 :=
  onePath (lift r111 11 (by decide) w278)
theorem w524 : Paths bank 9 17 445 32 :=
  onePath (lift r31 13 (by decide) w523)
theorem w525 : Paths bank 33 17 461 32 :=
  onePath (lift r70 16 (by decide) w524)
theorem w526 : Paths bank 32 19 477 32 :=
  onePath (lift r69 16 (by decide) w525)
theorem w527 : Paths bank 31 16 427 24 :=
  onePath (lift r68 13 (by decide) w266)
theorem w528 : Paths bank 30 18 443 24 :=
  onePath (lift r66 15 (by decide) w527)
theorem w529 : Paths bank 61 16 427 12 :=
  forget (insert (lift r109 15 (by decide) w450)
    (insert (lift r107 15 (by decide) w446)
    (single (lift r108 15 (by decide) w448)) (by decide)) (by decide))
theorem w530 : Paths bank 60 18 443 12 :=
  onePath (lift r106 15 (by decide) w529)
theorem w531 : Paths bank 77 17 427 12 :=
  forget (insert (lift r122 16 (by decide) w450)
    (insert (lift r120 16 (by decide) w446)
    (single (lift r121 16 (by decide) w448)) (by decide)) (by decide))
theorem w532 : Paths bank 76 18 443 12 :=
  onePath (lift r119 16 (by decide) w531)
theorem w533 : Paths bank 143 18 461 48 :=
  forget (insert (lift r144 17 (by decide) w532)
    (insert (lift r142 17 (by decide) w528)
    (single (lift r143 17 (by decide) w530)) (by decide)) (by decide))
theorem w534 : Paths bank 142 18 477 48 :=
  onePath (lift r141 17 (by decide) w533)
theorem w535 : Paths bank 31 20 491 80 :=
  forget (insert (lift r67 18 (by decide) w526)
    (single (lift r68 17 (by decide) w534)) (by decide))
theorem w536 : Paths bank 30 22 507 80 :=
  onePath (lift r66 19 (by decide) w535)
theorem w537 : Paths bank 61 20 491 80 :=
  forget (insert (lift r109 19 (by decide) w458)
    (insert (lift r107 19 (by decide) w454)
    (single (lift r108 19 (by decide) w456)) (by decide)) (by decide))
theorem w538 : Paths bank 60 22 507 80 :=
  onePath (lift r106 19 (by decide) w537)
theorem w539 : Paths bank 77 21 491 80 :=
  forget (insert (lift r122 20 (by decide) w458)
    (insert (lift r120 20 (by decide) w454)
    (single (lift r121 20 (by decide) w456)) (by decide)) (by decide))
theorem w540 : Paths bank 76 22 507 80 :=
  onePath (lift r119 20 (by decide) w539)
theorem w541 : Paths bank 386 22 524 240 :=
  forget (insert (lift r154 21 (by decide) w540)
    (insert (lift r152 21 (by decide) w536)
    (single (lift r153 21 (by decide) w538)) (by decide)) (by decide))
theorem w542 : Paths bank 385 22 538 240 :=
  onePath (lift r151 20 (by decide) w541)
theorem w543 : Paths bank 18 24 548 400 :=
  forget (insert (lift r52 21 (by decide) w522)
    (single (lift r53 20 (by decide) w542)) (by decide))
theorem w544 : Paths bank 239 23 562 400 :=
  onePath (lift r145 22 (by decide) w543)
theorem w545 : Paths bank 37 23 577 456 :=
  forget (insert (lift r81 22 (by decide) w544)
    (single (lift r77 22 (by decide) w518)) (by decide))
theorem w546 : Paths bank 36 21 593 456 :=
  onePath (lift r76 20 (by decide) w545)
theorem w547 : Paths bank 143 18 525 896 :=
  forget (insert (lift r144 17 (by decide) w414)
    (insert (lift r142 17 (by decide) w410)
    (single (lift r143 17 (by decide) w412)) (by decide)) (by decide))
theorem w548 : Paths bank 142 18 541 896 :=
  onePath (lift r141 17 (by decide) w547)
theorem w549 : Paths bank 83 20 556 896 :=
  onePath (lift r127 17 (by decide) w548)
theorem w550 : Paths bank 82 23 570 896 :=
  onePath (lift r125 19 (by decide) w549)
theorem w551 : Paths bank 81 23 580 896 :=
  onePath (lift r124 21 (by decide) w550)
theorem w552 : Paths bank 80 21 594 896 :=
  onePath (lift r123 20 (by decide) w551)
theorem w553 : Paths bank 6 22 609 1352 :=
  forget (insert (lift r23 20 (by decide) w552)
    (single (lift r21 20 (by decide) w546)) (by decide))
theorem w554 : Paths bank 5 22 625 1352 :=
  onePath (lift r17 21 (by decide) w553)
theorem w555 : Paths bank 69 21 461 16 :=
  forget (insert (lift r110 19 (by decide) w428)
    (single (lift r111 18 (by decide) w430)) (by decide))
theorem w556 : Paths bank 9 24 477 16 :=
  onePath (lift r31 20 (by decide) w555)
theorem w557 : Paths bank 20 24 492 16 :=
  onePath (lift r55 23 (by decide) w556)
theorem w558 : Paths bank 19 26 506 16 :=
  onePath (lift r54 23 (by decide) w557)
theorem w559 : Paths bank 69 17 397 4 :=
  onePath (lift r110 15 (by decide) w312)
theorem w560 : Paths bank 9 20 413 4 :=
  onePath (lift r31 16 (by decide) w559)
theorem w561 : Paths bank 33 20 429 4 :=
  onePath (lift r70 19 (by decide) w560)
theorem w562 : Paths bank 32 22 445 4 :=
  onePath (lift r69 19 (by decide) w561)
theorem w563 : Paths bank 31 23 459 4 :=
  onePath (lift r67 21 (by decide) w562)
theorem w564 : Paths bank 30 25 475 4 :=
  onePath (lift r66 22 (by decide) w563)
theorem w565 : Paths bank 61 23 459 2 :=
  onePath (lift r107 22 (by decide) w502)
theorem w566 : Paths bank 60 25 475 2 :=
  onePath (lift r106 22 (by decide) w565)
theorem w567 : Paths bank 77 24 459 2 :=
  onePath (lift r120 23 (by decide) w502)
theorem w568 : Paths bank 76 25 475 2 :=
  onePath (lift r119 23 (by decide) w567)
theorem w569 : Paths bank 386 25 492 8 :=
  forget (insert (lift r154 24 (by decide) w568)
    (insert (lift r152 24 (by decide) w564)
    (single (lift r153 24 (by decide) w566)) (by decide)) (by decide))
theorem w570 : Paths bank 385 25 506 8 :=
  onePath (lift r151 23 (by decide) w569)
theorem w571 : Paths bank 18 27 516 24 :=
  forget (insert (lift r52 24 (by decide) w558)
    (single (lift r53 23 (by decide) w570)) (by decide))
theorem w572 : Paths bank 239 26 530 24 :=
  onePath (lift r145 25 (by decide) w571)
theorem w573 : Paths bank 37 26 545 24 :=
  onePath (lift r81 25 (by decide) w572)
theorem w574 : Paths bank 36 24 561 24 :=
  onePath (lift r76 23 (by decide) w573)
theorem w575 : Paths bank 33 20 493 64 :=
  onePath (lift r70 19 (by decide) w438)
theorem w576 : Paths bank 32 22 509 64 :=
  onePath (lift r69 19 (by decide) w575)
theorem w577 : Paths bank 143 21 493 80 :=
  forget (insert (lift r144 20 (by decide) w458)
    (insert (lift r142 20 (by decide) w454)
    (single (lift r143 20 (by decide) w456)) (by decide)) (by decide))
theorem w578 : Paths bank 142 21 509 80 :=
  onePath (lift r141 20 (by decide) w577)
theorem w579 : Paths bank 83 23 524 144 :=
  forget (insert (lift r126 21 (by decide) w576)
    (single (lift r127 20 (by decide) w578)) (by decide))
theorem w580 : Paths bank 82 26 538 144 :=
  onePath (lift r125 22 (by decide) w579)
theorem w581 : Paths bank 81 26 548 144 :=
  onePath (lift r124 24 (by decide) w580)
theorem w582 : Paths bank 80 24 562 144 :=
  onePath (lift r123 23 (by decide) w581)
theorem w583 : Paths bank 6 25 577 168 :=
  forget (insert (lift r23 23 (by decide) w582)
    (single (lift r21 23 (by decide) w574)) (by decide))
theorem w584 : Paths bank 5 25 593 168 :=
  onePath (lift r17 24 (by decide) w583)
theorem w585 : Paths bank 33 23 461 4 :=
  onePath (lift r70 22 (by decide) w494)
theorem w586 : Paths bank 32 25 477 4 :=
  onePath (lift r69 22 (by decide) w585)
theorem w587 : Paths bank 143 24 461 2 :=
  onePath (lift r142 23 (by decide) w502)
theorem w588 : Paths bank 142 24 477 2 :=
  onePath (lift r141 23 (by decide) w587)
theorem w589 : Paths bank 83 26 492 6 :=
  forget (insert (lift r126 24 (by decide) w586)
    (single (lift r127 23 (by decide) w588)) (by decide))
theorem w590 : Paths bank 82 29 506 6 :=
  onePath (lift r125 25 (by decide) w589)
theorem w591 : Paths bank 81 29 516 6 :=
  onePath (lift r124 27 (by decide) w590)
theorem w592 : Paths bank 80 27 530 6 :=
  onePath (lift r123 26 (by decide) w591)
theorem w593 : Paths bank 6 28 545 6 :=
  onePath (lift r23 26 (by decide) w592)
theorem w594 : Paths bank 5 28 561 6 :=
  onePath (lift r17 27 (by decide) w593)
theorem w595 : Paths bank 69 22 493 50 :=
  forget (insert (lift r110 20 (by decide) w510)
    (single (lift r111 19 (by decide) w512)) (by decide))
theorem w596 : Paths bank 9 25 509 50 :=
  onePath (lift r31 21 (by decide) w595)
theorem w597 : Paths bank 20 25 524 50 :=
  onePath (lift r55 24 (by decide) w596)
theorem w598 : Paths bank 19 27 538 50 :=
  onePath (lift r54 24 (by decide) w597)
theorem w599 : Paths bank 69 18 429 10 :=
  forget (insert (lift r110 16 (by decide) w378)
    (single (lift r111 15 (by decide) w382)) (by decide))
theorem w600 : Paths bank 9 21 445 10 :=
  onePath (lift r31 17 (by decide) w599)
theorem w601 : Paths bank 33 21 461 10 :=
  onePath (lift r70 20 (by decide) w600)
theorem w602 : Paths bank 32 23 477 10 :=
  onePath (lift r69 20 (by decide) w601)
theorem w603 : Paths bank 31 20 427 4 :=
  forget (insert (lift r67 18 (by decide) w362)
    (single (lift r68 17 (by decide) w364)) (by decide))
theorem w604 : Paths bank 30 22 443 4 :=
  onePath (lift r66 19 (by decide) w603)
theorem w605 : Paths bank 143 22 461 4 :=
  onePath (lift r142 21 (by decide) w604)
theorem w606 : Paths bank 142 22 477 4 :=
  onePath (lift r141 21 (by decide) w605)
theorem w607 : Paths bank 31 24 491 14 :=
  forget (insert (lift r67 22 (by decide) w602)
    (single (lift r68 21 (by decide) w606)) (by decide))
theorem w608 : Paths bank 30 26 507 14 :=
  onePath (lift r66 23 (by decide) w607)
theorem w609 : Paths bank 61 24 491 8 :=
  forget (insert (lift r109 23 (by decide) w568)
    (insert (lift r107 23 (by decide) w564)
    (single (lift r108 23 (by decide) w566)) (by decide)) (by decide))
theorem w610 : Paths bank 60 26 507 8 :=
  onePath (lift r106 23 (by decide) w609)
theorem w611 : Paths bank 77 25 491 8 :=
  forget (insert (lift r122 24 (by decide) w568)
    (insert (lift r120 24 (by decide) w564)
    (single (lift r121 24 (by decide) w566)) (by decide)) (by decide))
theorem w612 : Paths bank 76 26 507 8 :=
  onePath (lift r119 24 (by decide) w611)
theorem w613 : Paths bank 386 26 524 30 :=
  forget (insert (lift r154 25 (by decide) w612)
    (insert (lift r152 25 (by decide) w608)
    (single (lift r153 25 (by decide) w610)) (by decide)) (by decide))
theorem w614 : Paths bank 385 26 538 30 :=
  onePath (lift r151 24 (by decide) w613)
theorem w615 : Paths bank 18 28 548 80 :=
  forget (insert (lift r52 25 (by decide) w598)
    (single (lift r53 24 (by decide) w614)) (by decide))
theorem w616 : Paths bank 17 28 562 80 :=
  onePath (lift r51 26 (by decide) w615)
theorem r89 : Rule bank 45 30 1 1 true 15 37454 :=
  rule rowCore89 (List.getElem_mem (l:=bank) (n:=89) (by decide))
theorem w617 : Paths bank 69 22 429 2 :=
  onePath (lift r110 20 (by decide) w500)
theorem w618 : Paths bank 9 25 445 2 :=
  onePath (lift r31 21 (by decide) w617)
theorem w619 : Paths bank 33 25 461 2 :=
  onePath (lift r70 24 (by decide) w618)
theorem w620 : Paths bank 32 27 477 2 :=
  onePath (lift r69 24 (by decide) w619)
theorem w621 : Paths bank 31 28 491 2 :=
  onePath (lift r67 26 (by decide) w620)
theorem w622 : Paths bank 30 30 507 2 :=
  onePath (lift r66 27 (by decide) w621)
theorem w623 : Paths bank 45 30 522 2 :=
  onePath (lift r89 29 (by decide) w622)
theorem w624 : Paths bank 44 31 536 2 :=
  onePath (lift r88 29 (by decide) w623)
theorem r93 : Rule bank 47 30 1 2 true 15 51278 :=
  rule rowCore93 (List.getElem_mem (l:=bank) (n:=93) (by decide))
theorem w625 : Paths bank 47 29 522 2 :=
  onePath (lift r93 28 (by decide) w622)
theorem w626 : Paths bank 46 31 536 2 :=
  onePath (lift r92 28 (by decide) w625)
theorem w627 : Paths bank 43 31 546 4 :=
  forget (insert (lift r86 31 (by decide) w624)
    (single (lift r87 31 (by decide) w626)) (by decide))
theorem w628 : Paths bank 42 28 560 4 :=
  onePath (lift r85 27 (by decide) w627)
theorem w629 : Paths bank 49 30 546 4 :=
  forget (insert (lift r97 30 (by decide) w624)
    (single (lift r98 30 (by decide) w626)) (by decide))
theorem w630 : Paths bank 48 28 560 4 :=
  onePath (lift r96 27 (by decide) w629)
theorem w631 : Paths bank 16 27 575 94 :=
  forget (insert (lift r40 26 (by decide) w616)
    (insert (lift r38 26 (by decide) w594)
    (insert (lift r44 26 (by decide) w628)
    (single (lift r45 26 (by decide) w630)) (by decide)) (by decide)) (by decide))
theorem w632 : Paths bank 15 25 591 94 :=
  onePath (lift r37 24 (by decide) w631)
theorem w633 : Paths bank 69 19 525 384 :=
  onePath (lift r111 16 (by decide) w466)
theorem w634 : Paths bank 9 22 541 384 :=
  onePath (lift r31 18 (by decide) w633)
theorem w635 : Paths bank 20 22 556 384 :=
  onePath (lift r55 21 (by decide) w634)
theorem w636 : Paths bank 19 24 570 384 :=
  onePath (lift r54 21 (by decide) w635)
theorem w637 : Paths bank 69 15 461 64 :=
  onePath (lift r111 12 (by decide) w338)
theorem w638 : Paths bank 9 18 477 64 :=
  onePath (lift r31 14 (by decide) w637)
theorem w639 : Paths bank 33 18 493 64 :=
  onePath (lift r70 17 (by decide) w638)
theorem w640 : Paths bank 32 20 509 64 :=
  onePath (lift r69 17 (by decide) w639)
theorem w641 : Paths bank 31 17 459 64 :=
  onePath (lift r68 14 (by decide) w326)
theorem w642 : Paths bank 30 19 475 64 :=
  onePath (lift r66 16 (by decide) w641)
theorem w643 : Paths bank 61 17 459 48 :=
  forget (insert (lift r109 16 (by decide) w532)
    (insert (lift r107 16 (by decide) w528)
    (single (lift r108 16 (by decide) w530)) (by decide)) (by decide))
theorem w644 : Paths bank 60 19 475 48 :=
  onePath (lift r106 16 (by decide) w643)
theorem w645 : Paths bank 77 18 459 48 :=
  forget (insert (lift r122 17 (by decide) w532)
    (insert (lift r120 17 (by decide) w528)
    (single (lift r121 17 (by decide) w530)) (by decide)) (by decide))
theorem w646 : Paths bank 76 19 475 48 :=
  onePath (lift r119 17 (by decide) w645)
theorem w647 : Paths bank 143 19 493 160 :=
  forget (insert (lift r144 18 (by decide) w646)
    (insert (lift r142 18 (by decide) w642)
    (single (lift r143 18 (by decide) w644)) (by decide)) (by decide))
theorem w648 : Paths bank 142 19 509 160 :=
  onePath (lift r141 18 (by decide) w647)
theorem w649 : Paths bank 31 21 523 224 :=
  forget (insert (lift r67 19 (by decide) w640)
    (single (lift r68 18 (by decide) w648)) (by decide))
theorem w650 : Paths bank 30 23 539 224 :=
  onePath (lift r66 20 (by decide) w649)
theorem w651 : Paths bank 61 21 523 240 :=
  forget (insert (lift r109 20 (by decide) w540)
    (insert (lift r107 20 (by decide) w536)
    (single (lift r108 20 (by decide) w538)) (by decide)) (by decide))
theorem w652 : Paths bank 60 23 539 240 :=
  onePath (lift r106 20 (by decide) w651)
theorem w653 : Paths bank 77 22 523 240 :=
  forget (insert (lift r122 21 (by decide) w540)
    (insert (lift r120 21 (by decide) w536)
    (single (lift r121 21 (by decide) w538)) (by decide)) (by decide))
theorem w654 : Paths bank 76 23 539 240 :=
  onePath (lift r119 21 (by decide) w653)
theorem w655 : Paths bank 386 23 556 704 :=
  forget (insert (lift r154 22 (by decide) w654)
    (insert (lift r152 22 (by decide) w650)
    (single (lift r153 22 (by decide) w652)) (by decide)) (by decide))
theorem w656 : Paths bank 385 23 570 704 :=
  onePath (lift r151 21 (by decide) w655)
theorem w657 : Paths bank 18 25 580 1088 :=
  forget (insert (lift r52 22 (by decide) w636)
    (single (lift r53 21 (by decide) w656)) (by decide))
theorem w658 : Paths bank 17 25 594 1088 :=
  onePath (lift r51 23 (by decide) w657)
theorem w659 : Paths bank 4 28 575 94 :=
  forget (insert (lift r6 27 (by decide) w616)
    (insert (lift r4 27 (by decide) w594)
    (insert (lift r10 27 (by decide) w628)
    (single (lift r11 27 (by decide) w630)) (by decide)) (by decide)) (by decide))
theorem w660 : Paths bank 21 25 591 94 :=
  onePath (lift r56 24 (by decide) w659)
theorem w661 : Paths bank 69 19 461 28 :=
  forget (insert (lift r110 17 (by decide) w444)
    (single (lift r111 16 (by decide) w452)) (by decide))
theorem w662 : Paths bank 9 22 477 28 :=
  onePath (lift r31 18 (by decide) w661)
theorem w663 : Paths bank 33 22 493 28 :=
  onePath (lift r70 21 (by decide) w662)
theorem w664 : Paths bank 32 24 509 28 :=
  onePath (lift r69 21 (by decide) w663)
theorem w665 : Paths bank 31 21 459 16 :=
  forget (insert (lift r67 19 (by decide) w428)
    (single (lift r68 18 (by decide) w430)) (by decide))
theorem w666 : Paths bank 30 23 475 16 :=
  onePath (lift r66 20 (by decide) w665)
theorem w667 : Paths bank 61 21 459 4 :=
  onePath (lift r107 20 (by decide) w604)
theorem w668 : Paths bank 60 23 475 4 :=
  onePath (lift r106 20 (by decide) w667)
theorem w669 : Paths bank 77 22 459 4 :=
  onePath (lift r120 21 (by decide) w604)
theorem w670 : Paths bank 76 23 475 4 :=
  onePath (lift r119 21 (by decide) w669)
theorem w671 : Paths bank 143 23 493 24 :=
  forget (insert (lift r144 22 (by decide) w670)
    (insert (lift r142 22 (by decide) w666)
    (single (lift r143 22 (by decide) w668)) (by decide)) (by decide))
theorem w672 : Paths bank 142 23 509 24 :=
  onePath (lift r141 22 (by decide) w671)
theorem w673 : Paths bank 31 25 523 52 :=
  forget (insert (lift r67 23 (by decide) w664)
    (single (lift r68 22 (by decide) w672)) (by decide))
theorem w674 : Paths bank 30 27 539 52 :=
  onePath (lift r66 24 (by decide) w673)
theorem w675 : Paths bank 61 25 523 30 :=
  forget (insert (lift r109 24 (by decide) w612)
    (insert (lift r107 24 (by decide) w608)
    (single (lift r108 24 (by decide) w610)) (by decide)) (by decide))
theorem w676 : Paths bank 60 27 539 30 :=
  onePath (lift r106 24 (by decide) w675)
theorem w677 : Paths bank 77 26 523 30 :=
  forget (insert (lift r122 25 (by decide) w612)
    (insert (lift r120 25 (by decide) w608)
    (single (lift r121 25 (by decide) w610)) (by decide)) (by decide))
theorem w678 : Paths bank 76 27 539 30 :=
  onePath (lift r119 25 (by decide) w677)
theorem w679 : Paths bank 45 27 554 112 :=
  forget (insert (lift r91 26 (by decide) w678)
    (insert (lift r89 26 (by decide) w674)
    (single (lift r90 26 (by decide) w676)) (by decide)) (by decide))
theorem w680 : Paths bank 44 28 568 112 :=
  onePath (lift r88 26 (by decide) w679)
theorem w681 : Paths bank 47 26 554 112 :=
  forget (insert (lift r95 25 (by decide) w678)
    (insert (lift r93 25 (by decide) w674)
    (single (lift r94 25 (by decide) w676)) (by decide)) (by decide))
theorem w682 : Paths bank 46 28 568 112 :=
  onePath (lift r92 25 (by decide) w681)
theorem w683 : Paths bank 43 28 578 224 :=
  forget (insert (lift r86 28 (by decide) w680)
    (single (lift r87 28 (by decide) w682)) (by decide))
theorem w684 : Paths bank 42 25 592 224 :=
  onePath (lift r85 24 (by decide) w683)
theorem w685 : Paths bank 49 27 578 224 :=
  forget (insert (lift r97 27 (by decide) w680)
    (single (lift r98 27 (by decide) w682)) (by decide))
theorem w686 : Paths bank 48 25 592 224 :=
  onePath (lift r96 24 (by decide) w685)
theorem w687 : Paths bank 16 24 607 1892 :=
  forget (insert (lift r40 23 (by decide) w658)
    (insert (lift r38 23 (by decide) w584)
    (insert (lift r44 23 (by decide) w684)
    (insert (lift r45 23 (by decide) w686)
    (insert (lift r41 23 (by decide) w660)
    (single (lift r39 23 (by decide) w632)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w688 : Paths bank 15 22 623 1892 :=
  onePath (lift r37 21 (by decide) w687)
theorem w689 : Paths bank 61 14 491 256 :=
  forget (insert (lift r109 13 (by decide) w476)
    (single (lift r108 13 (by decide) w474)) (by decide))
theorem w690 : Paths bank 60 16 507 256 :=
  onePath (lift r106 13 (by decide) w689)
theorem w691 : Paths bank 77 15 491 256 :=
  forget (insert (lift r122 14 (by decide) w476)
    (single (lift r121 14 (by decide) w474)) (by decide))
theorem w692 : Paths bank 76 16 507 256 :=
  onePath (lift r119 14 (by decide) w691)
theorem w693 : Paths bank 143 16 525 512 :=
  forget (insert (lift r144 15 (by decide) w692)
    (single (lift r143 15 (by decide) w690)) (by decide))
theorem w694 : Paths bank 142 16 541 512 :=
  onePath (lift r141 15 (by decide) w693)
theorem w695 : Paths bank 31 18 555 512 :=
  onePath (lift r68 15 (by decide) w694)
theorem w696 : Paths bank 30 20 571 512 :=
  onePath (lift r66 17 (by decide) w695)
theorem w697 : Paths bank 61 18 555 2048 :=
  forget (insert (lift r109 17 (by decide) w484)
    (insert (lift r107 17 (by decide) w480)
    (single (lift r108 17 (by decide) w482)) (by decide)) (by decide))
theorem w698 : Paths bank 60 20 571 2048 :=
  onePath (lift r106 17 (by decide) w697)
theorem w699 : Paths bank 77 19 555 2048 :=
  forget (insert (lift r122 18 (by decide) w484)
    (insert (lift r120 18 (by decide) w480)
    (single (lift r121 18 (by decide) w482)) (by decide)) (by decide))
theorem w700 : Paths bank 76 20 571 2048 :=
  onePath (lift r119 18 (by decide) w699)
theorem w701 : Paths bank 386 20 588 4608 :=
  forget (insert (lift r154 19 (by decide) w700)
    (insert (lift r152 19 (by decide) w696)
    (single (lift r153 19 (by decide) w698)) (by decide)) (by decide))
theorem w702 : Paths bank 385 20 602 4608 :=
  onePath (lift r151 18 (by decide) w701)
theorem w703 : Paths bank 18 22 612 4608 :=
  onePath (lift r53 18 (by decide) w702)
theorem w704 : Paths bank 17 22 626 4608 :=
  onePath (lift r51 20 (by decide) w703)
theorem w705 : Paths bank 4 25 607 1892 :=
  forget (insert (lift r6 24 (by decide) w658)
    (insert (lift r4 24 (by decide) w584)
    (insert (lift r10 24 (by decide) w684)
    (insert (lift r11 24 (by decide) w686)
    (insert (lift r7 24 (by decide) w660)
    (single (lift r5 24 (by decide) w632)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w706 : Paths bank 21 22 623 1892 :=
  onePath (lift r56 21 (by decide) w705)
theorem w707 : Paths bank 69 16 493 128 :=
  onePath (lift r111 13 (by decide) w408)
theorem w708 : Paths bank 9 19 509 128 :=
  onePath (lift r31 15 (by decide) w707)
theorem w709 : Paths bank 33 19 525 128 :=
  onePath (lift r70 18 (by decide) w708)
theorem w710 : Paths bank 32 21 541 128 :=
  onePath (lift r69 18 (by decide) w709)
theorem w711 : Paths bank 31 18 491 160 :=
  onePath (lift r68 15 (by decide) w396)
theorem w712 : Paths bank 30 20 507 160 :=
  onePath (lift r66 17 (by decide) w711)
theorem w713 : Paths bank 61 18 491 160 :=
  forget (insert (lift r109 17 (by decide) w646)
    (insert (lift r107 17 (by decide) w642)
    (single (lift r108 17 (by decide) w644)) (by decide)) (by decide))
theorem w714 : Paths bank 60 20 507 160 :=
  onePath (lift r106 17 (by decide) w713)
theorem w715 : Paths bank 77 19 491 160 :=
  forget (insert (lift r122 18 (by decide) w646)
    (insert (lift r120 18 (by decide) w642)
    (single (lift r121 18 (by decide) w644)) (by decide)) (by decide))
theorem w716 : Paths bank 76 20 507 160 :=
  onePath (lift r119 18 (by decide) w715)
theorem w717 : Paths bank 143 20 525 480 :=
  forget (insert (lift r144 19 (by decide) w716)
    (insert (lift r142 19 (by decide) w712)
    (single (lift r143 19 (by decide) w714)) (by decide)) (by decide))
theorem w718 : Paths bank 142 20 541 480 :=
  onePath (lift r141 19 (by decide) w717)
theorem w719 : Paths bank 31 22 555 608 :=
  forget (insert (lift r67 20 (by decide) w710)
    (single (lift r68 19 (by decide) w718)) (by decide))
theorem w720 : Paths bank 30 24 571 608 :=
  onePath (lift r66 21 (by decide) w719)
theorem w721 : Paths bank 525 7 224 1 :=
  onePath (lift r176 6 (by decide) w34)
theorem w722 : Paths bank 524 8 244 1 :=
  onePath (lift r175 6 (by decide) w721)
theorem w723 : Paths bank 523 9 264 1 :=
  onePath (lift r174 7 (by decide) w722)
theorem w724 : Paths bank 522 11 284 1 :=
  onePath (lift r173 8 (by decide) w723)
theorem w725 : Paths bank 525 11 304 1 :=
  onePath (lift r176 10 (by decide) w724)
theorem w726 : Paths bank 524 12 324 1 :=
  onePath (lift r175 10 (by decide) w725)
theorem w727 : Paths bank 523 13 344 1 :=
  onePath (lift r174 11 (by decide) w726)
theorem w728 : Paths bank 522 15 364 1 :=
  onePath (lift r173 12 (by decide) w727)
theorem w729 : Paths bank 525 15 384 1 :=
  onePath (lift r176 14 (by decide) w728)
theorem w730 : Paths bank 524 16 404 1 :=
  onePath (lift r175 14 (by decide) w729)
theorem w731 : Paths bank 523 17 424 1 :=
  onePath (lift r174 15 (by decide) w730)
theorem w732 : Paths bank 522 19 444 1 :=
  onePath (lift r173 16 (by decide) w731)
theorem w733 : Paths bank 521 19 468 1 :=
  onePath (lift r172 18 (by decide) w732)
theorem w734 : Paths bank 520 20 494 1 :=
  onePath (lift r171 18 (by decide) w733)
theorem w735 : Paths bank 519 21 516 1 :=
  onePath (lift r170 19 (by decide) w734)
theorem w736 : Paths bank 518 23 537 1 :=
  onePath (lift r169 20 (by decide) w735)
theorem w737 : Paths bank 61 22 555 705 :=
  forget (insert (lift r109 21 (by decide) w654)
    (insert (lift r107 21 (by decide) w650)
    (insert (lift r108 21 (by decide) w652)
    (single (lift r162 21 (by decide) w736)) (by decide)) (by decide)) (by decide))
theorem w738 : Paths bank 60 24 571 705 :=
  onePath (lift r106 21 (by decide) w737)
theorem w739 : Paths bank 77 23 555 705 :=
  forget (insert (lift r122 22 (by decide) w654)
    (insert (lift r120 22 (by decide) w650)
    (insert (lift r121 22 (by decide) w652)
    (single (lift r164 22 (by decide) w736)) (by decide)) (by decide)) (by decide))
theorem w740 : Paths bank 76 24 571 705 :=
  onePath (lift r119 22 (by decide) w739)
theorem w741 : Paths bank 45 24 586 2018 :=
  forget (insert (lift r91 23 (by decide) w740)
    (insert (lift r89 23 (by decide) w720)
    (single (lift r90 23 (by decide) w738)) (by decide)) (by decide))
theorem w742 : Paths bank 44 25 600 2018 :=
  onePath (lift r88 23 (by decide) w741)
theorem w743 : Paths bank 47 23 586 2018 :=
  forget (insert (lift r95 22 (by decide) w740)
    (insert (lift r93 22 (by decide) w720)
    (single (lift r94 22 (by decide) w738)) (by decide)) (by decide))
theorem w744 : Paths bank 46 25 600 2018 :=
  onePath (lift r92 22 (by decide) w743)
theorem w745 : Paths bank 43 25 610 4036 :=
  forget (insert (lift r86 25 (by decide) w742)
    (single (lift r87 25 (by decide) w744)) (by decide))
theorem w746 : Paths bank 42 22 624 4036 :=
  onePath (lift r85 21 (by decide) w745)
theorem w747 : Paths bank 49 24 610 4036 :=
  forget (insert (lift r97 24 (by decide) w742)
    (single (lift r98 24 (by decide) w744)) (by decide))
theorem w748 : Paths bank 48 22 624 4036 :=
  onePath (lift r96 21 (by decide) w747)
theorem w749 : Paths bank 16 21 639 17816 :=
  forget (insert (lift r40 20 (by decide) w704)
    (insert (lift r38 20 (by decide) w554)
    (insert (lift r44 20 (by decide) w746)
    (insert (lift r45 20 (by decide) w748)
    (insert (lift r41 20 (by decide) w706)
    (single (lift r39 20 (by decide) w688)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w750 : Paths bank 15 19 655 17816 :=
  onePath (lift r37 18 (by decide) w749)
theorem w751 : Paths bank 4 22 639 17816 :=
  forget (insert (lift r6 21 (by decide) w704)
    (insert (lift r4 21 (by decide) w554)
    (insert (lift r10 21 (by decide) w746)
    (insert (lift r11 21 (by decide) w748)
    (insert (lift r7 21 (by decide) w706)
    (single (lift r5 21 (by decide) w688)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w752 : Paths bank 21 19 655 17816 :=
  onePath (lift r56 18 (by decide) w751)
theorem w753 : Paths bank 61 15 523 512 :=
  forget (insert (lift r109 14 (by decide) w692)
    (single (lift r108 14 (by decide) w690)) (by decide))
theorem w754 : Paths bank 60 17 539 512 :=
  onePath (lift r106 14 (by decide) w753)
theorem w755 : Paths bank 77 16 523 512 :=
  forget (insert (lift r122 15 (by decide) w692)
    (single (lift r121 15 (by decide) w690)) (by decide))
theorem w756 : Paths bank 76 17 539 512 :=
  onePath (lift r119 15 (by decide) w755)
theorem w757 : Paths bank 143 17 557 1024 :=
  forget (insert (lift r144 16 (by decide) w756)
    (single (lift r143 16 (by decide) w754)) (by decide))
theorem w758 : Paths bank 142 17 573 1024 :=
  onePath (lift r141 16 (by decide) w757)
theorem w759 : Paths bank 31 19 587 1024 :=
  onePath (lift r68 16 (by decide) w758)
theorem w760 : Paths bank 30 21 603 1024 :=
  onePath (lift r66 18 (by decide) w759)
theorem w761 : Paths bank 61 19 587 4608 :=
  forget (insert (lift r109 18 (by decide) w700)
    (insert (lift r107 18 (by decide) w696)
    (single (lift r108 18 (by decide) w698)) (by decide)) (by decide))
theorem w762 : Paths bank 60 21 603 4608 :=
  onePath (lift r106 18 (by decide) w761)
theorem w763 : Paths bank 77 20 587 4608 :=
  forget (insert (lift r122 19 (by decide) w700)
    (insert (lift r120 19 (by decide) w696)
    (single (lift r121 19 (by decide) w698)) (by decide)) (by decide))
theorem w764 : Paths bank 76 21 603 4608 :=
  onePath (lift r119 19 (by decide) w763)
theorem w765 : Paths bank 45 21 618 10240 :=
  forget (insert (lift r91 20 (by decide) w764)
    (insert (lift r89 20 (by decide) w760)
    (single (lift r90 20 (by decide) w762)) (by decide)) (by decide))
theorem w766 : Paths bank 44 22 632 10240 :=
  onePath (lift r88 20 (by decide) w765)
theorem w767 : Paths bank 47 20 618 10240 :=
  forget (insert (lift r95 19 (by decide) w764)
    (insert (lift r93 19 (by decide) w760)
    (single (lift r94 19 (by decide) w762)) (by decide)) (by decide))
theorem w768 : Paths bank 46 22 632 10240 :=
  onePath (lift r92 19 (by decide) w767)
theorem w769 : Paths bank 43 22 642 20480 :=
  forget (insert (lift r86 22 (by decide) w766)
    (single (lift r87 22 (by decide) w768)) (by decide))
theorem w770 : Paths bank 42 19 656 20480 :=
  onePath (lift r85 18 (by decide) w769)
theorem w771 : Paths bank 49 21 642 20480 :=
  forget (insert (lift r97 21 (by decide) w766)
    (single (lift r98 21 (by decide) w768)) (by decide))
theorem w772 : Paths bank 48 19 656 20480 :=
  onePath (lift r96 18 (by decide) w771)
theorem w773 : Paths bank 16 18 671 79184 :=
  forget (insert (lift r38 17 (by decide) w492)
    (insert (lift r44 17 (by decide) w770)
    (insert (lift r45 17 (by decide) w772)
    (insert (lift r41 17 (by decide) w752)
    (single (lift r39 17 (by decide) w750)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w774 : Paths bank 15 16 687 79184 :=
  onePath (lift r37 15 (by decide) w773)
theorem w775 : Paths bank 4 19 671 79184 :=
  forget (insert (lift r4 18 (by decide) w492)
    (insert (lift r10 18 (by decide) w770)
    (insert (lift r11 18 (by decide) w772)
    (insert (lift r7 18 (by decide) w752)
    (single (lift r5 18 (by decide) w750)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w776 : Paths bank 21 16 687 79184 :=
  onePath (lift r56 15 (by decide) w775)
theorem w777 : Paths bank 16 15 703 159478 :=
  forget (insert (lift r38 14 (by decide) w426)
    (insert (lift r41 14 (by decide) w776)
    (single (lift r39 14 (by decide) w774)) (by decide)) (by decide))
theorem w778 : Paths bank 15 13 719 159478 :=
  onePath (lift r37 12 (by decide) w777)
theorem w779 : Paths bank 4 16 703 159478 :=
  forget (insert (lift r4 15 (by decide) w426)
    (insert (lift r7 15 (by decide) w776)
    (single (lift r5 15 (by decide) w774)) (by decide)) (by decide))
theorem w780 : Paths bank 21 13 719 159478 :=
  onePath (lift r56 12 (by decide) w779)
theorem w781 : Paths bank 16 12 735 319420 :=
  forget (insert (lift r38 11 (by decide) w360)
    (insert (lift r41 11 (by decide) w780)
    (single (lift r39 11 (by decide) w778)) (by decide)) (by decide))
theorem w782 : Paths bank 15 10 751 319420 :=
  onePath (lift r37 9 (by decide) w781)
theorem w783 : Paths bank 4 13 735 319420 :=
  forget (insert (lift r4 12 (by decide) w360)
    (insert (lift r7 12 (by decide) w780)
    (single (lift r5 12 (by decide) w778)) (by decide)) (by decide))
theorem w784 : Paths bank 21 10 751 319420 :=
  onePath (lift r56 9 (by decide) w783)
theorem w785 : Paths bank 16 9 767 639028 :=
  forget (insert (lift r38 8 (by decide) w304)
    (insert (lift r41 8 (by decide) w784)
    (single (lift r39 8 (by decide) w782)) (by decide)) (by decide))
theorem w786 : Paths bank 15 7 783 639028 :=
  onePath (lift r37 6 (by decide) w785)
theorem w787 : Paths bank 4 10 767 639028 :=
  forget (insert (lift r4 9 (by decide) w304)
    (insert (lift r7 9 (by decide) w784)
    (single (lift r5 9 (by decide) w782)) (by decide)) (by decide))
theorem w788 : Paths bank 21 7 783 639028 :=
  onePath (lift r56 6 (by decide) w787)
theorem w789 : Paths bank 16 6 799 1278128 :=
  forget (insert (lift r38 5 (by decide) w248)
    (insert (lift r41 5 (by decide) w788)
    (single (lift r39 5 (by decide) w786)) (by decide)) (by decide))
theorem w790 : Paths bank 15 4 815 1278128 :=
  onePath (lift r37 3 (by decide) w789)
theorem w791 : Paths bank 4 7 799 1278128 :=
  forget (insert (lift r4 6 (by decide) w248)
    (insert (lift r7 6 (by decide) w788)
    (single (lift r5 6 (by decide) w786)) (by decide)) (by decide))
theorem w792 : Paths bank 21 4 815 1278128 :=
  onePath (lift r56 3 (by decide) w791)
theorem w793 : Paths bank 16 3 831 2556282 :=
  forget (insert (lift r38 2 (by decide) w204)
    (insert (lift r41 2 (by decide) w792)
    (single (lift r39 2 (by decide) w790)) (by decide)) (by decide))
theorem w794 : Paths bank 15 1 847 2556282 :=
  onePath (lift r37 0 (by decide) w793)
theorem w795 : Paths bank 4 4 831 2556282 :=
  forget (insert (lift r4 3 (by decide) w204)
    (insert (lift r7 3 (by decide) w792)
    (single (lift r5 3 (by decide) w790)) (by decide)) (by decide))
theorem w796 : Paths bank 21 1 847 2556282 :=
  onePath (lift r56 0 (by decide) w795)
theorem w797 : Paths bank 4 1 863 5112572 :=
  forget (insert (lift r4 0 (by decide) w156)
    (insert (lift r7 0 (by decide) w796)
    (single (lift r5 0 (by decide) w794)) (by decide)) (by decide))
theorem w798 : Paths bank 3 0 879 5112572 :=
  onePath (lift r3 0 (by decide) w797)
theorem w799 : Paths bank 61 10 315 1 :=
  onePath (lift r162 9 (by decide) w38)
theorem w800 : Paths bank 60 12 331 1 :=
  onePath (lift r106 9 (by decide) w799)
theorem w801 : Paths bank 77 11 315 1 :=
  onePath (lift r164 10 (by decide) w38)
theorem w802 : Paths bank 76 12 331 1 :=
  onePath (lift r119 10 (by decide) w801)
theorem w803 : Paths bank 143 12 349 2 :=
  forget (insert (lift r144 11 (by decide) w802)
    (single (lift r143 11 (by decide) w800)) (by decide))
theorem w804 : Paths bank 142 12 365 2 :=
  onePath (lift r141 11 (by decide) w803)
theorem w805 : Paths bank 31 14 379 2 :=
  onePath (lift r68 11 (by decide) w804)
theorem w806 : Paths bank 30 16 395 2 :=
  onePath (lift r66 13 (by decide) w805)
theorem w807 : Paths bank 386 16 412 2 :=
  onePath (lift r152 15 (by decide) w806)
theorem w808 : Paths bank 385 16 426 2 :=
  onePath (lift r151 14 (by decide) w807)
theorem w809 : Paths bank 18 18 436 2 :=
  onePath (lift r53 14 (by decide) w808)
theorem w810 : Paths bank 239 17 450 2 :=
  onePath (lift r145 16 (by decide) w809)
theorem w811 : Paths bank 37 17 465 2 :=
  onePath (lift r81 16 (by decide) w810)
theorem w812 : Paths bank 36 15 481 2 :=
  onePath (lift r76 14 (by decide) w811)
theorem w813 : Paths bank 6 16 497 2 :=
  onePath (lift r21 14 (by decide) w812)
theorem w814 : Paths bank 38 15 513 2 :=
  onePath (lift r82 14 (by decide) w813)
theorem w815 : Paths bank 37 15 529 2 :=
  onePath (lift r77 14 (by decide) w814)
theorem w816 : Paths bank 36 13 545 2 :=
  onePath (lift r76 12 (by decide) w815)
theorem w817 : Paths bank 6 14 561 2 :=
  onePath (lift r21 12 (by decide) w816)
theorem w818 : Paths bank 38 13 577 2 :=
  onePath (lift r82 12 (by decide) w817)
theorem w819 : Paths bank 37 13 593 2 :=
  onePath (lift r77 12 (by decide) w818)
theorem w820 : Paths bank 36 11 609 2 :=
  onePath (lift r76 10 (by decide) w819)
theorem w821 : Paths bank 6 12 625 2 :=
  onePath (lift r21 10 (by decide) w820)
theorem w822 : Paths bank 38 11 641 2 :=
  onePath (lift r82 10 (by decide) w821)
theorem w823 : Paths bank 37 11 657 2 :=
  onePath (lift r77 10 (by decide) w822)
theorem w824 : Paths bank 36 9 673 2 :=
  onePath (lift r76 8 (by decide) w823)
theorem w825 : Paths bank 6 10 689 2 :=
  onePath (lift r21 8 (by decide) w824)
theorem w826 : Paths bank 5 10 705 2 :=
  onePath (lift r17 9 (by decide) w825)
theorem w827 : Paths bank 61 11 347 2 :=
  forget (insert (lift r109 10 (by decide) w802)
    (single (lift r108 10 (by decide) w800)) (by decide))
theorem w828 : Paths bank 60 13 363 2 :=
  onePath (lift r106 10 (by decide) w827)
theorem w829 : Paths bank 77 12 347 2 :=
  forget (insert (lift r122 11 (by decide) w802)
    (single (lift r121 11 (by decide) w800)) (by decide))
theorem w830 : Paths bank 76 13 363 2 :=
  onePath (lift r119 11 (by decide) w829)
theorem w831 : Paths bank 143 13 381 4 :=
  forget (insert (lift r144 12 (by decide) w830)
    (single (lift r143 12 (by decide) w828)) (by decide))
theorem w832 : Paths bank 142 13 397 4 :=
  onePath (lift r141 12 (by decide) w831)
theorem w833 : Paths bank 31 15 411 4 :=
  onePath (lift r68 12 (by decide) w832)
theorem w834 : Paths bank 30 17 427 4 :=
  onePath (lift r66 14 (by decide) w833)
theorem w835 : Paths bank 61 15 411 2 :=
  onePath (lift r107 14 (by decide) w806)
theorem w836 : Paths bank 60 17 427 2 :=
  onePath (lift r106 14 (by decide) w835)
theorem w837 : Paths bank 77 16 411 2 :=
  onePath (lift r120 15 (by decide) w806)
theorem w838 : Paths bank 76 17 427 2 :=
  onePath (lift r119 15 (by decide) w837)
theorem w839 : Paths bank 386 17 444 8 :=
  forget (insert (lift r154 16 (by decide) w838)
    (insert (lift r152 16 (by decide) w834)
    (single (lift r153 16 (by decide) w836)) (by decide)) (by decide))
theorem w840 : Paths bank 385 17 458 8 :=
  onePath (lift r151 15 (by decide) w839)
theorem w841 : Paths bank 18 19 468 8 :=
  onePath (lift r53 15 (by decide) w840)
theorem w842 : Paths bank 239 18 482 8 :=
  onePath (lift r145 17 (by decide) w841)
theorem w843 : Paths bank 37 18 497 8 :=
  onePath (lift r81 17 (by decide) w842)
theorem w844 : Paths bank 36 16 513 8 :=
  onePath (lift r76 15 (by decide) w843)
theorem w845 : Paths bank 6 17 529 8 :=
  onePath (lift r21 15 (by decide) w844)
theorem w846 : Paths bank 38 16 545 8 :=
  onePath (lift r82 15 (by decide) w845)
theorem w847 : Paths bank 37 16 561 8 :=
  onePath (lift r77 15 (by decide) w846)
theorem w848 : Paths bank 36 14 577 8 :=
  onePath (lift r76 13 (by decide) w847)
theorem w849 : Paths bank 6 15 593 8 :=
  onePath (lift r21 13 (by decide) w848)
theorem w850 : Paths bank 38 14 609 8 :=
  onePath (lift r82 13 (by decide) w849)
theorem w851 : Paths bank 37 14 625 8 :=
  onePath (lift r77 13 (by decide) w850)
theorem w852 : Paths bank 36 12 641 8 :=
  onePath (lift r76 11 (by decide) w851)
theorem w853 : Paths bank 6 13 657 8 :=
  onePath (lift r21 11 (by decide) w852)
theorem w854 : Paths bank 5 13 673 8 :=
  onePath (lift r17 12 (by decide) w853)
theorem w855 : Paths bank 143 16 413 2 :=
  onePath (lift r142 15 (by decide) w806)
theorem w856 : Paths bank 142 16 429 2 :=
  onePath (lift r141 15 (by decide) w855)
theorem w857 : Paths bank 83 18 444 2 :=
  onePath (lift r127 15 (by decide) w856)
theorem w858 : Paths bank 82 21 458 2 :=
  onePath (lift r125 17 (by decide) w857)
theorem w859 : Paths bank 81 21 468 2 :=
  onePath (lift r124 19 (by decide) w858)
theorem w860 : Paths bank 80 19 482 2 :=
  onePath (lift r123 18 (by decide) w859)
theorem w861 : Paths bank 6 20 497 2 :=
  onePath (lift r23 18 (by decide) w860)
theorem w862 : Paths bank 38 19 513 2 :=
  onePath (lift r82 18 (by decide) w861)
theorem w863 : Paths bank 61 12 379 4 :=
  forget (insert (lift r109 11 (by decide) w830)
    (single (lift r108 11 (by decide) w828)) (by decide))
theorem w864 : Paths bank 60 14 395 4 :=
  onePath (lift r106 11 (by decide) w863)
theorem w865 : Paths bank 77 13 379 4 :=
  forget (insert (lift r122 12 (by decide) w830)
    (single (lift r121 12 (by decide) w828)) (by decide))
theorem w866 : Paths bank 76 14 395 4 :=
  onePath (lift r119 12 (by decide) w865)
theorem w867 : Paths bank 143 14 413 8 :=
  forget (insert (lift r144 13 (by decide) w866)
    (single (lift r143 13 (by decide) w864)) (by decide))
theorem w868 : Paths bank 142 14 429 8 :=
  onePath (lift r141 13 (by decide) w867)
theorem w869 : Paths bank 31 16 443 8 :=
  onePath (lift r68 13 (by decide) w868)
theorem w870 : Paths bank 30 18 459 8 :=
  onePath (lift r66 15 (by decide) w869)
theorem w871 : Paths bank 61 16 443 8 :=
  forget (insert (lift r109 15 (by decide) w838)
    (insert (lift r107 15 (by decide) w834)
    (single (lift r108 15 (by decide) w836)) (by decide)) (by decide))
theorem w872 : Paths bank 60 18 459 8 :=
  onePath (lift r106 15 (by decide) w871)
theorem w873 : Paths bank 77 17 443 8 :=
  forget (insert (lift r122 16 (by decide) w838)
    (insert (lift r120 16 (by decide) w834)
    (single (lift r121 16 (by decide) w836)) (by decide)) (by decide))
theorem w874 : Paths bank 76 18 459 8 :=
  onePath (lift r119 16 (by decide) w873)
theorem w875 : Paths bank 386 18 476 24 :=
  forget (insert (lift r154 17 (by decide) w874)
    (insert (lift r152 17 (by decide) w870)
    (single (lift r153 17 (by decide) w872)) (by decide)) (by decide))
theorem w876 : Paths bank 385 18 490 24 :=
  onePath (lift r151 16 (by decide) w875)
theorem w877 : Paths bank 18 20 500 24 :=
  onePath (lift r53 16 (by decide) w876)
theorem w878 : Paths bank 239 19 514 24 :=
  onePath (lift r145 18 (by decide) w877)
theorem w879 : Paths bank 37 19 529 26 :=
  forget (insert (lift r81 18 (by decide) w878)
    (single (lift r77 18 (by decide) w862)) (by decide))
theorem w880 : Paths bank 36 17 545 26 :=
  onePath (lift r76 16 (by decide) w879)
theorem w881 : Paths bank 6 18 561 26 :=
  onePath (lift r21 16 (by decide) w880)
theorem w882 : Paths bank 38 17 577 26 :=
  onePath (lift r82 16 (by decide) w881)
theorem w883 : Paths bank 37 17 593 26 :=
  onePath (lift r77 16 (by decide) w882)
theorem w884 : Paths bank 36 15 609 26 :=
  onePath (lift r76 14 (by decide) w883)
theorem w885 : Paths bank 6 16 625 26 :=
  onePath (lift r21 14 (by decide) w884)
theorem w886 : Paths bank 5 16 641 26 :=
  onePath (lift r17 15 (by decide) w885)
theorem w887 : Paths bank 143 17 445 8 :=
  forget (insert (lift r144 16 (by decide) w838)
    (insert (lift r142 16 (by decide) w834)
    (single (lift r143 16 (by decide) w836)) (by decide)) (by decide))
theorem w888 : Paths bank 142 17 461 8 :=
  onePath (lift r141 16 (by decide) w887)
theorem w889 : Paths bank 83 19 476 8 :=
  onePath (lift r127 16 (by decide) w888)
theorem w890 : Paths bank 82 22 490 8 :=
  onePath (lift r125 18 (by decide) w889)
theorem w891 : Paths bank 81 22 500 8 :=
  onePath (lift r124 20 (by decide) w890)
theorem w892 : Paths bank 80 20 514 8 :=
  onePath (lift r123 19 (by decide) w891)
theorem w893 : Paths bank 6 21 529 8 :=
  onePath (lift r23 19 (by decide) w892)
theorem w894 : Paths bank 38 20 545 8 :=
  onePath (lift r82 19 (by decide) w893)
theorem w895 : Paths bank 61 13 411 8 :=
  forget (insert (lift r109 12 (by decide) w866)
    (single (lift r108 12 (by decide) w864)) (by decide))
theorem w896 : Paths bank 60 15 427 8 :=
  onePath (lift r106 12 (by decide) w895)
theorem w897 : Paths bank 77 14 411 8 :=
  forget (insert (lift r122 13 (by decide) w866)
    (single (lift r121 13 (by decide) w864)) (by decide))
theorem w898 : Paths bank 76 15 427 8 :=
  onePath (lift r119 13 (by decide) w897)
theorem w899 : Paths bank 143 15 445 16 :=
  forget (insert (lift r144 14 (by decide) w898)
    (single (lift r143 14 (by decide) w896)) (by decide))
theorem w900 : Paths bank 142 15 461 16 :=
  onePath (lift r141 14 (by decide) w899)
theorem w901 : Paths bank 31 17 475 16 :=
  onePath (lift r68 14 (by decide) w900)
theorem w902 : Paths bank 30 19 491 16 :=
  onePath (lift r66 16 (by decide) w901)
theorem w903 : Paths bank 61 17 475 24 :=
  forget (insert (lift r109 16 (by decide) w874)
    (insert (lift r107 16 (by decide) w870)
    (single (lift r108 16 (by decide) w872)) (by decide)) (by decide))
theorem w904 : Paths bank 60 19 491 24 :=
  onePath (lift r106 16 (by decide) w903)
theorem w905 : Paths bank 77 18 475 24 :=
  forget (insert (lift r122 17 (by decide) w874)
    (insert (lift r120 17 (by decide) w870)
    (single (lift r121 17 (by decide) w872)) (by decide)) (by decide))
theorem w906 : Paths bank 76 19 491 24 :=
  onePath (lift r119 17 (by decide) w905)
theorem w907 : Paths bank 386 19 508 64 :=
  forget (insert (lift r154 18 (by decide) w906)
    (insert (lift r152 18 (by decide) w902)
    (single (lift r153 18 (by decide) w904)) (by decide)) (by decide))
theorem w908 : Paths bank 385 19 522 64 :=
  onePath (lift r151 17 (by decide) w907)
theorem w909 : Paths bank 18 21 532 64 :=
  onePath (lift r53 17 (by decide) w908)
theorem w910 : Paths bank 239 20 546 64 :=
  onePath (lift r145 19 (by decide) w909)
theorem w911 : Paths bank 37 20 561 72 :=
  forget (insert (lift r81 19 (by decide) w910)
    (single (lift r77 19 (by decide) w894)) (by decide))
theorem w912 : Paths bank 36 18 577 72 :=
  onePath (lift r76 17 (by decide) w911)
theorem w913 : Paths bank 6 19 593 72 :=
  onePath (lift r21 17 (by decide) w912)
theorem w914 : Paths bank 5 19 609 72 :=
  onePath (lift r17 18 (by decide) w913)
theorem w915 : Paths bank 69 18 445 2 :=
  onePath (lift r111 15 (by decide) w856)
theorem w916 : Paths bank 9 21 461 2 :=
  onePath (lift r31 17 (by decide) w915)
theorem w917 : Paths bank 20 21 476 2 :=
  onePath (lift r55 20 (by decide) w916)
theorem w918 : Paths bank 19 23 490 2 :=
  onePath (lift r54 20 (by decide) w917)
theorem w919 : Paths bank 69 14 381 2 :=
  onePath (lift r111 11 (by decide) w804)
theorem w920 : Paths bank 9 17 397 2 :=
  onePath (lift r31 13 (by decide) w919)
theorem w921 : Paths bank 33 17 413 2 :=
  onePath (lift r70 16 (by decide) w920)
theorem w922 : Paths bank 32 19 429 2 :=
  onePath (lift r69 16 (by decide) w921)
theorem w923 : Paths bank 31 20 443 2 :=
  onePath (lift r67 18 (by decide) w922)
theorem w924 : Paths bank 30 22 459 2 :=
  onePath (lift r66 19 (by decide) w923)
theorem w925 : Paths bank 386 22 476 2 :=
  onePath (lift r152 21 (by decide) w924)
theorem w926 : Paths bank 385 22 490 2 :=
  onePath (lift r151 20 (by decide) w925)
theorem w927 : Paths bank 18 24 500 4 :=
  forget (insert (lift r52 21 (by decide) w918)
    (single (lift r53 20 (by decide) w926)) (by decide))
theorem w928 : Paths bank 239 23 514 4 :=
  onePath (lift r145 22 (by decide) w927)
theorem w929 : Paths bank 37 23 529 4 :=
  onePath (lift r81 22 (by decide) w928)
theorem w930 : Paths bank 36 21 545 4 :=
  onePath (lift r76 20 (by decide) w929)
theorem w931 : Paths bank 143 18 477 24 :=
  forget (insert (lift r144 17 (by decide) w874)
    (insert (lift r142 17 (by decide) w870)
    (single (lift r143 17 (by decide) w872)) (by decide)) (by decide))
theorem w932 : Paths bank 142 18 493 24 :=
  onePath (lift r141 17 (by decide) w931)
theorem w933 : Paths bank 83 20 508 24 :=
  onePath (lift r127 17 (by decide) w932)
theorem w934 : Paths bank 82 23 522 24 :=
  onePath (lift r125 19 (by decide) w933)
theorem w935 : Paths bank 81 23 532 24 :=
  onePath (lift r124 21 (by decide) w934)
theorem w936 : Paths bank 80 21 546 24 :=
  onePath (lift r123 20 (by decide) w935)
theorem w937 : Paths bank 6 22 561 28 :=
  forget (insert (lift r23 20 (by decide) w936)
    (single (lift r21 20 (by decide) w930)) (by decide))
theorem w938 : Paths bank 5 22 577 28 :=
  onePath (lift r17 21 (by decide) w937)
theorem w939 : Paths bank 69 19 477 8 :=
  onePath (lift r111 16 (by decide) w888)
theorem w940 : Paths bank 9 22 493 8 :=
  onePath (lift r31 18 (by decide) w939)
theorem w941 : Paths bank 20 22 508 8 :=
  onePath (lift r55 21 (by decide) w940)
theorem w942 : Paths bank 19 24 522 8 :=
  onePath (lift r54 21 (by decide) w941)
theorem w943 : Paths bank 69 15 413 4 :=
  onePath (lift r111 12 (by decide) w832)
theorem w944 : Paths bank 9 18 429 4 :=
  onePath (lift r31 14 (by decide) w943)
theorem w945 : Paths bank 33 18 445 4 :=
  onePath (lift r70 17 (by decide) w944)
theorem w946 : Paths bank 32 20 461 4 :=
  onePath (lift r69 17 (by decide) w945)
theorem w947 : Paths bank 31 21 475 4 :=
  onePath (lift r67 19 (by decide) w946)
theorem w948 : Paths bank 30 23 491 4 :=
  onePath (lift r66 20 (by decide) w947)
theorem w949 : Paths bank 61 21 475 2 :=
  onePath (lift r107 20 (by decide) w924)
theorem w950 : Paths bank 60 23 491 2 :=
  onePath (lift r106 20 (by decide) w949)
theorem w951 : Paths bank 77 22 475 2 :=
  onePath (lift r120 21 (by decide) w924)
theorem w952 : Paths bank 76 23 491 2 :=
  onePath (lift r119 21 (by decide) w951)
theorem w953 : Paths bank 386 23 508 8 :=
  forget (insert (lift r154 22 (by decide) w952)
    (insert (lift r152 22 (by decide) w948)
    (single (lift r153 22 (by decide) w950)) (by decide)) (by decide))
theorem w954 : Paths bank 385 23 522 8 :=
  onePath (lift r151 21 (by decide) w953)
theorem w955 : Paths bank 18 25 532 16 :=
  forget (insert (lift r52 22 (by decide) w942)
    (single (lift r53 21 (by decide) w954)) (by decide))
theorem w956 : Paths bank 17 25 546 16 :=
  onePath (lift r51 23 (by decide) w955)
theorem w957 : Paths bank 16 24 559 16 :=
  onePath (lift r40 23 (by decide) w956)
theorem w958 : Paths bank 15 22 575 16 :=
  onePath (lift r37 21 (by decide) w957)
theorem w959 : Paths bank 61 14 443 16 :=
  forget (insert (lift r109 13 (by decide) w898)
    (single (lift r108 13 (by decide) w896)) (by decide))
theorem w960 : Paths bank 60 16 459 16 :=
  onePath (lift r106 13 (by decide) w959)
theorem w961 : Paths bank 77 15 443 16 :=
  forget (insert (lift r122 14 (by decide) w898)
    (single (lift r121 14 (by decide) w896)) (by decide))
theorem w962 : Paths bank 76 16 459 16 :=
  onePath (lift r119 14 (by decide) w961)
theorem w963 : Paths bank 143 16 477 32 :=
  forget (insert (lift r144 15 (by decide) w962)
    (single (lift r143 15 (by decide) w960)) (by decide))
theorem w964 : Paths bank 142 16 493 32 :=
  onePath (lift r141 15 (by decide) w963)
theorem w965 : Paths bank 31 18 507 32 :=
  onePath (lift r68 15 (by decide) w964)
theorem w966 : Paths bank 30 20 523 32 :=
  onePath (lift r66 17 (by decide) w965)
theorem w967 : Paths bank 61 18 507 64 :=
  forget (insert (lift r109 17 (by decide) w906)
    (insert (lift r107 17 (by decide) w902)
    (single (lift r108 17 (by decide) w904)) (by decide)) (by decide))
theorem w968 : Paths bank 60 20 523 64 :=
  onePath (lift r106 17 (by decide) w967)
theorem w969 : Paths bank 77 19 507 64 :=
  forget (insert (lift r122 18 (by decide) w906)
    (insert (lift r120 18 (by decide) w902)
    (single (lift r121 18 (by decide) w904)) (by decide)) (by decide))
theorem w970 : Paths bank 76 20 523 64 :=
  onePath (lift r119 18 (by decide) w969)
theorem w971 : Paths bank 386 20 540 160 :=
  forget (insert (lift r154 19 (by decide) w970)
    (insert (lift r152 19 (by decide) w966)
    (single (lift r153 19 (by decide) w968)) (by decide)) (by decide))
theorem w972 : Paths bank 385 20 554 160 :=
  onePath (lift r151 18 (by decide) w971)
theorem w973 : Paths bank 18 22 564 160 :=
  onePath (lift r53 18 (by decide) w972)
theorem w974 : Paths bank 17 22 578 160 :=
  onePath (lift r51 20 (by decide) w973)
theorem w975 : Paths bank 4 25 559 16 :=
  onePath (lift r6 24 (by decide) w956)
theorem w976 : Paths bank 21 22 575 16 :=
  onePath (lift r56 21 (by decide) w975)
theorem w977 : Paths bank 69 16 445 8 :=
  onePath (lift r111 13 (by decide) w868)
theorem w978 : Paths bank 9 19 461 8 :=
  onePath (lift r31 15 (by decide) w977)
theorem w979 : Paths bank 33 19 477 8 :=
  onePath (lift r70 18 (by decide) w978)
theorem w980 : Paths bank 32 21 493 8 :=
  onePath (lift r69 18 (by decide) w979)
theorem w981 : Paths bank 31 18 443 2 :=
  onePath (lift r68 15 (by decide) w856)
theorem w982 : Paths bank 30 20 459 2 :=
  onePath (lift r66 17 (by decide) w981)
theorem w983 : Paths bank 143 20 477 2 :=
  onePath (lift r142 19 (by decide) w982)
theorem w984 : Paths bank 142 20 493 2 :=
  onePath (lift r141 19 (by decide) w983)
theorem w985 : Paths bank 31 22 507 10 :=
  forget (insert (lift r67 20 (by decide) w980)
    (single (lift r68 19 (by decide) w984)) (by decide))
theorem w986 : Paths bank 30 24 523 10 :=
  onePath (lift r66 21 (by decide) w985)
theorem w987 : Paths bank 61 22 507 8 :=
  forget (insert (lift r109 21 (by decide) w952)
    (insert (lift r107 21 (by decide) w948)
    (single (lift r108 21 (by decide) w950)) (by decide)) (by decide))
theorem w988 : Paths bank 60 24 523 8 :=
  onePath (lift r106 21 (by decide) w987)
theorem w989 : Paths bank 77 23 507 8 :=
  forget (insert (lift r122 22 (by decide) w952)
    (insert (lift r120 22 (by decide) w948)
    (single (lift r121 22 (by decide) w950)) (by decide)) (by decide))
theorem w990 : Paths bank 76 24 523 8 :=
  onePath (lift r119 22 (by decide) w989)
theorem w991 : Paths bank 45 24 538 26 :=
  forget (insert (lift r91 23 (by decide) w990)
    (insert (lift r89 23 (by decide) w986)
    (single (lift r90 23 (by decide) w988)) (by decide)) (by decide))
theorem w992 : Paths bank 44 25 552 26 :=
  onePath (lift r88 23 (by decide) w991)
theorem w993 : Paths bank 47 23 538 26 :=
  forget (insert (lift r95 22 (by decide) w990)
    (insert (lift r93 22 (by decide) w986)
    (single (lift r94 22 (by decide) w988)) (by decide)) (by decide))
theorem w994 : Paths bank 46 25 552 26 :=
  onePath (lift r92 22 (by decide) w993)
theorem w995 : Paths bank 43 25 562 52 :=
  forget (insert (lift r86 25 (by decide) w992)
    (single (lift r87 25 (by decide) w994)) (by decide))
theorem w996 : Paths bank 42 22 576 52 :=
  onePath (lift r85 21 (by decide) w995)
theorem w997 : Paths bank 49 24 562 52 :=
  forget (insert (lift r97 24 (by decide) w992)
    (single (lift r98 24 (by decide) w994)) (by decide))
theorem w998 : Paths bank 48 22 576 52 :=
  onePath (lift r96 21 (by decide) w997)
theorem w999 : Paths bank 16 21 591 324 :=
  forget (insert (lift r40 20 (by decide) w974)
    (insert (lift r38 20 (by decide) w938)
    (insert (lift r44 20 (by decide) w996)
    (insert (lift r45 20 (by decide) w998)
    (insert (lift r41 20 (by decide) w976)
    (single (lift r39 20 (by decide) w958)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1000 : Paths bank 15 19 607 324 :=
  onePath (lift r37 18 (by decide) w999)
theorem w1001 : Paths bank 4 22 591 324 :=
  forget (insert (lift r6 21 (by decide) w974)
    (insert (lift r4 21 (by decide) w938)
    (insert (lift r10 21 (by decide) w996)
    (insert (lift r11 21 (by decide) w998)
    (insert (lift r7 21 (by decide) w976)
    (single (lift r5 21 (by decide) w958)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1002 : Paths bank 21 19 607 324 :=
  onePath (lift r56 18 (by decide) w1001)
theorem w1003 : Paths bank 61 15 475 32 :=
  forget (insert (lift r109 14 (by decide) w962)
    (single (lift r108 14 (by decide) w960)) (by decide))
theorem w1004 : Paths bank 60 17 491 32 :=
  onePath (lift r106 14 (by decide) w1003)
theorem w1005 : Paths bank 77 16 475 32 :=
  forget (insert (lift r122 15 (by decide) w962)
    (single (lift r121 15 (by decide) w960)) (by decide))
theorem w1006 : Paths bank 76 17 491 32 :=
  onePath (lift r119 15 (by decide) w1005)
theorem w1007 : Paths bank 143 17 509 64 :=
  forget (insert (lift r144 16 (by decide) w1006)
    (single (lift r143 16 (by decide) w1004)) (by decide))
theorem w1008 : Paths bank 142 17 525 64 :=
  onePath (lift r141 16 (by decide) w1007)
theorem w1009 : Paths bank 31 19 539 64 :=
  onePath (lift r68 16 (by decide) w1008)
theorem w1010 : Paths bank 30 21 555 64 :=
  onePath (lift r66 18 (by decide) w1009)
theorem w1011 : Paths bank 61 19 539 160 :=
  forget (insert (lift r109 18 (by decide) w970)
    (insert (lift r107 18 (by decide) w966)
    (single (lift r108 18 (by decide) w968)) (by decide)) (by decide))
theorem w1012 : Paths bank 60 21 555 160 :=
  onePath (lift r106 18 (by decide) w1011)
theorem w1013 : Paths bank 77 20 539 160 :=
  forget (insert (lift r122 19 (by decide) w970)
    (insert (lift r120 19 (by decide) w966)
    (single (lift r121 19 (by decide) w968)) (by decide)) (by decide))
theorem w1014 : Paths bank 76 21 555 160 :=
  onePath (lift r119 19 (by decide) w1013)
theorem w1015 : Paths bank 45 21 570 384 :=
  forget (insert (lift r91 20 (by decide) w1014)
    (insert (lift r89 20 (by decide) w1010)
    (single (lift r90 20 (by decide) w1012)) (by decide)) (by decide))
theorem w1016 : Paths bank 44 22 584 384 :=
  onePath (lift r88 20 (by decide) w1015)
theorem w1017 : Paths bank 47 20 570 384 :=
  forget (insert (lift r95 19 (by decide) w1014)
    (insert (lift r93 19 (by decide) w1010)
    (single (lift r94 19 (by decide) w1012)) (by decide)) (by decide))
theorem w1018 : Paths bank 46 22 584 384 :=
  onePath (lift r92 19 (by decide) w1017)
theorem w1019 : Paths bank 43 22 594 768 :=
  forget (insert (lift r86 22 (by decide) w1016)
    (single (lift r87 22 (by decide) w1018)) (by decide))
theorem w1020 : Paths bank 42 19 608 768 :=
  onePath (lift r85 18 (by decide) w1019)
theorem w1021 : Paths bank 49 21 594 768 :=
  forget (insert (lift r97 21 (by decide) w1016)
    (single (lift r98 21 (by decide) w1018)) (by decide))
theorem w1022 : Paths bank 48 19 608 768 :=
  onePath (lift r96 18 (by decide) w1021)
theorem w1023 : Paths bank 16 18 623 2256 :=
  forget (insert (lift r38 17 (by decide) w914)
    (insert (lift r44 17 (by decide) w1020)
    (insert (lift r45 17 (by decide) w1022)
    (insert (lift r41 17 (by decide) w1002)
    (single (lift r39 17 (by decide) w1000)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1024 : Paths bank 15 16 639 2256 :=
  onePath (lift r37 15 (by decide) w1023)
theorem w1025 : Paths bank 4 19 623 2256 :=
  forget (insert (lift r4 18 (by decide) w914)
    (insert (lift r10 18 (by decide) w1020)
    (insert (lift r11 18 (by decide) w1022)
    (insert (lift r7 18 (by decide) w1002)
    (single (lift r5 18 (by decide) w1000)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1026 : Paths bank 21 16 639 2256 :=
  onePath (lift r56 15 (by decide) w1025)
theorem w1027 : Paths bank 16 15 655 4538 :=
  forget (insert (lift r38 14 (by decide) w886)
    (insert (lift r41 14 (by decide) w1026)
    (single (lift r39 14 (by decide) w1024)) (by decide)) (by decide))
theorem w1028 : Paths bank 15 13 671 4538 :=
  onePath (lift r37 12 (by decide) w1027)
theorem w1029 : Paths bank 4 16 655 4538 :=
  forget (insert (lift r4 15 (by decide) w886)
    (insert (lift r7 15 (by decide) w1026)
    (single (lift r5 15 (by decide) w1024)) (by decide)) (by decide))
theorem w1030 : Paths bank 21 13 671 4538 :=
  onePath (lift r56 12 (by decide) w1029)
theorem w1031 : Paths bank 16 12 687 9084 :=
  forget (insert (lift r38 11 (by decide) w854)
    (insert (lift r41 11 (by decide) w1030)
    (single (lift r39 11 (by decide) w1028)) (by decide)) (by decide))
theorem w1032 : Paths bank 15 10 703 9084 :=
  onePath (lift r37 9 (by decide) w1031)
theorem w1033 : Paths bank 4 13 687 9084 :=
  forget (insert (lift r4 12 (by decide) w854)
    (insert (lift r7 12 (by decide) w1030)
    (single (lift r5 12 (by decide) w1028)) (by decide)) (by decide))
theorem w1034 : Paths bank 21 10 703 9084 :=
  onePath (lift r56 9 (by decide) w1033)
theorem w1035 : Paths bank 16 9 719 18170 :=
  forget (insert (lift r38 8 (by decide) w826)
    (insert (lift r41 8 (by decide) w1034)
    (single (lift r39 8 (by decide) w1032)) (by decide)) (by decide))
theorem w1036 : Paths bank 15 7 735 18170 :=
  onePath (lift r37 6 (by decide) w1035)
theorem w1037 : Paths bank 4 10 719 18170 :=
  forget (insert (lift r4 9 (by decide) w826)
    (insert (lift r7 9 (by decide) w1034)
    (single (lift r5 9 (by decide) w1032)) (by decide)) (by decide))
theorem w1038 : Paths bank 21 7 735 18170 :=
  onePath (lift r56 6 (by decide) w1037)
theorem w1039 : Paths bank 16 6 751 36340 :=
  forget (insert (lift r41 5 (by decide) w1038)
    (single (lift r39 5 (by decide) w1036)) (by decide))
theorem w1040 : Paths bank 15 4 767 36340 :=
  onePath (lift r37 3 (by decide) w1039)
theorem w1041 : Paths bank 4 7 751 36340 :=
  forget (insert (lift r7 6 (by decide) w1038)
    (single (lift r5 6 (by decide) w1036)) (by decide))
theorem w1042 : Paths bank 21 4 767 36340 :=
  onePath (lift r56 3 (by decide) w1041)
theorem w1043 : Paths bank 16 3 783 72680 :=
  forget (insert (lift r41 2 (by decide) w1042)
    (single (lift r39 2 (by decide) w1040)) (by decide))
theorem w1044 : Paths bank 15 1 799 72680 :=
  onePath (lift r37 0 (by decide) w1043)
theorem w1045 : Paths bank 4 4 783 72680 :=
  forget (insert (lift r7 3 (by decide) w1042)
    (single (lift r5 3 (by decide) w1040)) (by decide))
theorem w1046 : Paths bank 21 1 799 72680 :=
  onePath (lift r56 0 (by decide) w1045)
theorem w1047 : Paths bank 4 1 815 145360 :=
  forget (insert (lift r7 0 (by decide) w1046)
    (single (lift r5 0 (by decide) w1044)) (by decide))
theorem w1048 : Paths bank 27 0 831 145360 :=
  onePath (lift r61 0 (by decide) w1047)
theorem w1049 : Paths bank 26 0 845 145360 :=
  onePath (lift r60 0 (by decide) w1048)
theorem w1050 : Paths bank 25 0 851 145360 :=
  onePath (lift r59 0 (by decide) w1049)
theorem w1051 : Paths bank 24 0 863 145360 :=
  onePath (lift r58 0 (by decide) w1050)
theorem w1052 : Paths bank 23 0 881 145360 :=
  onePath (lift r57 0 (by decide) w1051)
theorem w1053 : Paths bank 2 0 896 5257932 :=
  forget (insert (lift r2 0 (by decide) w1052)
    (single (lift r1 0 (by decide) w798)) (by decide))
theorem w1054 : Paths bank 1 0 905 5257932 :=
  onePath (lift r0 0 (by decide) w1053)

theorem count908 {m : Nat} {f : Policy} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 908 5257932 :=
  every_path hm ext periodic w1054

end Diagonal.Choice.Detour.Network.Third
#print axioms Diagonal.Choice.Detour.Network.Third.count368
#print axioms Diagonal.Choice.Detour.Network.Third.count480
#print axioms Diagonal.Choice.Detour.Network.Third.count460
#print axioms Diagonal.Choice.Detour.Network.Third.count908
