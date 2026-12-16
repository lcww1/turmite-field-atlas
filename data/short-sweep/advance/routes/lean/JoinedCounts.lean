import Joined

/-! Positive branches of the dynamic programme. -/
namespace Diagonal.Choice.Detour.Network.Joined
set_option maxRecDepth 8192
set_option maxHeartbeats 5000000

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
theorem w15 : Paths bank 61 6 235 1 :=
  onePath (lift r162 5 (by decide) w14)
theorem w16 : Paths bank 60 8 251 1 :=
  onePath (lift r106 5 (by decide) w15)
theorem w17 : Paths bank 77 7 235 1 :=
  onePath (lift r164 6 (by decide) w14)
theorem w18 : Paths bank 76 8 251 1 :=
  onePath (lift r119 6 (by decide) w17)
theorem w19 : Paths bank 143 8 269 2 :=
  forget (insert (lift r144 7 (by decide) w18)
    (single (lift r143 7 (by decide) w16)) (by decide))
theorem w20 : Paths bank 142 8 285 2 :=
  onePath (lift r141 7 (by decide) w19)
theorem w21 : Paths bank 31 10 299 2 :=
  onePath (lift r68 7 (by decide) w20)
theorem w22 : Paths bank 909 13 313 2 :=
  onePath (lift r189 9 (by decide) w21)
theorem w23 : Paths bank 908 13 327 2 :=
  onePath (lift r188 12 (by decide) w22)
theorem w24 : Paths bank 907 12 346 2 :=
  onePath (lift r187 11 (by decide) w23)
theorem w25 : Paths bank 523 13 368 2 :=
  onePath (lift r186 11 (by decide) w24)
theorem w26 : Paths bank 522 15 388 2 :=
  onePath (lift r173 12 (by decide) w25)
theorem w27 : Paths bank 521 15 412 2 :=
  onePath (lift r172 14 (by decide) w26)
theorem w28 : Paths bank 520 16 438 2 :=
  onePath (lift r171 14 (by decide) w27)
theorem w29 : Paths bank 519 17 460 2 :=
  onePath (lift r170 15 (by decide) w28)
theorem w30 : Paths bank 518 19 481 2 :=
  onePath (lift r169 16 (by decide) w29)
theorem w31 : Paths bank 61 18 499 2 :=
  onePath (lift r162 17 (by decide) w30)
theorem w32 : Paths bank 60 20 515 2 :=
  onePath (lift r106 17 (by decide) w31)
theorem w33 : Paths bank 77 19 499 2 :=
  onePath (lift r164 18 (by decide) w30)
theorem w34 : Paths bank 76 20 515 2 :=
  onePath (lift r119 18 (by decide) w33)
theorem w35 : Paths bank 386 20 532 4 :=
  forget (insert (lift r154 19 (by decide) w34)
    (single (lift r153 19 (by decide) w32)) (by decide))
theorem w36 : Paths bank 385 20 546 4 :=
  onePath (lift r151 18 (by decide) w35)
theorem w37 : Paths bank 18 22 556 4 :=
  onePath (lift r53 18 (by decide) w36)
theorem w38 : Paths bank 17 22 570 4 :=
  onePath (lift r51 20 (by decide) w37)
theorem w39 : Paths bank 16 21 583 4 :=
  onePath (lift r40 20 (by decide) w38)
theorem w40 : Paths bank 15 19 599 4 :=
  onePath (lift r37 18 (by decide) w39)
theorem w41 : Paths bank 4 22 583 4 :=
  onePath (lift r6 21 (by decide) w38)
theorem w42 : Paths bank 21 19 599 4 :=
  onePath (lift r56 18 (by decide) w41)
theorem w43 : Paths bank 61 7 267 2 :=
  forget (insert (lift r109 6 (by decide) w18)
    (single (lift r108 6 (by decide) w16)) (by decide))
theorem w44 : Paths bank 60 9 283 2 :=
  onePath (lift r106 6 (by decide) w43)
theorem w45 : Paths bank 77 8 267 2 :=
  forget (insert (lift r122 7 (by decide) w18)
    (single (lift r121 7 (by decide) w16)) (by decide))
theorem w46 : Paths bank 76 9 283 2 :=
  onePath (lift r119 7 (by decide) w45)
theorem w47 : Paths bank 143 9 301 4 :=
  forget (insert (lift r144 8 (by decide) w46)
    (single (lift r143 8 (by decide) w44)) (by decide))
theorem w48 : Paths bank 142 9 317 4 :=
  onePath (lift r141 8 (by decide) w47)
theorem w49 : Paths bank 31 11 331 4 :=
  onePath (lift r68 8 (by decide) w48)
theorem w50 : Paths bank 909 14 345 4 :=
  onePath (lift r189 10 (by decide) w49)
theorem w51 : Paths bank 908 14 359 4 :=
  onePath (lift r188 13 (by decide) w50)
theorem w52 : Paths bank 907 13 378 4 :=
  onePath (lift r187 12 (by decide) w51)
theorem w53 : Paths bank 523 14 400 4 :=
  onePath (lift r186 12 (by decide) w52)
theorem w54 : Paths bank 522 16 420 4 :=
  onePath (lift r173 13 (by decide) w53)
theorem w55 : Paths bank 521 16 444 4 :=
  onePath (lift r172 15 (by decide) w54)
theorem w56 : Paths bank 520 17 470 4 :=
  onePath (lift r171 15 (by decide) w55)
theorem w57 : Paths bank 519 18 492 4 :=
  onePath (lift r170 16 (by decide) w56)
theorem w58 : Paths bank 518 20 513 4 :=
  onePath (lift r169 17 (by decide) w57)
theorem w59 : Paths bank 61 19 531 8 :=
  forget (insert (lift r109 18 (by decide) w34)
    (insert (lift r108 18 (by decide) w32)
    (single (lift r162 18 (by decide) w58)) (by decide)) (by decide))
theorem w60 : Paths bank 60 21 547 8 :=
  onePath (lift r106 18 (by decide) w59)
theorem w61 : Paths bank 77 20 531 8 :=
  forget (insert (lift r122 19 (by decide) w34)
    (insert (lift r121 19 (by decide) w32)
    (single (lift r164 19 (by decide) w58)) (by decide)) (by decide))
theorem w62 : Paths bank 76 21 547 8 :=
  onePath (lift r119 19 (by decide) w61)
theorem w63 : Paths bank 61 8 299 4 :=
  forget (insert (lift r109 7 (by decide) w46)
    (single (lift r108 7 (by decide) w44)) (by decide))
theorem w64 : Paths bank 60 10 315 4 :=
  onePath (lift r106 7 (by decide) w63)
theorem w65 : Paths bank 77 9 299 4 :=
  forget (insert (lift r122 8 (by decide) w46)
    (single (lift r121 8 (by decide) w44)) (by decide))
theorem w66 : Paths bank 76 10 315 4 :=
  onePath (lift r119 8 (by decide) w65)
theorem w67 : Paths bank 143 10 333 8 :=
  forget (insert (lift r144 9 (by decide) w66)
    (single (lift r143 9 (by decide) w64)) (by decide))
theorem w68 : Paths bank 142 10 349 8 :=
  onePath (lift r141 9 (by decide) w67)
theorem w69 : Paths bank 31 12 363 8 :=
  onePath (lift r68 9 (by decide) w68)
theorem w70 : Paths bank 909 15 377 8 :=
  onePath (lift r189 11 (by decide) w69)
theorem w71 : Paths bank 908 15 391 8 :=
  onePath (lift r188 14 (by decide) w70)
theorem w72 : Paths bank 907 14 410 8 :=
  onePath (lift r187 13 (by decide) w71)
theorem w73 : Paths bank 523 15 432 8 :=
  onePath (lift r186 13 (by decide) w72)
theorem w74 : Paths bank 522 17 452 8 :=
  onePath (lift r173 14 (by decide) w73)
theorem w75 : Paths bank 521 17 476 8 :=
  onePath (lift r172 16 (by decide) w74)
theorem w76 : Paths bank 520 18 502 8 :=
  onePath (lift r171 16 (by decide) w75)
theorem w77 : Paths bank 519 19 524 8 :=
  onePath (lift r170 17 (by decide) w76)
theorem w78 : Paths bank 518 21 545 8 :=
  onePath (lift r169 18 (by decide) w77)
theorem w79 : Paths bank 45 21 562 24 :=
  forget (insert (lift r91 20 (by decide) w62)
    (insert (lift r90 20 (by decide) w60)
    (single (lift r159 20 (by decide) w78)) (by decide)) (by decide))
theorem w80 : Paths bank 44 22 576 24 :=
  onePath (lift r88 20 (by decide) w79)
theorem w81 : Paths bank 47 20 562 24 :=
  forget (insert (lift r95 19 (by decide) w62)
    (insert (lift r94 19 (by decide) w60)
    (single (lift r160 19 (by decide) w78)) (by decide)) (by decide))
theorem w82 : Paths bank 46 22 576 24 :=
  onePath (lift r92 19 (by decide) w81)
theorem w83 : Paths bank 43 22 586 48 :=
  forget (insert (lift r86 22 (by decide) w80)
    (single (lift r87 22 (by decide) w82)) (by decide))
theorem w84 : Paths bank 42 19 600 48 :=
  onePath (lift r85 18 (by decide) w83)
theorem w85 : Paths bank 49 21 586 48 :=
  forget (insert (lift r97 21 (by decide) w80)
    (single (lift r98 21 (by decide) w82)) (by decide))
theorem w86 : Paths bank 48 19 600 48 :=
  onePath (lift r96 18 (by decide) w85)
theorem w87 : Paths bank 16 18 615 104 :=
  forget (insert (lift r44 17 (by decide) w84)
    (insert (lift r45 17 (by decide) w86)
    (insert (lift r41 17 (by decide) w42)
    (single (lift r39 17 (by decide) w40)) (by decide)) (by decide)) (by decide))
theorem w88 : Paths bank 15 16 631 104 :=
  onePath (lift r37 15 (by decide) w87)
theorem w89 : Paths bank 4 19 615 104 :=
  forget (insert (lift r10 18 (by decide) w84)
    (insert (lift r11 18 (by decide) w86)
    (insert (lift r7 18 (by decide) w42)
    (single (lift r5 18 (by decide) w40)) (by decide)) (by decide)) (by decide))
theorem w90 : Paths bank 21 16 631 104 :=
  onePath (lift r56 15 (by decide) w89)
theorem w91 : Paths bank 16 15 647 208 :=
  forget (insert (lift r41 14 (by decide) w90)
    (single (lift r39 14 (by decide) w88)) (by decide))
theorem w92 : Paths bank 15 13 663 208 :=
  onePath (lift r37 12 (by decide) w91)
theorem w93 : Paths bank 4 16 647 208 :=
  forget (insert (lift r7 15 (by decide) w90)
    (single (lift r5 15 (by decide) w88)) (by decide))
theorem w94 : Paths bank 21 13 663 208 :=
  onePath (lift r56 12 (by decide) w93)
theorem w95 : Paths bank 16 12 679 416 :=
  forget (insert (lift r41 11 (by decide) w94)
    (single (lift r39 11 (by decide) w92)) (by decide))
theorem w96 : Paths bank 15 10 695 416 :=
  onePath (lift r37 9 (by decide) w95)
theorem w97 : Paths bank 4 13 679 416 :=
  forget (insert (lift r7 12 (by decide) w94)
    (single (lift r5 12 (by decide) w92)) (by decide))
theorem w98 : Paths bank 21 10 695 416 :=
  onePath (lift r56 9 (by decide) w97)
theorem w99 : Paths bank 16 9 711 832 :=
  forget (insert (lift r41 8 (by decide) w98)
    (single (lift r39 8 (by decide) w96)) (by decide))
theorem w100 : Paths bank 15 7 727 832 :=
  onePath (lift r37 6 (by decide) w99)
theorem w101 : Paths bank 4 10 711 832 :=
  forget (insert (lift r7 9 (by decide) w98)
    (single (lift r5 9 (by decide) w96)) (by decide))
theorem w102 : Paths bank 21 7 727 832 :=
  onePath (lift r56 6 (by decide) w101)
theorem w103 : Paths bank 16 6 743 1664 :=
  forget (insert (lift r41 5 (by decide) w102)
    (single (lift r39 5 (by decide) w100)) (by decide))
theorem w104 : Paths bank 15 4 759 1664 :=
  onePath (lift r37 3 (by decide) w103)
theorem w105 : Paths bank 4 7 743 1664 :=
  forget (insert (lift r7 6 (by decide) w102)
    (single (lift r5 6 (by decide) w100)) (by decide))
theorem w106 : Paths bank 21 4 759 1664 :=
  onePath (lift r56 3 (by decide) w105)
theorem w107 : Paths bank 16 3 775 3328 :=
  forget (insert (lift r41 2 (by decide) w106)
    (single (lift r39 2 (by decide) w104)) (by decide))
theorem w108 : Paths bank 15 1 791 3328 :=
  onePath (lift r37 0 (by decide) w107)
theorem w109 : Paths bank 4 4 775 3328 :=
  forget (insert (lift r7 3 (by decide) w106)
    (single (lift r5 3 (by decide) w104)) (by decide))
theorem w110 : Paths bank 21 1 791 3328 :=
  onePath (lift r56 0 (by decide) w109)
theorem w111 : Paths bank 4 1 807 6656 :=
  forget (insert (lift r7 0 (by decide) w110)
    (single (lift r5 0 (by decide) w108)) (by decide))
theorem w112 : Paths bank 3 0 823 6656 :=
  onePath (lift r3 0 (by decide) w111)
theorem w113 : Paths bank 2 0 840 6656 :=
  onePath (lift r1 0 (by decide) w112)
theorem w114 : Paths bank 1 0 849 6656 :=
  onePath (lift r0 0 (by decide) w113)

theorem count852 {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 852 6656 :=
  every_path hm ext periodic w114

theorem w115 : Paths bank 30 13 347 4 :=
  onePath (lift r66 10 (by decide) w49)
theorem w116 : Paths bank 30 12 315 2 :=
  onePath (lift r66 9 (by decide) w21)
theorem w117 : Paths bank 61 11 331 2 :=
  onePath (lift r107 10 (by decide) w116)
theorem w118 : Paths bank 60 13 347 2 :=
  onePath (lift r106 10 (by decide) w117)
theorem w119 : Paths bank 77 12 331 2 :=
  onePath (lift r120 11 (by decide) w116)
theorem w120 : Paths bank 76 13 347 2 :=
  onePath (lift r119 11 (by decide) w119)
theorem w121 : Paths bank 386 13 364 8 :=
  forget (insert (lift r154 12 (by decide) w120)
    (insert (lift r152 12 (by decide) w115)
    (single (lift r153 12 (by decide) w118)) (by decide)) (by decide))
theorem w122 : Paths bank 385 13 378 8 :=
  onePath (lift r151 11 (by decide) w121)
theorem w123 : Paths bank 18 15 388 8 :=
  onePath (lift r53 11 (by decide) w122)
theorem w124 : Paths bank 239 14 402 8 :=
  onePath (lift r145 13 (by decide) w123)
theorem w125 : Paths bank 37 14 417 8 :=
  onePath (lift r81 13 (by decide) w124)
theorem w126 : Paths bank 36 12 433 8 :=
  onePath (lift r76 11 (by decide) w125)
theorem w127 : Paths bank 6 13 449 8 :=
  onePath (lift r21 11 (by decide) w126)
theorem w128 : Paths bank 38 12 465 8 :=
  onePath (lift r82 11 (by decide) w127)
theorem w129 : Paths bank 37 12 481 8 :=
  onePath (lift r77 11 (by decide) w128)
theorem w130 : Paths bank 36 10 497 8 :=
  onePath (lift r76 9 (by decide) w129)
theorem w131 : Paths bank 6 11 513 8 :=
  onePath (lift r21 9 (by decide) w130)
theorem w132 : Paths bank 38 10 529 8 :=
  onePath (lift r82 9 (by decide) w131)
theorem w133 : Paths bank 37 10 545 8 :=
  onePath (lift r77 9 (by decide) w132)
theorem w134 : Paths bank 36 8 561 8 :=
  onePath (lift r76 7 (by decide) w133)
theorem w135 : Paths bank 6 9 577 8 :=
  onePath (lift r21 7 (by decide) w134)
theorem w136 : Paths bank 38 8 593 8 :=
  onePath (lift r82 7 (by decide) w135)
theorem w137 : Paths bank 37 8 609 8 :=
  onePath (lift r77 7 (by decide) w136)
theorem w138 : Paths bank 36 6 625 8 :=
  onePath (lift r76 5 (by decide) w137)
theorem w139 : Paths bank 6 7 641 8 :=
  onePath (lift r21 5 (by decide) w138)
theorem w140 : Paths bank 38 6 657 8 :=
  onePath (lift r82 5 (by decide) w139)
theorem w141 : Paths bank 37 6 673 8 :=
  onePath (lift r77 5 (by decide) w140)
theorem w142 : Paths bank 36 4 689 8 :=
  onePath (lift r76 3 (by decide) w141)
theorem w143 : Paths bank 6 5 705 8 :=
  onePath (lift r21 3 (by decide) w142)
theorem w144 : Paths bank 38 4 721 8 :=
  onePath (lift r82 3 (by decide) w143)
theorem w145 : Paths bank 37 4 737 8 :=
  onePath (lift r77 3 (by decide) w144)
theorem w146 : Paths bank 36 2 753 8 :=
  onePath (lift r76 1 (by decide) w145)
theorem w147 : Paths bank 6 3 769 8 :=
  onePath (lift r21 1 (by decide) w146)
theorem w148 : Paths bank 38 2 785 8 :=
  onePath (lift r82 1 (by decide) w147)
theorem w149 : Paths bank 37 2 801 8 :=
  onePath (lift r77 1 (by decide) w148)
theorem w150 : Paths bank 36 0 817 8 :=
  onePath (lift r75 0 (by decide) w149)
theorem w151 : Paths bank 6 1 833 8 :=
  onePath (lift r20 0 (by decide) w150)
theorem w152 : Paths bank 5 1 849 8 :=
  onePath (lift r17 0 (by decide) w151)
theorem w153 : Paths bank 143 12 333 2 :=
  onePath (lift r142 11 (by decide) w116)
theorem w154 : Paths bank 142 12 349 2 :=
  onePath (lift r141 11 (by decide) w153)
theorem w155 : Paths bank 83 14 364 2 :=
  onePath (lift r127 11 (by decide) w154)
theorem w156 : Paths bank 82 17 378 2 :=
  onePath (lift r125 13 (by decide) w155)
theorem w157 : Paths bank 81 17 388 2 :=
  onePath (lift r124 15 (by decide) w156)
theorem w158 : Paths bank 80 15 402 2 :=
  onePath (lift r123 14 (by decide) w157)
theorem w159 : Paths bank 6 16 417 2 :=
  onePath (lift r23 14 (by decide) w158)
theorem w160 : Paths bank 38 15 433 2 :=
  onePath (lift r82 14 (by decide) w159)
theorem w161 : Paths bank 30 14 379 8 :=
  onePath (lift r66 11 (by decide) w69)
theorem w162 : Paths bank 61 12 363 8 :=
  forget (insert (lift r109 11 (by decide) w120)
    (insert (lift r107 11 (by decide) w115)
    (single (lift r108 11 (by decide) w118)) (by decide)) (by decide))
theorem w163 : Paths bank 60 14 379 8 :=
  onePath (lift r106 11 (by decide) w162)
theorem w164 : Paths bank 77 13 363 8 :=
  forget (insert (lift r122 12 (by decide) w120)
    (insert (lift r120 12 (by decide) w115)
    (single (lift r121 12 (by decide) w118)) (by decide)) (by decide))
theorem w165 : Paths bank 76 14 379 8 :=
  onePath (lift r119 12 (by decide) w164)
theorem w166 : Paths bank 386 14 396 24 :=
  forget (insert (lift r154 13 (by decide) w165)
    (insert (lift r152 13 (by decide) w161)
    (single (lift r153 13 (by decide) w163)) (by decide)) (by decide))
theorem w167 : Paths bank 385 14 410 24 :=
  onePath (lift r151 12 (by decide) w166)
theorem w168 : Paths bank 18 16 420 24 :=
  onePath (lift r53 12 (by decide) w167)
theorem w169 : Paths bank 239 15 434 24 :=
  onePath (lift r145 14 (by decide) w168)
theorem w170 : Paths bank 37 15 449 26 :=
  forget (insert (lift r81 14 (by decide) w169)
    (single (lift r77 14 (by decide) w160)) (by decide))
theorem w171 : Paths bank 36 13 465 26 :=
  onePath (lift r76 12 (by decide) w170)
theorem w172 : Paths bank 6 14 481 26 :=
  onePath (lift r21 12 (by decide) w171)
theorem w173 : Paths bank 38 13 497 26 :=
  onePath (lift r82 12 (by decide) w172)
theorem w174 : Paths bank 37 13 513 26 :=
  onePath (lift r77 12 (by decide) w173)
theorem w175 : Paths bank 36 11 529 26 :=
  onePath (lift r76 10 (by decide) w174)
theorem w176 : Paths bank 6 12 545 26 :=
  onePath (lift r21 10 (by decide) w175)
theorem w177 : Paths bank 38 11 561 26 :=
  onePath (lift r82 10 (by decide) w176)
theorem w178 : Paths bank 37 11 577 26 :=
  onePath (lift r77 10 (by decide) w177)
theorem w179 : Paths bank 36 9 593 26 :=
  onePath (lift r76 8 (by decide) w178)
theorem w180 : Paths bank 6 10 609 26 :=
  onePath (lift r21 8 (by decide) w179)
theorem w181 : Paths bank 38 9 625 26 :=
  onePath (lift r82 8 (by decide) w180)
theorem w182 : Paths bank 37 9 641 26 :=
  onePath (lift r77 8 (by decide) w181)
theorem w183 : Paths bank 36 7 657 26 :=
  onePath (lift r76 6 (by decide) w182)
theorem w184 : Paths bank 6 8 673 26 :=
  onePath (lift r21 6 (by decide) w183)
theorem w185 : Paths bank 38 7 689 26 :=
  onePath (lift r82 6 (by decide) w184)
theorem w186 : Paths bank 37 7 705 26 :=
  onePath (lift r77 6 (by decide) w185)
theorem w187 : Paths bank 36 5 721 26 :=
  onePath (lift r76 4 (by decide) w186)
theorem w188 : Paths bank 6 6 737 26 :=
  onePath (lift r21 4 (by decide) w187)
theorem w189 : Paths bank 38 5 753 26 :=
  onePath (lift r82 4 (by decide) w188)
theorem w190 : Paths bank 37 5 769 26 :=
  onePath (lift r77 4 (by decide) w189)
theorem w191 : Paths bank 36 3 785 26 :=
  onePath (lift r76 2 (by decide) w190)
theorem w192 : Paths bank 6 4 801 26 :=
  onePath (lift r21 2 (by decide) w191)
theorem w193 : Paths bank 5 4 817 26 :=
  onePath (lift r17 3 (by decide) w192)
theorem w194 : Paths bank 143 13 365 8 :=
  forget (insert (lift r144 12 (by decide) w120)
    (insert (lift r142 12 (by decide) w115)
    (single (lift r143 12 (by decide) w118)) (by decide)) (by decide))
theorem w195 : Paths bank 142 13 381 8 :=
  onePath (lift r141 12 (by decide) w194)
theorem w196 : Paths bank 83 15 396 8 :=
  onePath (lift r127 12 (by decide) w195)
theorem w197 : Paths bank 82 18 410 8 :=
  onePath (lift r125 14 (by decide) w196)
theorem w198 : Paths bank 81 18 420 8 :=
  onePath (lift r124 16 (by decide) w197)
theorem w199 : Paths bank 80 16 434 8 :=
  onePath (lift r123 15 (by decide) w198)
theorem w200 : Paths bank 6 17 449 8 :=
  onePath (lift r23 15 (by decide) w199)
theorem w201 : Paths bank 38 16 465 8 :=
  onePath (lift r82 15 (by decide) w200)
theorem w202 : Paths bank 61 9 331 8 :=
  forget (insert (lift r109 8 (by decide) w66)
    (single (lift r108 8 (by decide) w64)) (by decide))
theorem w203 : Paths bank 60 11 347 8 :=
  onePath (lift r106 8 (by decide) w202)
theorem w204 : Paths bank 77 10 331 8 :=
  forget (insert (lift r122 9 (by decide) w66)
    (single (lift r121 9 (by decide) w64)) (by decide))
theorem w205 : Paths bank 76 11 347 8 :=
  onePath (lift r119 9 (by decide) w204)
theorem w206 : Paths bank 143 11 365 16 :=
  forget (insert (lift r144 10 (by decide) w205)
    (single (lift r143 10 (by decide) w203)) (by decide))
theorem w207 : Paths bank 142 11 381 16 :=
  onePath (lift r141 10 (by decide) w206)
theorem w208 : Paths bank 31 13 395 16 :=
  onePath (lift r68 10 (by decide) w207)
theorem w209 : Paths bank 30 15 411 16 :=
  onePath (lift r66 12 (by decide) w208)
theorem w210 : Paths bank 61 13 395 24 :=
  forget (insert (lift r109 12 (by decide) w165)
    (insert (lift r107 12 (by decide) w161)
    (single (lift r108 12 (by decide) w163)) (by decide)) (by decide))
theorem w211 : Paths bank 60 15 411 24 :=
  onePath (lift r106 12 (by decide) w210)
theorem w212 : Paths bank 77 14 395 24 :=
  forget (insert (lift r122 13 (by decide) w165)
    (insert (lift r120 13 (by decide) w161)
    (single (lift r121 13 (by decide) w163)) (by decide)) (by decide))
theorem w213 : Paths bank 76 15 411 24 :=
  onePath (lift r119 13 (by decide) w212)
theorem w214 : Paths bank 386 15 428 64 :=
  forget (insert (lift r154 14 (by decide) w213)
    (insert (lift r152 14 (by decide) w209)
    (single (lift r153 14 (by decide) w211)) (by decide)) (by decide))
theorem w215 : Paths bank 385 15 442 64 :=
  onePath (lift r151 13 (by decide) w214)
theorem w216 : Paths bank 18 17 452 64 :=
  onePath (lift r53 13 (by decide) w215)
theorem w217 : Paths bank 239 16 466 64 :=
  onePath (lift r145 15 (by decide) w216)
theorem w218 : Paths bank 37 16 481 72 :=
  forget (insert (lift r81 15 (by decide) w217)
    (single (lift r77 15 (by decide) w201)) (by decide))
theorem w219 : Paths bank 36 14 497 72 :=
  onePath (lift r76 13 (by decide) w218)
theorem w220 : Paths bank 6 15 513 72 :=
  onePath (lift r21 13 (by decide) w219)
theorem w221 : Paths bank 38 14 529 72 :=
  onePath (lift r82 13 (by decide) w220)
theorem w222 : Paths bank 37 14 545 72 :=
  onePath (lift r77 13 (by decide) w221)
theorem w223 : Paths bank 36 12 561 72 :=
  onePath (lift r76 11 (by decide) w222)
theorem w224 : Paths bank 6 13 577 72 :=
  onePath (lift r21 11 (by decide) w223)
theorem w225 : Paths bank 38 12 593 72 :=
  onePath (lift r82 11 (by decide) w224)
theorem w226 : Paths bank 37 12 609 72 :=
  onePath (lift r77 11 (by decide) w225)
theorem w227 : Paths bank 36 10 625 72 :=
  onePath (lift r76 9 (by decide) w226)
theorem w228 : Paths bank 6 11 641 72 :=
  onePath (lift r21 9 (by decide) w227)
theorem w229 : Paths bank 38 10 657 72 :=
  onePath (lift r82 9 (by decide) w228)
theorem w230 : Paths bank 37 10 673 72 :=
  onePath (lift r77 9 (by decide) w229)
theorem w231 : Paths bank 36 8 689 72 :=
  onePath (lift r76 7 (by decide) w230)
theorem w232 : Paths bank 6 9 705 72 :=
  onePath (lift r21 7 (by decide) w231)
theorem w233 : Paths bank 38 8 721 72 :=
  onePath (lift r82 7 (by decide) w232)
theorem w234 : Paths bank 37 8 737 72 :=
  onePath (lift r77 7 (by decide) w233)
theorem w235 : Paths bank 36 6 753 72 :=
  onePath (lift r76 5 (by decide) w234)
theorem w236 : Paths bank 6 7 769 72 :=
  onePath (lift r21 5 (by decide) w235)
theorem w237 : Paths bank 5 7 785 72 :=
  onePath (lift r17 6 (by decide) w236)
theorem w238 : Paths bank 69 14 365 2 :=
  onePath (lift r111 11 (by decide) w154)
theorem w239 : Paths bank 9 17 381 2 :=
  onePath (lift r31 13 (by decide) w238)
theorem w240 : Paths bank 20 17 396 2 :=
  onePath (lift r55 16 (by decide) w239)
theorem w241 : Paths bank 19 19 410 2 :=
  onePath (lift r54 16 (by decide) w240)
theorem w242 : Paths bank 69 10 301 2 :=
  onePath (lift r111 7 (by decide) w20)
theorem w243 : Paths bank 9 13 317 2 :=
  onePath (lift r31 9 (by decide) w242)
theorem w244 : Paths bank 33 13 333 2 :=
  onePath (lift r70 12 (by decide) w243)
theorem w245 : Paths bank 32 15 349 2 :=
  onePath (lift r69 12 (by decide) w244)
theorem w246 : Paths bank 14 0 2 1 :=
  onePath (lift r36 0 (by decide) done)
theorem w247 : Paths bank 13 0 6 1 :=
  onePath (lift r35 0 (by decide) w246)
theorem w248 : Paths bank 12 0 13 1 :=
  onePath (lift r34 0 (by decide) w247)
theorem w249 : Paths bank 11 0 22 1 :=
  onePath (lift r33 0 (by decide) w248)
theorem w250 : Paths bank 10 0 37 1 :=
  onePath (lift r32 0 (by decide) w249)
theorem w251 : Paths bank 9 1 53 1 :=
  onePath (lift r30 0 (by decide) w250)
theorem w252 : Paths bank 33 1 69 1 :=
  onePath (lift r70 0 (by decide) w251)
theorem w253 : Paths bank 32 3 85 1 :=
  onePath (lift r69 0 (by decide) w252)
theorem w254 : Paths bank 31 4 99 1 :=
  onePath (lift r67 2 (by decide) w253)
theorem w255 : Paths bank 909 7 113 1 :=
  onePath (lift r189 3 (by decide) w254)
theorem w256 : Paths bank 908 7 127 1 :=
  onePath (lift r188 6 (by decide) w255)
theorem w257 : Paths bank 907 6 146 1 :=
  onePath (lift r187 5 (by decide) w256)
theorem w258 : Paths bank 523 7 168 1 :=
  onePath (lift r186 5 (by decide) w257)
theorem w259 : Paths bank 522 9 188 1 :=
  onePath (lift r173 6 (by decide) w258)
theorem w260 : Paths bank 521 9 212 1 :=
  onePath (lift r172 8 (by decide) w259)
theorem w261 : Paths bank 520 10 238 1 :=
  onePath (lift r171 8 (by decide) w260)
theorem w262 : Paths bank 519 11 260 1 :=
  onePath (lift r170 9 (by decide) w261)
theorem w263 : Paths bank 518 13 281 1 :=
  onePath (lift r169 10 (by decide) w262)
theorem w264 : Paths bank 61 12 299 1 :=
  onePath (lift r162 11 (by decide) w263)
theorem w265 : Paths bank 60 14 315 1 :=
  onePath (lift r106 11 (by decide) w264)
theorem w266 : Paths bank 77 13 299 1 :=
  onePath (lift r164 12 (by decide) w263)
theorem w267 : Paths bank 76 14 315 1 :=
  onePath (lift r119 12 (by decide) w266)
theorem w268 : Paths bank 143 14 333 2 :=
  forget (insert (lift r144 13 (by decide) w267)
    (single (lift r143 13 (by decide) w265)) (by decide))
theorem w269 : Paths bank 142 14 349 2 :=
  onePath (lift r141 13 (by decide) w268)
theorem w270 : Paths bank 31 16 363 4 :=
  forget (insert (lift r67 14 (by decide) w245)
    (single (lift r68 13 (by decide) w269)) (by decide))
theorem w271 : Paths bank 30 18 379 4 :=
  onePath (lift r66 15 (by decide) w270)
theorem w272 : Paths bank 30 6 115 1 :=
  onePath (lift r66 3 (by decide) w254)
theorem w273 : Paths bank 143 6 133 1 :=
  onePath (lift r142 5 (by decide) w272)
theorem w274 : Paths bank 142 6 149 1 :=
  onePath (lift r141 5 (by decide) w273)
theorem w275 : Paths bank 31 8 163 1 :=
  onePath (lift r68 5 (by decide) w274)
theorem w276 : Paths bank 909 11 177 1 :=
  onePath (lift r189 7 (by decide) w275)
theorem w277 : Paths bank 908 11 191 1 :=
  onePath (lift r188 10 (by decide) w276)
theorem w278 : Paths bank 907 10 210 1 :=
  onePath (lift r187 9 (by decide) w277)
theorem w279 : Paths bank 523 11 232 1 :=
  onePath (lift r186 9 (by decide) w278)
theorem w280 : Paths bank 522 13 252 1 :=
  onePath (lift r173 10 (by decide) w279)
theorem w281 : Paths bank 521 13 276 1 :=
  onePath (lift r172 12 (by decide) w280)
theorem w282 : Paths bank 520 14 302 1 :=
  onePath (lift r171 12 (by decide) w281)
theorem w283 : Paths bank 519 15 324 1 :=
  onePath (lift r170 13 (by decide) w282)
theorem w284 : Paths bank 518 17 345 1 :=
  onePath (lift r169 14 (by decide) w283)
theorem w285 : Paths bank 61 16 363 1 :=
  onePath (lift r162 15 (by decide) w284)
theorem w286 : Paths bank 60 18 379 1 :=
  onePath (lift r106 15 (by decide) w285)
theorem w287 : Paths bank 77 17 363 1 :=
  onePath (lift r164 16 (by decide) w284)
theorem w288 : Paths bank 76 18 379 1 :=
  onePath (lift r119 16 (by decide) w287)
theorem w289 : Paths bank 386 18 396 6 :=
  forget (insert (lift r154 17 (by decide) w288)
    (insert (lift r152 17 (by decide) w271)
    (single (lift r153 17 (by decide) w286)) (by decide)) (by decide))
theorem w290 : Paths bank 385 18 410 6 :=
  onePath (lift r151 16 (by decide) w289)
theorem w291 : Paths bank 18 20 420 8 :=
  forget (insert (lift r52 17 (by decide) w241)
    (single (lift r53 16 (by decide) w290)) (by decide))
theorem w292 : Paths bank 239 19 434 8 :=
  onePath (lift r145 18 (by decide) w291)
theorem w293 : Paths bank 37 19 449 8 :=
  onePath (lift r81 18 (by decide) w292)
theorem w294 : Paths bank 36 17 465 8 :=
  onePath (lift r76 16 (by decide) w293)
theorem w295 : Paths bank 143 14 397 24 :=
  forget (insert (lift r144 13 (by decide) w165)
    (insert (lift r142 13 (by decide) w161)
    (single (lift r143 13 (by decide) w163)) (by decide)) (by decide))
theorem w296 : Paths bank 142 14 413 24 :=
  onePath (lift r141 13 (by decide) w295)
theorem w297 : Paths bank 83 16 428 24 :=
  onePath (lift r127 13 (by decide) w296)
theorem w298 : Paths bank 82 19 442 24 :=
  onePath (lift r125 15 (by decide) w297)
theorem w299 : Paths bank 81 19 452 24 :=
  onePath (lift r124 17 (by decide) w298)
theorem w300 : Paths bank 80 17 466 24 :=
  onePath (lift r123 16 (by decide) w299)
theorem w301 : Paths bank 6 18 481 32 :=
  forget (insert (lift r23 16 (by decide) w300)
    (single (lift r21 16 (by decide) w294)) (by decide))
theorem w302 : Paths bank 38 17 497 32 :=
  onePath (lift r82 16 (by decide) w301)
theorem w303 : Paths bank 61 10 363 16 :=
  forget (insert (lift r109 9 (by decide) w205)
    (single (lift r108 9 (by decide) w203)) (by decide))
theorem w304 : Paths bank 60 12 379 16 :=
  onePath (lift r106 9 (by decide) w303)
theorem w305 : Paths bank 77 11 363 16 :=
  forget (insert (lift r122 10 (by decide) w205)
    (single (lift r121 10 (by decide) w203)) (by decide))
theorem w306 : Paths bank 76 12 379 16 :=
  onePath (lift r119 10 (by decide) w305)
theorem w307 : Paths bank 143 12 397 32 :=
  forget (insert (lift r144 11 (by decide) w306)
    (single (lift r143 11 (by decide) w304)) (by decide))
theorem w308 : Paths bank 142 12 413 32 :=
  onePath (lift r141 11 (by decide) w307)
theorem w309 : Paths bank 31 14 427 32 :=
  onePath (lift r68 11 (by decide) w308)
theorem w310 : Paths bank 30 16 443 32 :=
  onePath (lift r66 13 (by decide) w309)
theorem w311 : Paths bank 61 14 427 64 :=
  forget (insert (lift r109 13 (by decide) w213)
    (insert (lift r107 13 (by decide) w209)
    (single (lift r108 13 (by decide) w211)) (by decide)) (by decide))
theorem w312 : Paths bank 60 16 443 64 :=
  onePath (lift r106 13 (by decide) w311)
theorem w313 : Paths bank 77 15 427 64 :=
  forget (insert (lift r122 14 (by decide) w213)
    (insert (lift r120 14 (by decide) w209)
    (single (lift r121 14 (by decide) w211)) (by decide)) (by decide))
theorem w314 : Paths bank 76 16 443 64 :=
  onePath (lift r119 14 (by decide) w313)
theorem w315 : Paths bank 386 16 460 160 :=
  forget (insert (lift r154 15 (by decide) w314)
    (insert (lift r152 15 (by decide) w310)
    (single (lift r153 15 (by decide) w312)) (by decide)) (by decide))
theorem w316 : Paths bank 385 16 474 160 :=
  onePath (lift r151 14 (by decide) w315)
theorem w317 : Paths bank 18 18 484 160 :=
  onePath (lift r53 14 (by decide) w316)
theorem w318 : Paths bank 239 17 498 160 :=
  onePath (lift r145 16 (by decide) w317)
theorem w319 : Paths bank 37 17 513 192 :=
  forget (insert (lift r81 16 (by decide) w318)
    (single (lift r77 16 (by decide) w302)) (by decide))
theorem w320 : Paths bank 36 15 529 192 :=
  onePath (lift r76 14 (by decide) w319)
theorem w321 : Paths bank 6 16 545 192 :=
  onePath (lift r21 14 (by decide) w320)
theorem w322 : Paths bank 38 15 561 192 :=
  onePath (lift r82 14 (by decide) w321)
theorem w323 : Paths bank 37 15 577 192 :=
  onePath (lift r77 14 (by decide) w322)
theorem w324 : Paths bank 36 13 593 192 :=
  onePath (lift r76 12 (by decide) w323)
theorem w325 : Paths bank 6 14 609 192 :=
  onePath (lift r21 12 (by decide) w324)
theorem w326 : Paths bank 38 13 625 192 :=
  onePath (lift r82 12 (by decide) w325)
theorem w327 : Paths bank 37 13 641 192 :=
  onePath (lift r77 12 (by decide) w326)
theorem w328 : Paths bank 36 11 657 192 :=
  onePath (lift r76 10 (by decide) w327)
theorem w329 : Paths bank 6 12 673 192 :=
  onePath (lift r21 10 (by decide) w328)
theorem w330 : Paths bank 38 11 689 192 :=
  onePath (lift r82 10 (by decide) w329)
theorem w331 : Paths bank 37 11 705 192 :=
  onePath (lift r77 10 (by decide) w330)
theorem w332 : Paths bank 36 9 721 192 :=
  onePath (lift r76 8 (by decide) w331)
theorem w333 : Paths bank 6 10 737 192 :=
  onePath (lift r21 8 (by decide) w332)
theorem w334 : Paths bank 5 10 753 192 :=
  onePath (lift r17 9 (by decide) w333)
theorem w335 : Paths bank 69 15 397 8 :=
  onePath (lift r111 12 (by decide) w195)
theorem w336 : Paths bank 9 18 413 8 :=
  onePath (lift r31 14 (by decide) w335)
theorem w337 : Paths bank 20 18 428 8 :=
  onePath (lift r55 17 (by decide) w336)
theorem w338 : Paths bank 19 20 442 8 :=
  onePath (lift r54 17 (by decide) w337)
theorem w339 : Paths bank 69 11 333 4 :=
  onePath (lift r111 8 (by decide) w48)
theorem w340 : Paths bank 9 14 349 4 :=
  onePath (lift r31 10 (by decide) w339)
theorem w341 : Paths bank 33 14 365 4 :=
  onePath (lift r70 13 (by decide) w340)
theorem w342 : Paths bank 32 16 381 4 :=
  onePath (lift r69 13 (by decide) w341)
theorem w343 : Paths bank 61 13 331 2 :=
  forget (insert (lift r109 12 (by decide) w267)
    (single (lift r108 12 (by decide) w265)) (by decide))
theorem w344 : Paths bank 60 15 347 2 :=
  onePath (lift r106 12 (by decide) w343)
theorem w345 : Paths bank 77 14 331 2 :=
  forget (insert (lift r122 13 (by decide) w267)
    (single (lift r121 13 (by decide) w265)) (by decide))
theorem w346 : Paths bank 76 15 347 2 :=
  onePath (lift r119 13 (by decide) w345)
theorem w347 : Paths bank 143 15 365 4 :=
  forget (insert (lift r144 14 (by decide) w346)
    (single (lift r143 14 (by decide) w344)) (by decide))
theorem w348 : Paths bank 142 15 381 4 :=
  onePath (lift r141 14 (by decide) w347)
theorem w349 : Paths bank 31 17 395 8 :=
  forget (insert (lift r67 15 (by decide) w342)
    (single (lift r68 14 (by decide) w348)) (by decide))
theorem w350 : Paths bank 30 19 411 8 :=
  onePath (lift r66 16 (by decide) w349)
theorem w351 : Paths bank 61 5 131 1 :=
  onePath (lift r107 4 (by decide) w272)
theorem w352 : Paths bank 60 7 147 1 :=
  onePath (lift r106 4 (by decide) w351)
theorem w353 : Paths bank 77 6 131 1 :=
  onePath (lift r120 5 (by decide) w272)
theorem w354 : Paths bank 76 7 147 1 :=
  onePath (lift r119 5 (by decide) w353)
theorem w355 : Paths bank 143 7 165 2 :=
  forget (insert (lift r144 6 (by decide) w354)
    (single (lift r143 6 (by decide) w352)) (by decide))
theorem w356 : Paths bank 142 7 181 2 :=
  onePath (lift r141 6 (by decide) w355)
theorem w357 : Paths bank 31 9 195 2 :=
  onePath (lift r68 6 (by decide) w356)
theorem w358 : Paths bank 909 12 209 2 :=
  onePath (lift r189 8 (by decide) w357)
theorem w359 : Paths bank 908 12 223 2 :=
  onePath (lift r188 11 (by decide) w358)
theorem w360 : Paths bank 907 11 242 2 :=
  onePath (lift r187 10 (by decide) w359)
theorem w361 : Paths bank 523 12 264 2 :=
  onePath (lift r186 10 (by decide) w360)
theorem w362 : Paths bank 522 14 284 2 :=
  onePath (lift r173 11 (by decide) w361)
theorem w363 : Paths bank 521 14 308 2 :=
  onePath (lift r172 13 (by decide) w362)
theorem w364 : Paths bank 520 15 334 2 :=
  onePath (lift r171 13 (by decide) w363)
theorem w365 : Paths bank 519 16 356 2 :=
  onePath (lift r170 14 (by decide) w364)
theorem w366 : Paths bank 518 18 377 2 :=
  onePath (lift r169 15 (by decide) w365)
theorem w367 : Paths bank 61 17 395 8 :=
  forget (insert (lift r109 16 (by decide) w288)
    (insert (lift r107 16 (by decide) w271)
    (insert (lift r108 16 (by decide) w286)
    (single (lift r162 16 (by decide) w366)) (by decide)) (by decide)) (by decide))
theorem w368 : Paths bank 60 19 411 8 :=
  onePath (lift r106 16 (by decide) w367)
theorem w369 : Paths bank 77 18 395 8 :=
  forget (insert (lift r122 17 (by decide) w288)
    (insert (lift r120 17 (by decide) w271)
    (insert (lift r121 17 (by decide) w286)
    (single (lift r164 17 (by decide) w366)) (by decide)) (by decide)) (by decide))
theorem w370 : Paths bank 76 19 411 8 :=
  onePath (lift r119 17 (by decide) w369)
theorem w371 : Paths bank 386 19 428 24 :=
  forget (insert (lift r154 18 (by decide) w370)
    (insert (lift r152 18 (by decide) w350)
    (single (lift r153 18 (by decide) w368)) (by decide)) (by decide))
theorem w372 : Paths bank 385 19 442 24 :=
  onePath (lift r151 17 (by decide) w371)
theorem w373 : Paths bank 18 21 452 32 :=
  forget (insert (lift r52 18 (by decide) w338)
    (single (lift r53 17 (by decide) w372)) (by decide))
theorem w374 : Paths bank 239 20 466 32 :=
  onePath (lift r145 19 (by decide) w373)
theorem w375 : Paths bank 37 20 481 32 :=
  onePath (lift r81 19 (by decide) w374)
theorem w376 : Paths bank 36 18 497 32 :=
  onePath (lift r76 17 (by decide) w375)
theorem w377 : Paths bank 143 15 429 64 :=
  forget (insert (lift r144 14 (by decide) w213)
    (insert (lift r142 14 (by decide) w209)
    (single (lift r143 14 (by decide) w211)) (by decide)) (by decide))
theorem w378 : Paths bank 142 15 445 64 :=
  onePath (lift r141 14 (by decide) w377)
theorem w379 : Paths bank 83 17 460 64 :=
  onePath (lift r127 14 (by decide) w378)
theorem w380 : Paths bank 82 20 474 64 :=
  onePath (lift r125 16 (by decide) w379)
theorem w381 : Paths bank 81 20 484 64 :=
  onePath (lift r124 18 (by decide) w380)
theorem w382 : Paths bank 80 18 498 64 :=
  onePath (lift r123 17 (by decide) w381)
theorem w383 : Paths bank 6 19 513 96 :=
  forget (insert (lift r23 17 (by decide) w382)
    (single (lift r21 17 (by decide) w376)) (by decide))
theorem w384 : Paths bank 38 18 529 96 :=
  onePath (lift r82 17 (by decide) w383)
theorem w385 : Paths bank 61 11 395 32 :=
  forget (insert (lift r109 10 (by decide) w306)
    (single (lift r108 10 (by decide) w304)) (by decide))
theorem w386 : Paths bank 60 13 411 32 :=
  onePath (lift r106 10 (by decide) w385)
theorem w387 : Paths bank 77 12 395 32 :=
  forget (insert (lift r122 11 (by decide) w306)
    (single (lift r121 11 (by decide) w304)) (by decide))
theorem w388 : Paths bank 76 13 411 32 :=
  onePath (lift r119 11 (by decide) w387)
theorem w389 : Paths bank 143 13 429 64 :=
  forget (insert (lift r144 12 (by decide) w388)
    (single (lift r143 12 (by decide) w386)) (by decide))
theorem w390 : Paths bank 142 13 445 64 :=
  onePath (lift r141 12 (by decide) w389)
theorem w391 : Paths bank 31 15 459 64 :=
  onePath (lift r68 12 (by decide) w390)
theorem w392 : Paths bank 30 17 475 64 :=
  onePath (lift r66 14 (by decide) w391)
theorem w393 : Paths bank 61 15 459 160 :=
  forget (insert (lift r109 14 (by decide) w314)
    (insert (lift r107 14 (by decide) w310)
    (single (lift r108 14 (by decide) w312)) (by decide)) (by decide))
theorem w394 : Paths bank 60 17 475 160 :=
  onePath (lift r106 14 (by decide) w393)
theorem w395 : Paths bank 77 16 459 160 :=
  forget (insert (lift r122 15 (by decide) w314)
    (insert (lift r120 15 (by decide) w310)
    (single (lift r121 15 (by decide) w312)) (by decide)) (by decide))
theorem w396 : Paths bank 76 17 475 160 :=
  onePath (lift r119 15 (by decide) w395)
theorem w397 : Paths bank 386 17 492 384 :=
  forget (insert (lift r154 16 (by decide) w396)
    (insert (lift r152 16 (by decide) w392)
    (single (lift r153 16 (by decide) w394)) (by decide)) (by decide))
theorem w398 : Paths bank 385 17 506 384 :=
  onePath (lift r151 15 (by decide) w397)
theorem w399 : Paths bank 18 19 516 384 :=
  onePath (lift r53 15 (by decide) w398)
theorem w400 : Paths bank 239 18 530 384 :=
  onePath (lift r145 17 (by decide) w399)
theorem w401 : Paths bank 37 18 545 480 :=
  forget (insert (lift r81 17 (by decide) w400)
    (single (lift r77 17 (by decide) w384)) (by decide))
theorem w402 : Paths bank 36 16 561 480 :=
  onePath (lift r76 15 (by decide) w401)
theorem w403 : Paths bank 6 17 577 480 :=
  onePath (lift r21 15 (by decide) w402)
theorem w404 : Paths bank 38 16 593 480 :=
  onePath (lift r82 15 (by decide) w403)
theorem w405 : Paths bank 37 16 609 480 :=
  onePath (lift r77 15 (by decide) w404)
theorem w406 : Paths bank 36 14 625 480 :=
  onePath (lift r76 13 (by decide) w405)
theorem w407 : Paths bank 6 15 641 480 :=
  onePath (lift r21 13 (by decide) w406)
theorem w408 : Paths bank 38 14 657 480 :=
  onePath (lift r82 13 (by decide) w407)
theorem w409 : Paths bank 37 14 673 480 :=
  onePath (lift r77 13 (by decide) w408)
theorem w410 : Paths bank 36 12 689 480 :=
  onePath (lift r76 11 (by decide) w409)
theorem w411 : Paths bank 6 13 705 480 :=
  onePath (lift r21 11 (by decide) w410)
theorem w412 : Paths bank 5 13 721 480 :=
  onePath (lift r17 12 (by decide) w411)
theorem w413 : Paths bank 33 17 397 2 :=
  onePath (lift r70 16 (by decide) w239)
theorem w414 : Paths bank 32 19 413 2 :=
  onePath (lift r69 16 (by decide) w413)
theorem w415 : Paths bank 143 18 397 6 :=
  forget (insert (lift r144 17 (by decide) w288)
    (insert (lift r142 17 (by decide) w271)
    (single (lift r143 17 (by decide) w286)) (by decide)) (by decide))
theorem w416 : Paths bank 142 18 413 6 :=
  onePath (lift r141 17 (by decide) w415)
theorem w417 : Paths bank 83 20 428 8 :=
  forget (insert (lift r126 18 (by decide) w414)
    (single (lift r127 17 (by decide) w416)) (by decide))
theorem w418 : Paths bank 82 23 442 8 :=
  onePath (lift r125 19 (by decide) w417)
theorem w419 : Paths bank 81 23 452 8 :=
  onePath (lift r124 21 (by decide) w418)
theorem w420 : Paths bank 80 21 466 8 :=
  onePath (lift r123 20 (by decide) w419)
theorem w421 : Paths bank 6 22 481 8 :=
  onePath (lift r23 20 (by decide) w420)
theorem w422 : Paths bank 38 21 497 8 :=
  onePath (lift r82 20 (by decide) w421)
theorem w423 : Paths bank 69 16 429 24 :=
  onePath (lift r111 13 (by decide) w296)
theorem w424 : Paths bank 9 19 445 24 :=
  onePath (lift r31 15 (by decide) w423)
theorem w425 : Paths bank 20 19 460 24 :=
  onePath (lift r55 18 (by decide) w424)
theorem w426 : Paths bank 19 21 474 24 :=
  onePath (lift r54 18 (by decide) w425)
theorem w427 : Paths bank 69 12 365 8 :=
  onePath (lift r111 9 (by decide) w68)
theorem w428 : Paths bank 9 15 381 8 :=
  onePath (lift r31 11 (by decide) w427)
theorem w429 : Paths bank 33 15 397 8 :=
  onePath (lift r70 14 (by decide) w428)
theorem w430 : Paths bank 32 17 413 8 :=
  onePath (lift r69 14 (by decide) w429)
theorem w431 : Paths bank 31 14 363 2 :=
  onePath (lift r68 11 (by decide) w154)
theorem w432 : Paths bank 30 16 379 2 :=
  onePath (lift r66 13 (by decide) w431)
theorem w433 : Paths bank 61 14 363 4 :=
  forget (insert (lift r109 13 (by decide) w346)
    (single (lift r108 13 (by decide) w344)) (by decide))
theorem w434 : Paths bank 60 16 379 4 :=
  onePath (lift r106 13 (by decide) w433)
theorem w435 : Paths bank 77 15 363 4 :=
  forget (insert (lift r122 14 (by decide) w346)
    (single (lift r121 14 (by decide) w344)) (by decide))
theorem w436 : Paths bank 76 16 379 4 :=
  onePath (lift r119 14 (by decide) w435)
theorem w437 : Paths bank 143 16 397 10 :=
  forget (insert (lift r144 15 (by decide) w436)
    (insert (lift r142 15 (by decide) w432)
    (single (lift r143 15 (by decide) w434)) (by decide)) (by decide))
theorem w438 : Paths bank 142 16 413 10 :=
  onePath (lift r141 15 (by decide) w437)
theorem w439 : Paths bank 31 18 427 18 :=
  forget (insert (lift r67 16 (by decide) w430)
    (single (lift r68 15 (by decide) w438)) (by decide))
theorem w440 : Paths bank 30 20 443 18 :=
  onePath (lift r66 17 (by decide) w439)
theorem w441 : Paths bank 61 6 163 2 :=
  forget (insert (lift r109 5 (by decide) w354)
    (single (lift r108 5 (by decide) w352)) (by decide))
theorem w442 : Paths bank 60 8 179 2 :=
  onePath (lift r106 5 (by decide) w441)
theorem w443 : Paths bank 77 7 163 2 :=
  forget (insert (lift r122 6 (by decide) w354)
    (single (lift r121 6 (by decide) w352)) (by decide))
theorem w444 : Paths bank 76 8 179 2 :=
  onePath (lift r119 6 (by decide) w443)
theorem w445 : Paths bank 143 8 197 4 :=
  forget (insert (lift r144 7 (by decide) w444)
    (single (lift r143 7 (by decide) w442)) (by decide))
theorem w446 : Paths bank 142 8 213 4 :=
  onePath (lift r141 7 (by decide) w445)
theorem w447 : Paths bank 31 10 227 4 :=
  onePath (lift r68 7 (by decide) w446)
theorem w448 : Paths bank 909 13 241 4 :=
  onePath (lift r189 9 (by decide) w447)
theorem w449 : Paths bank 908 13 255 4 :=
  onePath (lift r188 12 (by decide) w448)
theorem w450 : Paths bank 907 12 274 4 :=
  onePath (lift r187 11 (by decide) w449)
theorem w451 : Paths bank 523 13 296 4 :=
  onePath (lift r186 11 (by decide) w450)
theorem w452 : Paths bank 522 15 316 4 :=
  onePath (lift r173 12 (by decide) w451)
theorem w453 : Paths bank 521 15 340 4 :=
  onePath (lift r172 14 (by decide) w452)
theorem w454 : Paths bank 520 16 366 4 :=
  onePath (lift r171 14 (by decide) w453)
theorem w455 : Paths bank 519 17 388 4 :=
  onePath (lift r170 15 (by decide) w454)
theorem w456 : Paths bank 518 19 409 4 :=
  onePath (lift r169 16 (by decide) w455)
theorem w457 : Paths bank 61 18 427 28 :=
  forget (insert (lift r109 17 (by decide) w370)
    (insert (lift r107 17 (by decide) w350)
    (insert (lift r108 17 (by decide) w368)
    (single (lift r162 17 (by decide) w456)) (by decide)) (by decide)) (by decide))
theorem w458 : Paths bank 60 20 443 28 :=
  onePath (lift r106 17 (by decide) w457)
theorem w459 : Paths bank 77 19 427 28 :=
  forget (insert (lift r122 18 (by decide) w370)
    (insert (lift r120 18 (by decide) w350)
    (insert (lift r121 18 (by decide) w368)
    (single (lift r164 18 (by decide) w456)) (by decide)) (by decide)) (by decide))
theorem w460 : Paths bank 76 20 443 28 :=
  onePath (lift r119 18 (by decide) w459)
theorem w461 : Paths bank 386 20 460 74 :=
  forget (insert (lift r154 19 (by decide) w460)
    (insert (lift r152 19 (by decide) w440)
    (single (lift r153 19 (by decide) w458)) (by decide)) (by decide))
theorem w462 : Paths bank 385 20 474 74 :=
  onePath (lift r151 18 (by decide) w461)
theorem w463 : Paths bank 18 22 484 98 :=
  forget (insert (lift r52 19 (by decide) w426)
    (single (lift r53 18 (by decide) w462)) (by decide))
theorem w464 : Paths bank 239 21 498 98 :=
  onePath (lift r145 20 (by decide) w463)
theorem w465 : Paths bank 37 21 513 106 :=
  forget (insert (lift r81 20 (by decide) w464)
    (single (lift r77 20 (by decide) w422)) (by decide))
theorem w466 : Paths bank 36 19 529 106 :=
  onePath (lift r76 18 (by decide) w465)
theorem w467 : Paths bank 143 16 461 160 :=
  forget (insert (lift r144 15 (by decide) w314)
    (insert (lift r142 15 (by decide) w310)
    (single (lift r143 15 (by decide) w312)) (by decide)) (by decide))
theorem w468 : Paths bank 142 16 477 160 :=
  onePath (lift r141 15 (by decide) w467)
theorem w469 : Paths bank 83 18 492 160 :=
  onePath (lift r127 15 (by decide) w468)
theorem w470 : Paths bank 82 21 506 160 :=
  onePath (lift r125 17 (by decide) w469)
theorem w471 : Paths bank 81 21 516 160 :=
  onePath (lift r124 19 (by decide) w470)
theorem w472 : Paths bank 80 19 530 160 :=
  onePath (lift r123 18 (by decide) w471)
theorem w473 : Paths bank 6 20 545 266 :=
  forget (insert (lift r23 18 (by decide) w472)
    (single (lift r21 18 (by decide) w466)) (by decide))
theorem w474 : Paths bank 38 19 561 266 :=
  onePath (lift r82 18 (by decide) w473)
theorem w475 : Paths bank 61 12 427 64 :=
  forget (insert (lift r109 11 (by decide) w388)
    (single (lift r108 11 (by decide) w386)) (by decide))
theorem w476 : Paths bank 60 14 443 64 :=
  onePath (lift r106 11 (by decide) w475)
theorem w477 : Paths bank 77 13 427 64 :=
  forget (insert (lift r122 12 (by decide) w388)
    (single (lift r121 12 (by decide) w386)) (by decide))
theorem w478 : Paths bank 76 14 443 64 :=
  onePath (lift r119 12 (by decide) w477)
theorem w479 : Paths bank 143 14 461 128 :=
  forget (insert (lift r144 13 (by decide) w478)
    (single (lift r143 13 (by decide) w476)) (by decide))
theorem w480 : Paths bank 142 14 477 128 :=
  onePath (lift r141 13 (by decide) w479)
theorem w481 : Paths bank 31 16 491 128 :=
  onePath (lift r68 13 (by decide) w480)
theorem w482 : Paths bank 30 18 507 128 :=
  onePath (lift r66 15 (by decide) w481)
theorem w483 : Paths bank 61 16 491 384 :=
  forget (insert (lift r109 15 (by decide) w396)
    (insert (lift r107 15 (by decide) w392)
    (single (lift r108 15 (by decide) w394)) (by decide)) (by decide))
theorem w484 : Paths bank 60 18 507 384 :=
  onePath (lift r106 15 (by decide) w483)
theorem w485 : Paths bank 77 17 491 384 :=
  forget (insert (lift r122 16 (by decide) w396)
    (insert (lift r120 16 (by decide) w392)
    (single (lift r121 16 (by decide) w394)) (by decide)) (by decide))
theorem w486 : Paths bank 76 18 507 384 :=
  onePath (lift r119 16 (by decide) w485)
theorem w487 : Paths bank 386 18 524 896 :=
  forget (insert (lift r154 17 (by decide) w486)
    (insert (lift r152 17 (by decide) w482)
    (single (lift r153 17 (by decide) w484)) (by decide)) (by decide))
theorem w488 : Paths bank 385 18 538 896 :=
  onePath (lift r151 16 (by decide) w487)
theorem w489 : Paths bank 18 20 548 896 :=
  onePath (lift r53 16 (by decide) w488)
theorem w490 : Paths bank 239 19 562 896 :=
  onePath (lift r145 18 (by decide) w489)
theorem w491 : Paths bank 37 19 577 1162 :=
  forget (insert (lift r81 18 (by decide) w490)
    (single (lift r77 18 (by decide) w474)) (by decide))
theorem w492 : Paths bank 36 17 593 1162 :=
  onePath (lift r76 16 (by decide) w491)
theorem w493 : Paths bank 6 18 609 1162 :=
  onePath (lift r21 16 (by decide) w492)
theorem w494 : Paths bank 38 17 625 1162 :=
  onePath (lift r82 16 (by decide) w493)
theorem w495 : Paths bank 37 17 641 1162 :=
  onePath (lift r77 16 (by decide) w494)
theorem w496 : Paths bank 36 15 657 1162 :=
  onePath (lift r76 14 (by decide) w495)
theorem w497 : Paths bank 6 16 673 1162 :=
  onePath (lift r21 14 (by decide) w496)
theorem w498 : Paths bank 5 16 689 1162 :=
  onePath (lift r17 15 (by decide) w497)
theorem w499 : Paths bank 33 18 429 8 :=
  onePath (lift r70 17 (by decide) w336)
theorem w500 : Paths bank 32 20 445 8 :=
  onePath (lift r69 17 (by decide) w499)
theorem w501 : Paths bank 143 19 429 24 :=
  forget (insert (lift r144 18 (by decide) w370)
    (insert (lift r142 18 (by decide) w350)
    (single (lift r143 18 (by decide) w368)) (by decide)) (by decide))
theorem w502 : Paths bank 142 19 445 24 :=
  onePath (lift r141 18 (by decide) w501)
theorem w503 : Paths bank 83 21 460 32 :=
  forget (insert (lift r126 19 (by decide) w500)
    (single (lift r127 18 (by decide) w502)) (by decide))
theorem w504 : Paths bank 82 24 474 32 :=
  onePath (lift r125 20 (by decide) w503)
theorem w505 : Paths bank 81 24 484 32 :=
  onePath (lift r124 22 (by decide) w504)
theorem w506 : Paths bank 80 22 498 32 :=
  onePath (lift r123 21 (by decide) w505)
theorem w507 : Paths bank 6 23 513 32 :=
  onePath (lift r23 21 (by decide) w506)
theorem w508 : Paths bank 38 22 529 32 :=
  onePath (lift r82 21 (by decide) w507)
theorem w509 : Paths bank 69 17 461 64 :=
  onePath (lift r111 14 (by decide) w378)
theorem w510 : Paths bank 9 20 477 64 :=
  onePath (lift r31 16 (by decide) w509)
theorem w511 : Paths bank 20 20 492 64 :=
  onePath (lift r55 19 (by decide) w510)
theorem w512 : Paths bank 19 22 506 64 :=
  onePath (lift r54 19 (by decide) w511)
theorem w513 : Paths bank 69 13 397 16 :=
  onePath (lift r111 10 (by decide) w207)
theorem w514 : Paths bank 9 16 413 16 :=
  onePath (lift r31 12 (by decide) w513)
theorem w515 : Paths bank 33 16 429 16 :=
  onePath (lift r70 15 (by decide) w514)
theorem w516 : Paths bank 32 18 445 16 :=
  onePath (lift r69 15 (by decide) w515)
theorem w517 : Paths bank 31 15 395 8 :=
  onePath (lift r68 12 (by decide) w195)
theorem w518 : Paths bank 30 17 411 8 :=
  onePath (lift r66 14 (by decide) w517)
theorem w519 : Paths bank 61 15 395 10 :=
  forget (insert (lift r109 14 (by decide) w436)
    (insert (lift r107 14 (by decide) w432)
    (single (lift r108 14 (by decide) w434)) (by decide)) (by decide))
theorem w520 : Paths bank 60 17 411 10 :=
  onePath (lift r106 14 (by decide) w519)
theorem w521 : Paths bank 77 16 395 10 :=
  forget (insert (lift r122 15 (by decide) w436)
    (insert (lift r120 15 (by decide) w432)
    (single (lift r121 15 (by decide) w434)) (by decide)) (by decide))
theorem w522 : Paths bank 76 17 411 10 :=
  onePath (lift r119 15 (by decide) w521)
theorem w523 : Paths bank 143 17 429 28 :=
  forget (insert (lift r144 16 (by decide) w522)
    (insert (lift r142 16 (by decide) w518)
    (single (lift r143 16 (by decide) w520)) (by decide)) (by decide))
theorem w524 : Paths bank 142 17 445 28 :=
  onePath (lift r141 16 (by decide) w523)
theorem w525 : Paths bank 31 19 459 44 :=
  forget (insert (lift r67 17 (by decide) w516)
    (single (lift r68 16 (by decide) w524)) (by decide))
theorem w526 : Paths bank 30 21 475 44 :=
  onePath (lift r66 18 (by decide) w525)
theorem w527 : Paths bank 61 7 195 4 :=
  forget (insert (lift r109 6 (by decide) w444)
    (single (lift r108 6 (by decide) w442)) (by decide))
theorem w528 : Paths bank 60 9 211 4 :=
  onePath (lift r106 6 (by decide) w527)
theorem w529 : Paths bank 77 8 195 4 :=
  forget (insert (lift r122 7 (by decide) w444)
    (single (lift r121 7 (by decide) w442)) (by decide))
theorem w530 : Paths bank 76 9 211 4 :=
  onePath (lift r119 7 (by decide) w529)
theorem w531 : Paths bank 143 9 229 8 :=
  forget (insert (lift r144 8 (by decide) w530)
    (single (lift r143 8 (by decide) w528)) (by decide))
theorem w532 : Paths bank 142 9 245 8 :=
  onePath (lift r141 8 (by decide) w531)
theorem w533 : Paths bank 31 11 259 8 :=
  onePath (lift r68 8 (by decide) w532)
theorem w534 : Paths bank 909 14 273 8 :=
  onePath (lift r189 10 (by decide) w533)
theorem w535 : Paths bank 908 14 287 8 :=
  onePath (lift r188 13 (by decide) w534)
theorem w536 : Paths bank 907 13 306 8 :=
  onePath (lift r187 12 (by decide) w535)
theorem w537 : Paths bank 523 14 328 8 :=
  onePath (lift r186 12 (by decide) w536)
theorem w538 : Paths bank 522 16 348 8 :=
  onePath (lift r173 13 (by decide) w537)
theorem w539 : Paths bank 521 16 372 8 :=
  onePath (lift r172 15 (by decide) w538)
theorem w540 : Paths bank 520 17 398 8 :=
  onePath (lift r171 15 (by decide) w539)
theorem w541 : Paths bank 519 18 420 8 :=
  onePath (lift r170 16 (by decide) w540)
theorem w542 : Paths bank 518 20 441 8 :=
  onePath (lift r169 17 (by decide) w541)
theorem w543 : Paths bank 61 19 459 82 :=
  forget (insert (lift r109 18 (by decide) w460)
    (insert (lift r107 18 (by decide) w440)
    (insert (lift r108 18 (by decide) w458)
    (single (lift r162 18 (by decide) w542)) (by decide)) (by decide)) (by decide))
theorem w544 : Paths bank 60 21 475 82 :=
  onePath (lift r106 18 (by decide) w543)
theorem w545 : Paths bank 77 20 459 82 :=
  forget (insert (lift r122 19 (by decide) w460)
    (insert (lift r120 19 (by decide) w440)
    (insert (lift r121 19 (by decide) w458)
    (single (lift r164 19 (by decide) w542)) (by decide)) (by decide)) (by decide))
theorem w546 : Paths bank 76 21 475 82 :=
  onePath (lift r119 19 (by decide) w545)
theorem w547 : Paths bank 386 21 492 208 :=
  forget (insert (lift r154 20 (by decide) w546)
    (insert (lift r152 20 (by decide) w526)
    (single (lift r153 20 (by decide) w544)) (by decide)) (by decide))
theorem w548 : Paths bank 385 21 506 208 :=
  onePath (lift r151 19 (by decide) w547)
theorem w549 : Paths bank 18 23 516 272 :=
  forget (insert (lift r52 20 (by decide) w512)
    (single (lift r53 19 (by decide) w548)) (by decide))
theorem w550 : Paths bank 239 22 530 272 :=
  onePath (lift r145 21 (by decide) w549)
theorem w551 : Paths bank 37 22 545 304 :=
  forget (insert (lift r81 21 (by decide) w550)
    (single (lift r77 21 (by decide) w508)) (by decide))
theorem w552 : Paths bank 36 20 561 304 :=
  onePath (lift r76 19 (by decide) w551)
theorem w553 : Paths bank 143 17 493 384 :=
  forget (insert (lift r144 16 (by decide) w396)
    (insert (lift r142 16 (by decide) w392)
    (single (lift r143 16 (by decide) w394)) (by decide)) (by decide))
theorem w554 : Paths bank 142 17 509 384 :=
  onePath (lift r141 16 (by decide) w553)
theorem w555 : Paths bank 83 19 524 384 :=
  onePath (lift r127 16 (by decide) w554)
theorem w556 : Paths bank 82 22 538 384 :=
  onePath (lift r125 18 (by decide) w555)
theorem w557 : Paths bank 81 22 548 384 :=
  onePath (lift r124 20 (by decide) w556)
theorem w558 : Paths bank 80 20 562 384 :=
  onePath (lift r123 19 (by decide) w557)
theorem w559 : Paths bank 6 21 577 688 :=
  forget (insert (lift r23 19 (by decide) w558)
    (single (lift r21 19 (by decide) w552)) (by decide))
theorem w560 : Paths bank 38 20 593 688 :=
  onePath (lift r82 19 (by decide) w559)
theorem w561 : Paths bank 61 13 459 128 :=
  forget (insert (lift r109 12 (by decide) w478)
    (single (lift r108 12 (by decide) w476)) (by decide))
theorem w562 : Paths bank 60 15 475 128 :=
  onePath (lift r106 12 (by decide) w561)
theorem w563 : Paths bank 77 14 459 128 :=
  forget (insert (lift r122 13 (by decide) w478)
    (single (lift r121 13 (by decide) w476)) (by decide))
theorem w564 : Paths bank 76 15 475 128 :=
  onePath (lift r119 13 (by decide) w563)
theorem w565 : Paths bank 143 15 493 256 :=
  forget (insert (lift r144 14 (by decide) w564)
    (single (lift r143 14 (by decide) w562)) (by decide))
theorem w566 : Paths bank 142 15 509 256 :=
  onePath (lift r141 14 (by decide) w565)
theorem w567 : Paths bank 31 17 523 256 :=
  onePath (lift r68 14 (by decide) w566)
theorem w568 : Paths bank 30 19 539 256 :=
  onePath (lift r66 16 (by decide) w567)
theorem w569 : Paths bank 61 17 523 896 :=
  forget (insert (lift r109 16 (by decide) w486)
    (insert (lift r107 16 (by decide) w482)
    (single (lift r108 16 (by decide) w484)) (by decide)) (by decide))
theorem w570 : Paths bank 60 19 539 896 :=
  onePath (lift r106 16 (by decide) w569)
theorem w571 : Paths bank 77 18 523 896 :=
  forget (insert (lift r122 17 (by decide) w486)
    (insert (lift r120 17 (by decide) w482)
    (single (lift r121 17 (by decide) w484)) (by decide)) (by decide))
theorem w572 : Paths bank 76 19 539 896 :=
  onePath (lift r119 17 (by decide) w571)
theorem w573 : Paths bank 386 19 556 2048 :=
  forget (insert (lift r154 18 (by decide) w572)
    (insert (lift r152 18 (by decide) w568)
    (single (lift r153 18 (by decide) w570)) (by decide)) (by decide))
theorem w574 : Paths bank 385 19 570 2048 :=
  onePath (lift r151 17 (by decide) w573)
theorem w575 : Paths bank 18 21 580 2048 :=
  onePath (lift r53 17 (by decide) w574)
theorem w576 : Paths bank 239 20 594 2048 :=
  onePath (lift r145 19 (by decide) w575)
theorem w577 : Paths bank 37 20 609 2736 :=
  forget (insert (lift r81 19 (by decide) w576)
    (single (lift r77 19 (by decide) w560)) (by decide))
theorem w578 : Paths bank 36 18 625 2736 :=
  onePath (lift r76 17 (by decide) w577)
theorem w579 : Paths bank 6 19 641 2736 :=
  onePath (lift r21 17 (by decide) w578)
theorem w580 : Paths bank 5 19 657 2736 :=
  onePath (lift r17 18 (by decide) w579)
theorem w581 : Paths bank 69 20 429 8 :=
  forget (insert (lift r110 18 (by decide) w414)
    (single (lift r111 17 (by decide) w416)) (by decide))
theorem w582 : Paths bank 9 23 445 8 :=
  onePath (lift r31 19 (by decide) w581)
theorem w583 : Paths bank 20 23 460 8 :=
  onePath (lift r55 22 (by decide) w582)
theorem w584 : Paths bank 19 25 474 8 :=
  onePath (lift r54 22 (by decide) w583)
theorem w585 : Paths bank 69 16 365 4 :=
  forget (insert (lift r110 14 (by decide) w245)
    (single (lift r111 13 (by decide) w269)) (by decide))
theorem w586 : Paths bank 9 19 381 4 :=
  onePath (lift r31 15 (by decide) w585)
theorem w587 : Paths bank 33 19 397 4 :=
  onePath (lift r70 18 (by decide) w586)
theorem w588 : Paths bank 32 21 413 4 :=
  onePath (lift r69 18 (by decide) w587)
theorem w589 : Paths bank 69 4 101 1 :=
  onePath (lift r110 2 (by decide) w253)
theorem w590 : Paths bank 9 7 117 1 :=
  onePath (lift r31 3 (by decide) w589)
theorem w591 : Paths bank 33 7 133 1 :=
  onePath (lift r70 6 (by decide) w590)
theorem w592 : Paths bank 32 9 149 1 :=
  onePath (lift r69 6 (by decide) w591)
theorem w593 : Paths bank 31 10 163 1 :=
  onePath (lift r67 8 (by decide) w592)
theorem w594 : Paths bank 909 13 177 1 :=
  onePath (lift r189 9 (by decide) w593)
theorem w595 : Paths bank 908 13 191 1 :=
  onePath (lift r188 12 (by decide) w594)
theorem w596 : Paths bank 907 12 210 1 :=
  onePath (lift r187 11 (by decide) w595)
theorem w597 : Paths bank 523 13 232 1 :=
  onePath (lift r186 11 (by decide) w596)
theorem w598 : Paths bank 522 15 252 1 :=
  onePath (lift r173 12 (by decide) w597)
theorem w599 : Paths bank 521 15 276 1 :=
  onePath (lift r172 14 (by decide) w598)
theorem w600 : Paths bank 520 16 302 1 :=
  onePath (lift r171 14 (by decide) w599)
theorem w601 : Paths bank 519 17 324 1 :=
  onePath (lift r170 15 (by decide) w600)
theorem w602 : Paths bank 518 19 345 1 :=
  onePath (lift r169 16 (by decide) w601)
theorem w603 : Paths bank 61 18 363 1 :=
  onePath (lift r162 17 (by decide) w602)
theorem w604 : Paths bank 60 20 379 1 :=
  onePath (lift r106 17 (by decide) w603)
theorem w605 : Paths bank 77 19 363 1 :=
  onePath (lift r164 18 (by decide) w602)
theorem w606 : Paths bank 76 20 379 1 :=
  onePath (lift r119 18 (by decide) w605)
theorem w607 : Paths bank 143 20 397 2 :=
  forget (insert (lift r144 19 (by decide) w606)
    (single (lift r143 19 (by decide) w604)) (by decide))
theorem w608 : Paths bank 142 20 413 2 :=
  onePath (lift r141 19 (by decide) w607)
theorem w609 : Paths bank 31 22 427 6 :=
  forget (insert (lift r67 20 (by decide) w588)
    (single (lift r68 19 (by decide) w608)) (by decide))
theorem w610 : Paths bank 30 24 443 6 :=
  onePath (lift r66 21 (by decide) w609)
theorem w611 : Paths bank 69 8 165 1 :=
  onePath (lift r111 5 (by decide) w274)
theorem w612 : Paths bank 9 11 181 1 :=
  onePath (lift r31 7 (by decide) w611)
theorem w613 : Paths bank 33 11 197 1 :=
  onePath (lift r70 10 (by decide) w612)
theorem w614 : Paths bank 32 13 213 1 :=
  onePath (lift r69 10 (by decide) w613)
theorem w615 : Paths bank 30 12 179 1 :=
  onePath (lift r66 9 (by decide) w593)
theorem w616 : Paths bank 143 12 197 1 :=
  onePath (lift r142 11 (by decide) w615)
theorem w617 : Paths bank 142 12 213 1 :=
  onePath (lift r141 11 (by decide) w616)
theorem w618 : Paths bank 31 14 227 2 :=
  forget (insert (lift r67 12 (by decide) w614)
    (single (lift r68 11 (by decide) w617)) (by decide))
theorem w619 : Paths bank 909 17 241 2 :=
  onePath (lift r189 13 (by decide) w618)
theorem w620 : Paths bank 908 17 255 2 :=
  onePath (lift r188 16 (by decide) w619)
theorem w621 : Paths bank 907 16 274 2 :=
  onePath (lift r187 15 (by decide) w620)
theorem w622 : Paths bank 523 17 296 2 :=
  onePath (lift r186 15 (by decide) w621)
theorem w623 : Paths bank 522 19 316 2 :=
  onePath (lift r173 16 (by decide) w622)
theorem w624 : Paths bank 521 19 340 2 :=
  onePath (lift r172 18 (by decide) w623)
theorem w625 : Paths bank 520 20 366 2 :=
  onePath (lift r171 18 (by decide) w624)
theorem w626 : Paths bank 519 21 388 2 :=
  onePath (lift r170 19 (by decide) w625)
theorem w627 : Paths bank 518 23 409 2 :=
  onePath (lift r169 20 (by decide) w626)
theorem w628 : Paths bank 61 22 427 2 :=
  onePath (lift r162 21 (by decide) w627)
theorem w629 : Paths bank 60 24 443 2 :=
  onePath (lift r106 21 (by decide) w628)
theorem w630 : Paths bank 77 23 427 2 :=
  onePath (lift r164 22 (by decide) w627)
theorem w631 : Paths bank 76 24 443 2 :=
  onePath (lift r119 22 (by decide) w630)
theorem w632 : Paths bank 386 24 460 10 :=
  forget (insert (lift r154 23 (by decide) w631)
    (insert (lift r152 23 (by decide) w610)
    (single (lift r153 23 (by decide) w629)) (by decide)) (by decide))
theorem w633 : Paths bank 385 24 474 10 :=
  onePath (lift r151 22 (by decide) w632)
theorem w634 : Paths bank 18 26 484 18 :=
  forget (insert (lift r52 23 (by decide) w584)
    (single (lift r53 22 (by decide) w633)) (by decide))
theorem w635 : Paths bank 239 25 498 18 :=
  onePath (lift r145 24 (by decide) w634)
theorem w636 : Paths bank 37 25 513 18 :=
  onePath (lift r81 24 (by decide) w635)
theorem w637 : Paths bank 36 23 529 18 :=
  onePath (lift r76 22 (by decide) w636)
theorem w638 : Paths bank 33 19 461 24 :=
  onePath (lift r70 18 (by decide) w424)
theorem w639 : Paths bank 32 21 477 24 :=
  onePath (lift r69 18 (by decide) w638)
theorem w640 : Paths bank 143 20 461 74 :=
  forget (insert (lift r144 19 (by decide) w460)
    (insert (lift r142 19 (by decide) w440)
    (single (lift r143 19 (by decide) w458)) (by decide)) (by decide))
theorem w641 : Paths bank 142 20 477 74 :=
  onePath (lift r141 19 (by decide) w640)
theorem w642 : Paths bank 83 22 492 98 :=
  forget (insert (lift r126 20 (by decide) w639)
    (single (lift r127 19 (by decide) w641)) (by decide))
theorem w643 : Paths bank 82 25 506 98 :=
  onePath (lift r125 21 (by decide) w642)
theorem w644 : Paths bank 81 25 516 98 :=
  onePath (lift r124 23 (by decide) w643)
theorem w645 : Paths bank 80 23 530 98 :=
  onePath (lift r123 22 (by decide) w644)
theorem w646 : Paths bank 6 24 545 116 :=
  forget (insert (lift r23 22 (by decide) w645)
    (single (lift r21 22 (by decide) w637)) (by decide))
theorem w647 : Paths bank 38 23 561 116 :=
  onePath (lift r82 22 (by decide) w646)
theorem w648 : Paths bank 69 18 493 160 :=
  onePath (lift r111 15 (by decide) w468)
theorem w649 : Paths bank 9 21 509 160 :=
  onePath (lift r31 17 (by decide) w648)
theorem w650 : Paths bank 20 21 524 160 :=
  onePath (lift r55 20 (by decide) w649)
theorem w651 : Paths bank 19 23 538 160 :=
  onePath (lift r54 20 (by decide) w650)
theorem w652 : Paths bank 69 14 429 32 :=
  onePath (lift r111 11 (by decide) w308)
theorem w653 : Paths bank 9 17 445 32 :=
  onePath (lift r31 13 (by decide) w652)
theorem w654 : Paths bank 33 17 461 32 :=
  onePath (lift r70 16 (by decide) w653)
theorem w655 : Paths bank 32 19 477 32 :=
  onePath (lift r69 16 (by decide) w654)
theorem w656 : Paths bank 31 16 427 24 :=
  onePath (lift r68 13 (by decide) w296)
theorem w657 : Paths bank 30 18 443 24 :=
  onePath (lift r66 15 (by decide) w656)
theorem w658 : Paths bank 61 16 427 28 :=
  forget (insert (lift r109 15 (by decide) w522)
    (insert (lift r107 15 (by decide) w518)
    (single (lift r108 15 (by decide) w520)) (by decide)) (by decide))
theorem w659 : Paths bank 60 18 443 28 :=
  onePath (lift r106 15 (by decide) w658)
theorem w660 : Paths bank 77 17 427 28 :=
  forget (insert (lift r122 16 (by decide) w522)
    (insert (lift r120 16 (by decide) w518)
    (single (lift r121 16 (by decide) w520)) (by decide)) (by decide))
theorem w661 : Paths bank 76 18 443 28 :=
  onePath (lift r119 16 (by decide) w660)
theorem w662 : Paths bank 143 18 461 80 :=
  forget (insert (lift r144 17 (by decide) w661)
    (insert (lift r142 17 (by decide) w657)
    (single (lift r143 17 (by decide) w659)) (by decide)) (by decide))
theorem w663 : Paths bank 142 18 477 80 :=
  onePath (lift r141 17 (by decide) w662)
theorem w664 : Paths bank 31 20 491 112 :=
  forget (insert (lift r67 18 (by decide) w655)
    (single (lift r68 17 (by decide) w663)) (by decide))
theorem w665 : Paths bank 30 22 507 112 :=
  onePath (lift r66 19 (by decide) w664)
theorem w666 : Paths bank 61 8 227 8 :=
  forget (insert (lift r109 7 (by decide) w530)
    (single (lift r108 7 (by decide) w528)) (by decide))
theorem w667 : Paths bank 60 10 243 8 :=
  onePath (lift r106 7 (by decide) w666)
theorem w668 : Paths bank 77 9 227 8 :=
  forget (insert (lift r122 8 (by decide) w530)
    (single (lift r121 8 (by decide) w528)) (by decide))
theorem w669 : Paths bank 76 10 243 8 :=
  onePath (lift r119 8 (by decide) w668)
theorem w670 : Paths bank 143 10 261 16 :=
  forget (insert (lift r144 9 (by decide) w669)
    (single (lift r143 9 (by decide) w667)) (by decide))
theorem w671 : Paths bank 142 10 277 16 :=
  onePath (lift r141 9 (by decide) w670)
theorem w672 : Paths bank 31 12 291 16 :=
  onePath (lift r68 9 (by decide) w671)
theorem w673 : Paths bank 909 15 305 16 :=
  onePath (lift r189 11 (by decide) w672)
theorem w674 : Paths bank 908 15 319 16 :=
  onePath (lift r188 14 (by decide) w673)
theorem w675 : Paths bank 907 14 338 16 :=
  onePath (lift r187 13 (by decide) w674)
theorem w676 : Paths bank 523 15 360 16 :=
  onePath (lift r186 13 (by decide) w675)
theorem w677 : Paths bank 522 17 380 16 :=
  onePath (lift r173 14 (by decide) w676)
theorem w678 : Paths bank 521 17 404 16 :=
  onePath (lift r172 16 (by decide) w677)
theorem w679 : Paths bank 520 18 430 16 :=
  onePath (lift r171 16 (by decide) w678)
theorem w680 : Paths bank 519 19 452 16 :=
  onePath (lift r170 17 (by decide) w679)
theorem w681 : Paths bank 518 21 473 16 :=
  onePath (lift r169 18 (by decide) w680)
theorem w682 : Paths bank 61 20 491 224 :=
  forget (insert (lift r109 19 (by decide) w546)
    (insert (lift r107 19 (by decide) w526)
    (insert (lift r108 19 (by decide) w544)
    (single (lift r162 19 (by decide) w681)) (by decide)) (by decide)) (by decide))
theorem w683 : Paths bank 60 22 507 224 :=
  onePath (lift r106 19 (by decide) w682)
theorem w684 : Paths bank 77 21 491 224 :=
  forget (insert (lift r122 20 (by decide) w546)
    (insert (lift r120 20 (by decide) w526)
    (insert (lift r121 20 (by decide) w544)
    (single (lift r164 20 (by decide) w681)) (by decide)) (by decide)) (by decide))
theorem w685 : Paths bank 76 22 507 224 :=
  onePath (lift r119 20 (by decide) w684)
theorem w686 : Paths bank 386 22 524 560 :=
  forget (insert (lift r154 21 (by decide) w685)
    (insert (lift r152 21 (by decide) w665)
    (single (lift r153 21 (by decide) w683)) (by decide)) (by decide))
theorem w687 : Paths bank 385 22 538 560 :=
  onePath (lift r151 20 (by decide) w686)
theorem w688 : Paths bank 18 24 548 720 :=
  forget (insert (lift r52 21 (by decide) w651)
    (single (lift r53 20 (by decide) w687)) (by decide))
theorem w689 : Paths bank 239 23 562 720 :=
  onePath (lift r145 22 (by decide) w688)
theorem w690 : Paths bank 37 23 577 836 :=
  forget (insert (lift r81 22 (by decide) w689)
    (single (lift r77 22 (by decide) w647)) (by decide))
theorem w691 : Paths bank 36 21 593 836 :=
  onePath (lift r76 20 (by decide) w690)
theorem w692 : Paths bank 143 18 525 896 :=
  forget (insert (lift r144 17 (by decide) w486)
    (insert (lift r142 17 (by decide) w482)
    (single (lift r143 17 (by decide) w484)) (by decide)) (by decide))
theorem w693 : Paths bank 142 18 541 896 :=
  onePath (lift r141 17 (by decide) w692)
theorem w694 : Paths bank 83 20 556 896 :=
  onePath (lift r127 17 (by decide) w693)
theorem w695 : Paths bank 82 23 570 896 :=
  onePath (lift r125 19 (by decide) w694)
theorem w696 : Paths bank 81 23 580 896 :=
  onePath (lift r124 21 (by decide) w695)
theorem w697 : Paths bank 80 21 594 896 :=
  onePath (lift r123 20 (by decide) w696)
theorem w698 : Paths bank 6 22 609 1732 :=
  forget (insert (lift r23 20 (by decide) w697)
    (single (lift r21 20 (by decide) w691)) (by decide))
theorem w699 : Paths bank 5 22 625 1732 :=
  onePath (lift r17 21 (by decide) w698)
theorem w700 : Paths bank 69 21 461 32 :=
  forget (insert (lift r110 19 (by decide) w500)
    (single (lift r111 18 (by decide) w502)) (by decide))
theorem w701 : Paths bank 9 24 477 32 :=
  onePath (lift r31 20 (by decide) w700)
theorem w702 : Paths bank 20 24 492 32 :=
  onePath (lift r55 23 (by decide) w701)
theorem w703 : Paths bank 19 26 506 32 :=
  onePath (lift r54 23 (by decide) w702)
theorem w704 : Paths bank 69 17 397 8 :=
  forget (insert (lift r110 15 (by decide) w342)
    (single (lift r111 14 (by decide) w348)) (by decide))
theorem w705 : Paths bank 9 20 413 8 :=
  onePath (lift r31 16 (by decide) w704)
theorem w706 : Paths bank 33 20 429 8 :=
  onePath (lift r70 19 (by decide) w705)
theorem w707 : Paths bank 32 22 445 8 :=
  onePath (lift r69 19 (by decide) w706)
theorem w708 : Paths bank 61 19 395 2 :=
  forget (insert (lift r109 18 (by decide) w606)
    (single (lift r108 18 (by decide) w604)) (by decide))
theorem w709 : Paths bank 60 21 411 2 :=
  onePath (lift r106 18 (by decide) w708)
theorem w710 : Paths bank 77 20 395 2 :=
  forget (insert (lift r122 19 (by decide) w606)
    (single (lift r121 19 (by decide) w604)) (by decide))
theorem w711 : Paths bank 76 21 411 2 :=
  onePath (lift r119 19 (by decide) w710)
theorem w712 : Paths bank 143 21 429 4 :=
  forget (insert (lift r144 20 (by decide) w711)
    (single (lift r143 20 (by decide) w709)) (by decide))
theorem w713 : Paths bank 142 21 445 4 :=
  onePath (lift r141 20 (by decide) w712)
theorem w714 : Paths bank 31 23 459 12 :=
  forget (insert (lift r67 21 (by decide) w707)
    (single (lift r68 20 (by decide) w713)) (by decide))
theorem w715 : Paths bank 30 25 475 12 :=
  onePath (lift r66 22 (by decide) w714)
theorem w716 : Paths bank 69 9 197 2 :=
  onePath (lift r111 6 (by decide) w356)
theorem w717 : Paths bank 9 12 213 2 :=
  onePath (lift r31 8 (by decide) w716)
theorem w718 : Paths bank 33 12 229 2 :=
  onePath (lift r70 11 (by decide) w717)
theorem w719 : Paths bank 32 14 245 2 :=
  onePath (lift r69 11 (by decide) w718)
theorem w720 : Paths bank 61 11 195 1 :=
  onePath (lift r107 10 (by decide) w615)
theorem w721 : Paths bank 60 13 211 1 :=
  onePath (lift r106 10 (by decide) w720)
theorem w722 : Paths bank 77 12 195 1 :=
  onePath (lift r120 11 (by decide) w615)
theorem w723 : Paths bank 76 13 211 1 :=
  onePath (lift r119 11 (by decide) w722)
theorem w724 : Paths bank 143 13 229 2 :=
  forget (insert (lift r144 12 (by decide) w723)
    (single (lift r143 12 (by decide) w721)) (by decide))
theorem w725 : Paths bank 142 13 245 2 :=
  onePath (lift r141 12 (by decide) w724)
theorem w726 : Paths bank 31 15 259 4 :=
  forget (insert (lift r67 13 (by decide) w719)
    (single (lift r68 12 (by decide) w725)) (by decide))
theorem w727 : Paths bank 909 18 273 4 :=
  onePath (lift r189 14 (by decide) w726)
theorem w728 : Paths bank 908 18 287 4 :=
  onePath (lift r188 17 (by decide) w727)
theorem w729 : Paths bank 907 17 306 4 :=
  onePath (lift r187 16 (by decide) w728)
theorem w730 : Paths bank 523 18 328 4 :=
  onePath (lift r186 16 (by decide) w729)
theorem w731 : Paths bank 522 20 348 4 :=
  onePath (lift r173 17 (by decide) w730)
theorem w732 : Paths bank 521 20 372 4 :=
  onePath (lift r172 19 (by decide) w731)
theorem w733 : Paths bank 520 21 398 4 :=
  onePath (lift r171 19 (by decide) w732)
theorem w734 : Paths bank 519 22 420 4 :=
  onePath (lift r170 20 (by decide) w733)
theorem w735 : Paths bank 518 24 441 4 :=
  onePath (lift r169 21 (by decide) w734)
theorem w736 : Paths bank 61 23 459 14 :=
  forget (insert (lift r109 22 (by decide) w631)
    (insert (lift r107 22 (by decide) w610)
    (insert (lift r108 22 (by decide) w629)
    (single (lift r162 22 (by decide) w735)) (by decide)) (by decide)) (by decide))
theorem w737 : Paths bank 60 25 475 14 :=
  onePath (lift r106 22 (by decide) w736)
theorem w738 : Paths bank 77 24 459 14 :=
  forget (insert (lift r122 23 (by decide) w631)
    (insert (lift r120 23 (by decide) w610)
    (insert (lift r121 23 (by decide) w629)
    (single (lift r164 23 (by decide) w735)) (by decide)) (by decide)) (by decide))
theorem w739 : Paths bank 76 25 475 14 :=
  onePath (lift r119 23 (by decide) w738)
theorem w740 : Paths bank 386 25 492 40 :=
  forget (insert (lift r154 24 (by decide) w739)
    (insert (lift r152 24 (by decide) w715)
    (single (lift r153 24 (by decide) w737)) (by decide)) (by decide))
theorem w741 : Paths bank 385 25 506 40 :=
  onePath (lift r151 23 (by decide) w740)
theorem w742 : Paths bank 18 27 516 72 :=
  forget (insert (lift r52 24 (by decide) w703)
    (single (lift r53 23 (by decide) w741)) (by decide))
theorem w743 : Paths bank 239 26 530 72 :=
  onePath (lift r145 25 (by decide) w742)
theorem w744 : Paths bank 37 26 545 72 :=
  onePath (lift r81 25 (by decide) w743)
theorem w745 : Paths bank 36 24 561 72 :=
  onePath (lift r76 23 (by decide) w744)
theorem w746 : Paths bank 33 20 493 64 :=
  onePath (lift r70 19 (by decide) w510)
theorem w747 : Paths bank 32 22 509 64 :=
  onePath (lift r69 19 (by decide) w746)
theorem w748 : Paths bank 143 21 493 208 :=
  forget (insert (lift r144 20 (by decide) w546)
    (insert (lift r142 20 (by decide) w526)
    (single (lift r143 20 (by decide) w544)) (by decide)) (by decide))
theorem w749 : Paths bank 142 21 509 208 :=
  onePath (lift r141 20 (by decide) w748)
theorem w750 : Paths bank 83 23 524 272 :=
  forget (insert (lift r126 21 (by decide) w747)
    (single (lift r127 20 (by decide) w749)) (by decide))
theorem w751 : Paths bank 82 26 538 272 :=
  onePath (lift r125 22 (by decide) w750)
theorem w752 : Paths bank 81 26 548 272 :=
  onePath (lift r124 24 (by decide) w751)
theorem w753 : Paths bank 80 24 562 272 :=
  onePath (lift r123 23 (by decide) w752)
theorem w754 : Paths bank 6 25 577 344 :=
  forget (insert (lift r23 23 (by decide) w753)
    (single (lift r21 23 (by decide) w745)) (by decide))
theorem w755 : Paths bank 5 25 593 344 :=
  onePath (lift r17 24 (by decide) w754)
theorem w756 : Paths bank 33 23 461 8 :=
  onePath (lift r70 22 (by decide) w582)
theorem w757 : Paths bank 32 25 477 8 :=
  onePath (lift r69 22 (by decide) w756)
theorem w758 : Paths bank 143 24 461 10 :=
  forget (insert (lift r144 23 (by decide) w631)
    (insert (lift r142 23 (by decide) w610)
    (single (lift r143 23 (by decide) w629)) (by decide)) (by decide))
theorem w759 : Paths bank 142 24 477 10 :=
  onePath (lift r141 23 (by decide) w758)
theorem w760 : Paths bank 83 26 492 18 :=
  forget (insert (lift r126 24 (by decide) w757)
    (single (lift r127 23 (by decide) w759)) (by decide))
theorem w761 : Paths bank 82 29 506 18 :=
  onePath (lift r125 25 (by decide) w760)
theorem w762 : Paths bank 81 29 516 18 :=
  onePath (lift r124 27 (by decide) w761)
theorem w763 : Paths bank 80 27 530 18 :=
  onePath (lift r123 26 (by decide) w762)
theorem w764 : Paths bank 6 28 545 18 :=
  onePath (lift r23 26 (by decide) w763)
theorem w765 : Paths bank 5 28 561 18 :=
  onePath (lift r17 27 (by decide) w764)
theorem w766 : Paths bank 69 22 493 98 :=
  forget (insert (lift r110 20 (by decide) w639)
    (single (lift r111 19 (by decide) w641)) (by decide))
theorem w767 : Paths bank 9 25 509 98 :=
  onePath (lift r31 21 (by decide) w766)
theorem w768 : Paths bank 20 25 524 98 :=
  onePath (lift r55 24 (by decide) w767)
theorem w769 : Paths bank 19 27 538 98 :=
  onePath (lift r54 24 (by decide) w768)
theorem w770 : Paths bank 69 18 429 18 :=
  forget (insert (lift r110 16 (by decide) w430)
    (single (lift r111 15 (by decide) w438)) (by decide))
theorem w771 : Paths bank 9 21 445 18 :=
  onePath (lift r31 17 (by decide) w770)
theorem w772 : Paths bank 33 21 461 18 :=
  onePath (lift r70 20 (by decide) w771)
theorem w773 : Paths bank 32 23 477 18 :=
  onePath (lift r69 20 (by decide) w772)
theorem w774 : Paths bank 31 20 427 8 :=
  forget (insert (lift r67 18 (by decide) w414)
    (single (lift r68 17 (by decide) w416)) (by decide))
theorem w775 : Paths bank 30 22 443 8 :=
  onePath (lift r66 19 (by decide) w774)
theorem w776 : Paths bank 30 10 179 1 :=
  onePath (lift r66 7 (by decide) w275)
theorem w777 : Paths bank 143 10 197 1 :=
  onePath (lift r142 9 (by decide) w776)
theorem w778 : Paths bank 142 10 213 1 :=
  onePath (lift r141 9 (by decide) w777)
theorem w779 : Paths bank 31 12 227 1 :=
  onePath (lift r68 9 (by decide) w778)
theorem w780 : Paths bank 909 15 241 1 :=
  onePath (lift r189 11 (by decide) w779)
theorem w781 : Paths bank 908 15 255 1 :=
  onePath (lift r188 14 (by decide) w780)
theorem w782 : Paths bank 907 14 274 1 :=
  onePath (lift r187 13 (by decide) w781)
theorem w783 : Paths bank 523 15 296 1 :=
  onePath (lift r186 13 (by decide) w782)
theorem w784 : Paths bank 522 17 316 1 :=
  onePath (lift r173 14 (by decide) w783)
theorem w785 : Paths bank 521 17 340 1 :=
  onePath (lift r172 16 (by decide) w784)
theorem w786 : Paths bank 520 18 366 1 :=
  onePath (lift r171 16 (by decide) w785)
theorem w787 : Paths bank 519 19 388 1 :=
  onePath (lift r170 17 (by decide) w786)
theorem w788 : Paths bank 518 21 409 1 :=
  onePath (lift r169 18 (by decide) w787)
theorem w789 : Paths bank 61 20 427 5 :=
  forget (insert (lift r109 19 (by decide) w711)
    (insert (lift r108 19 (by decide) w709)
    (single (lift r162 19 (by decide) w788)) (by decide)) (by decide))
theorem w790 : Paths bank 60 22 443 5 :=
  onePath (lift r106 19 (by decide) w789)
theorem w791 : Paths bank 77 21 427 5 :=
  forget (insert (lift r122 20 (by decide) w711)
    (insert (lift r121 20 (by decide) w709)
    (single (lift r164 20 (by decide) w788)) (by decide)) (by decide))
theorem w792 : Paths bank 76 22 443 5 :=
  onePath (lift r119 20 (by decide) w791)
theorem w793 : Paths bank 143 22 461 18 :=
  forget (insert (lift r144 21 (by decide) w792)
    (insert (lift r142 21 (by decide) w775)
    (single (lift r143 21 (by decide) w790)) (by decide)) (by decide))
theorem w794 : Paths bank 142 22 477 18 :=
  onePath (lift r141 21 (by decide) w793)
theorem w795 : Paths bank 31 24 491 36 :=
  forget (insert (lift r67 22 (by decide) w773)
    (single (lift r68 21 (by decide) w794)) (by decide))
theorem w796 : Paths bank 30 26 507 36 :=
  onePath (lift r66 23 (by decide) w795)
theorem w797 : Paths bank 69 10 229 4 :=
  onePath (lift r111 7 (by decide) w446)
theorem w798 : Paths bank 9 13 245 4 :=
  onePath (lift r31 9 (by decide) w797)
theorem w799 : Paths bank 33 13 261 4 :=
  onePath (lift r70 12 (by decide) w798)
theorem w800 : Paths bank 32 15 277 4 :=
  onePath (lift r69 12 (by decide) w799)
theorem w801 : Paths bank 30 14 243 1 :=
  onePath (lift r66 11 (by decide) w779)
theorem w802 : Paths bank 61 12 227 2 :=
  forget (insert (lift r109 11 (by decide) w723)
    (single (lift r108 11 (by decide) w721)) (by decide))
theorem w803 : Paths bank 60 14 243 2 :=
  onePath (lift r106 11 (by decide) w802)
theorem w804 : Paths bank 77 13 227 2 :=
  forget (insert (lift r122 12 (by decide) w723)
    (single (lift r121 12 (by decide) w721)) (by decide))
theorem w805 : Paths bank 76 14 243 2 :=
  onePath (lift r119 12 (by decide) w804)
theorem w806 : Paths bank 143 14 261 5 :=
  forget (insert (lift r144 13 (by decide) w805)
    (insert (lift r142 13 (by decide) w801)
    (single (lift r143 13 (by decide) w803)) (by decide)) (by decide))
theorem w807 : Paths bank 142 14 277 5 :=
  onePath (lift r141 13 (by decide) w806)
theorem w808 : Paths bank 31 16 291 9 :=
  forget (insert (lift r67 14 (by decide) w800)
    (single (lift r68 13 (by decide) w807)) (by decide))
theorem w809 : Paths bank 909 19 305 9 :=
  onePath (lift r189 15 (by decide) w808)
theorem w810 : Paths bank 908 19 319 9 :=
  onePath (lift r188 18 (by decide) w809)
theorem w811 : Paths bank 907 18 338 9 :=
  onePath (lift r187 17 (by decide) w810)
theorem w812 : Paths bank 523 19 360 9 :=
  onePath (lift r186 17 (by decide) w811)
theorem w813 : Paths bank 522 21 380 9 :=
  onePath (lift r173 18 (by decide) w812)
theorem w814 : Paths bank 521 21 404 9 :=
  onePath (lift r172 20 (by decide) w813)
theorem w815 : Paths bank 520 22 430 9 :=
  onePath (lift r171 20 (by decide) w814)
theorem w816 : Paths bank 519 23 452 9 :=
  onePath (lift r170 21 (by decide) w815)
theorem w817 : Paths bank 518 25 473 9 :=
  onePath (lift r169 22 (by decide) w816)
theorem w818 : Paths bank 61 24 491 49 :=
  forget (insert (lift r109 23 (by decide) w739)
    (insert (lift r107 23 (by decide) w715)
    (insert (lift r108 23 (by decide) w737)
    (single (lift r162 23 (by decide) w817)) (by decide)) (by decide)) (by decide))
theorem w819 : Paths bank 60 26 507 49 :=
  onePath (lift r106 23 (by decide) w818)
theorem w820 : Paths bank 77 25 491 49 :=
  forget (insert (lift r122 24 (by decide) w739)
    (insert (lift r120 24 (by decide) w715)
    (insert (lift r121 24 (by decide) w737)
    (single (lift r164 24 (by decide) w817)) (by decide)) (by decide)) (by decide))
theorem w821 : Paths bank 76 26 507 49 :=
  onePath (lift r119 24 (by decide) w820)
theorem w822 : Paths bank 386 26 524 134 :=
  forget (insert (lift r154 25 (by decide) w821)
    (insert (lift r152 25 (by decide) w796)
    (single (lift r153 25 (by decide) w819)) (by decide)) (by decide))
theorem w823 : Paths bank 385 26 538 134 :=
  onePath (lift r151 24 (by decide) w822)
theorem w824 : Paths bank 18 28 548 232 :=
  forget (insert (lift r52 25 (by decide) w769)
    (single (lift r53 24 (by decide) w823)) (by decide))
theorem w825 : Paths bank 17 28 562 232 :=
  onePath (lift r51 26 (by decide) w824)
theorem w826 : Paths bank 69 22 429 6 :=
  forget (insert (lift r110 20 (by decide) w588)
    (single (lift r111 19 (by decide) w608)) (by decide))
theorem w827 : Paths bank 9 25 445 6 :=
  onePath (lift r31 21 (by decide) w826)
theorem w828 : Paths bank 33 25 461 6 :=
  onePath (lift r70 24 (by decide) w827)
theorem w829 : Paths bank 32 27 477 6 :=
  onePath (lift r69 24 (by decide) w828)
theorem w830 : Paths bank 69 10 165 1 :=
  onePath (lift r110 8 (by decide) w592)
theorem w831 : Paths bank 9 13 181 1 :=
  onePath (lift r31 9 (by decide) w830)
theorem w832 : Paths bank 33 13 197 1 :=
  onePath (lift r70 12 (by decide) w831)
theorem w833 : Paths bank 32 15 213 1 :=
  onePath (lift r69 12 (by decide) w832)
theorem w834 : Paths bank 31 16 227 1 :=
  onePath (lift r67 14 (by decide) w833)
theorem w835 : Paths bank 909 19 241 1 :=
  onePath (lift r189 15 (by decide) w834)
theorem w836 : Paths bank 908 19 255 1 :=
  onePath (lift r188 18 (by decide) w835)
theorem w837 : Paths bank 907 18 274 1 :=
  onePath (lift r187 17 (by decide) w836)
theorem w838 : Paths bank 523 19 296 1 :=
  onePath (lift r186 17 (by decide) w837)
theorem w839 : Paths bank 522 21 316 1 :=
  onePath (lift r173 18 (by decide) w838)
theorem w840 : Paths bank 521 21 340 1 :=
  onePath (lift r172 20 (by decide) w839)
theorem w841 : Paths bank 520 22 366 1 :=
  onePath (lift r171 20 (by decide) w840)
theorem w842 : Paths bank 519 23 388 1 :=
  onePath (lift r170 21 (by decide) w841)
theorem w843 : Paths bank 518 25 409 1 :=
  onePath (lift r169 22 (by decide) w842)
theorem w844 : Paths bank 61 24 427 1 :=
  onePath (lift r162 23 (by decide) w843)
theorem w845 : Paths bank 60 26 443 1 :=
  onePath (lift r106 23 (by decide) w844)
theorem w846 : Paths bank 77 25 427 1 :=
  onePath (lift r164 24 (by decide) w843)
theorem w847 : Paths bank 76 26 443 1 :=
  onePath (lift r119 24 (by decide) w846)
theorem w848 : Paths bank 143 26 461 2 :=
  forget (insert (lift r144 25 (by decide) w847)
    (single (lift r143 25 (by decide) w845)) (by decide))
theorem w849 : Paths bank 142 26 477 2 :=
  onePath (lift r141 25 (by decide) w848)
theorem w850 : Paths bank 31 28 491 8 :=
  forget (insert (lift r67 26 (by decide) w829)
    (single (lift r68 25 (by decide) w849)) (by decide))
theorem w851 : Paths bank 30 30 507 8 :=
  onePath (lift r66 27 (by decide) w850)
theorem w852 : Paths bank 69 14 229 2 :=
  forget (insert (lift r110 12 (by decide) w614)
    (single (lift r111 11 (by decide) w617)) (by decide))
theorem w853 : Paths bank 9 17 245 2 :=
  onePath (lift r31 13 (by decide) w852)
theorem w854 : Paths bank 33 17 261 2 :=
  onePath (lift r70 16 (by decide) w853)
theorem w855 : Paths bank 32 19 277 2 :=
  onePath (lift r69 16 (by decide) w854)
theorem w856 : Paths bank 30 18 243 1 :=
  onePath (lift r66 15 (by decide) w834)
theorem w857 : Paths bank 143 18 261 1 :=
  onePath (lift r142 17 (by decide) w856)
theorem w858 : Paths bank 142 18 277 1 :=
  onePath (lift r141 17 (by decide) w857)
theorem w859 : Paths bank 31 20 291 3 :=
  forget (insert (lift r67 18 (by decide) w855)
    (single (lift r68 17 (by decide) w858)) (by decide))
theorem w860 : Paths bank 909 23 305 3 :=
  onePath (lift r189 19 (by decide) w859)
theorem w861 : Paths bank 908 23 319 3 :=
  onePath (lift r188 22 (by decide) w860)
theorem w862 : Paths bank 907 22 338 3 :=
  onePath (lift r187 21 (by decide) w861)
theorem w863 : Paths bank 523 23 360 3 :=
  onePath (lift r186 21 (by decide) w862)
theorem w864 : Paths bank 522 25 380 3 :=
  onePath (lift r173 22 (by decide) w863)
theorem w865 : Paths bank 521 25 404 3 :=
  onePath (lift r172 24 (by decide) w864)
theorem w866 : Paths bank 520 26 430 3 :=
  onePath (lift r171 24 (by decide) w865)
theorem w867 : Paths bank 519 27 452 3 :=
  onePath (lift r170 25 (by decide) w866)
theorem w868 : Paths bank 518 29 473 3 :=
  onePath (lift r169 26 (by decide) w867)
theorem w869 : Paths bank 61 28 491 3 :=
  onePath (lift r162 27 (by decide) w868)
theorem w870 : Paths bank 60 30 507 3 :=
  onePath (lift r106 27 (by decide) w869)
theorem w871 : Paths bank 77 29 491 3 :=
  onePath (lift r164 28 (by decide) w868)
theorem w872 : Paths bank 76 30 507 3 :=
  onePath (lift r119 28 (by decide) w871)
theorem w873 : Paths bank 69 15 261 4 :=
  forget (insert (lift r110 13 (by decide) w719)
    (single (lift r111 12 (by decide) w725)) (by decide))
theorem w874 : Paths bank 9 18 277 4 :=
  onePath (lift r31 14 (by decide) w873)
theorem w875 : Paths bank 33 18 293 4 :=
  onePath (lift r70 17 (by decide) w874)
theorem w876 : Paths bank 32 20 309 4 :=
  onePath (lift r69 17 (by decide) w875)
theorem w877 : Paths bank 61 17 259 1 :=
  onePath (lift r107 16 (by decide) w856)
theorem w878 : Paths bank 60 19 275 1 :=
  onePath (lift r106 16 (by decide) w877)
theorem w879 : Paths bank 77 18 259 1 :=
  onePath (lift r120 17 (by decide) w856)
theorem w880 : Paths bank 76 19 275 1 :=
  onePath (lift r119 17 (by decide) w879)
theorem w881 : Paths bank 143 19 293 2 :=
  forget (insert (lift r144 18 (by decide) w880)
    (single (lift r143 18 (by decide) w878)) (by decide))
theorem w882 : Paths bank 142 19 309 2 :=
  onePath (lift r141 18 (by decide) w881)
theorem w883 : Paths bank 31 21 323 6 :=
  forget (insert (lift r67 19 (by decide) w876)
    (single (lift r68 18 (by decide) w882)) (by decide))
theorem w884 : Paths bank 909 24 337 6 :=
  onePath (lift r189 20 (by decide) w883)
theorem w885 : Paths bank 908 24 351 6 :=
  onePath (lift r188 23 (by decide) w884)
theorem w886 : Paths bank 907 23 370 6 :=
  onePath (lift r187 22 (by decide) w885)
theorem w887 : Paths bank 523 24 392 6 :=
  onePath (lift r186 22 (by decide) w886)
theorem w888 : Paths bank 522 26 412 6 :=
  onePath (lift r173 23 (by decide) w887)
theorem w889 : Paths bank 521 26 436 6 :=
  onePath (lift r172 25 (by decide) w888)
theorem w890 : Paths bank 520 27 462 6 :=
  onePath (lift r171 25 (by decide) w889)
theorem w891 : Paths bank 519 28 484 6 :=
  onePath (lift r170 26 (by decide) w890)
theorem w892 : Paths bank 518 30 505 6 :=
  onePath (lift r169 27 (by decide) w891)
theorem w893 : Paths bank 45 30 522 20 :=
  forget (insert (lift r91 29 (by decide) w872)
    (insert (lift r89 29 (by decide) w851)
    (insert (lift r90 29 (by decide) w870)
    (single (lift r159 29 (by decide) w892)) (by decide)) (by decide)) (by decide))
theorem w894 : Paths bank 44 31 536 20 :=
  onePath (lift r88 29 (by decide) w893)
theorem w895 : Paths bank 47 29 522 20 :=
  forget (insert (lift r95 28 (by decide) w872)
    (insert (lift r93 28 (by decide) w851)
    (insert (lift r94 28 (by decide) w870)
    (single (lift r160 28 (by decide) w892)) (by decide)) (by decide)) (by decide))
theorem w896 : Paths bank 46 31 536 20 :=
  onePath (lift r92 28 (by decide) w895)
theorem w897 : Paths bank 43 31 546 40 :=
  forget (insert (lift r86 31 (by decide) w894)
    (single (lift r87 31 (by decide) w896)) (by decide))
theorem w898 : Paths bank 42 28 560 40 :=
  onePath (lift r85 27 (by decide) w897)
theorem w899 : Paths bank 49 30 546 40 :=
  forget (insert (lift r97 30 (by decide) w894)
    (single (lift r98 30 (by decide) w896)) (by decide))
theorem w900 : Paths bank 48 28 560 40 :=
  onePath (lift r96 27 (by decide) w899)
theorem w901 : Paths bank 16 27 575 330 :=
  forget (insert (lift r40 26 (by decide) w825)
    (insert (lift r38 26 (by decide) w765)
    (insert (lift r44 26 (by decide) w898)
    (single (lift r45 26 (by decide) w900)) (by decide)) (by decide)) (by decide))
theorem w902 : Paths bank 15 25 591 330 :=
  onePath (lift r37 24 (by decide) w901)
theorem w903 : Paths bank 69 19 525 384 :=
  onePath (lift r111 16 (by decide) w554)
theorem w904 : Paths bank 9 22 541 384 :=
  onePath (lift r31 18 (by decide) w903)
theorem w905 : Paths bank 20 22 556 384 :=
  onePath (lift r55 21 (by decide) w904)
theorem w906 : Paths bank 19 24 570 384 :=
  onePath (lift r54 21 (by decide) w905)
theorem w907 : Paths bank 69 15 461 64 :=
  onePath (lift r111 12 (by decide) w390)
theorem w908 : Paths bank 9 18 477 64 :=
  onePath (lift r31 14 (by decide) w907)
theorem w909 : Paths bank 33 18 493 64 :=
  onePath (lift r70 17 (by decide) w908)
theorem w910 : Paths bank 32 20 509 64 :=
  onePath (lift r69 17 (by decide) w909)
theorem w911 : Paths bank 31 17 459 64 :=
  onePath (lift r68 14 (by decide) w378)
theorem w912 : Paths bank 30 19 475 64 :=
  onePath (lift r66 16 (by decide) w911)
theorem w913 : Paths bank 61 17 459 80 :=
  forget (insert (lift r109 16 (by decide) w661)
    (insert (lift r107 16 (by decide) w657)
    (single (lift r108 16 (by decide) w659)) (by decide)) (by decide))
theorem w914 : Paths bank 60 19 475 80 :=
  onePath (lift r106 16 (by decide) w913)
theorem w915 : Paths bank 77 18 459 80 :=
  forget (insert (lift r122 17 (by decide) w661)
    (insert (lift r120 17 (by decide) w657)
    (single (lift r121 17 (by decide) w659)) (by decide)) (by decide))
theorem w916 : Paths bank 76 19 475 80 :=
  onePath (lift r119 17 (by decide) w915)
theorem w917 : Paths bank 143 19 493 224 :=
  forget (insert (lift r144 18 (by decide) w916)
    (insert (lift r142 18 (by decide) w912)
    (single (lift r143 18 (by decide) w914)) (by decide)) (by decide))
theorem w918 : Paths bank 142 19 509 224 :=
  onePath (lift r141 18 (by decide) w917)
theorem w919 : Paths bank 31 21 523 288 :=
  forget (insert (lift r67 19 (by decide) w910)
    (single (lift r68 18 (by decide) w918)) (by decide))
theorem w920 : Paths bank 30 23 539 288 :=
  onePath (lift r66 20 (by decide) w919)
theorem w921 : Paths bank 61 9 259 16 :=
  forget (insert (lift r109 8 (by decide) w669)
    (single (lift r108 8 (by decide) w667)) (by decide))
theorem w922 : Paths bank 60 11 275 16 :=
  onePath (lift r106 8 (by decide) w921)
theorem w923 : Paths bank 77 10 259 16 :=
  forget (insert (lift r122 9 (by decide) w669)
    (single (lift r121 9 (by decide) w667)) (by decide))
theorem w924 : Paths bank 76 11 275 16 :=
  onePath (lift r119 9 (by decide) w923)
theorem w925 : Paths bank 143 11 293 32 :=
  forget (insert (lift r144 10 (by decide) w924)
    (single (lift r143 10 (by decide) w922)) (by decide))
theorem w926 : Paths bank 142 11 309 32 :=
  onePath (lift r141 10 (by decide) w925)
theorem w927 : Paths bank 31 13 323 32 :=
  onePath (lift r68 10 (by decide) w926)
theorem w928 : Paths bank 909 16 337 32 :=
  onePath (lift r189 12 (by decide) w927)
theorem w929 : Paths bank 908 16 351 32 :=
  onePath (lift r188 15 (by decide) w928)
theorem w930 : Paths bank 907 15 370 32 :=
  onePath (lift r187 14 (by decide) w929)
theorem w931 : Paths bank 523 16 392 32 :=
  onePath (lift r186 14 (by decide) w930)
theorem w932 : Paths bank 522 18 412 32 :=
  onePath (lift r173 15 (by decide) w931)
theorem w933 : Paths bank 521 18 436 32 :=
  onePath (lift r172 17 (by decide) w932)
theorem w934 : Paths bank 520 19 462 32 :=
  onePath (lift r171 17 (by decide) w933)
theorem w935 : Paths bank 519 20 484 32 :=
  onePath (lift r170 18 (by decide) w934)
theorem w936 : Paths bank 518 22 505 32 :=
  onePath (lift r169 19 (by decide) w935)
theorem w937 : Paths bank 61 21 523 592 :=
  forget (insert (lift r109 20 (by decide) w685)
    (insert (lift r107 20 (by decide) w665)
    (insert (lift r108 20 (by decide) w683)
    (single (lift r162 20 (by decide) w936)) (by decide)) (by decide)) (by decide))
theorem w938 : Paths bank 60 23 539 592 :=
  onePath (lift r106 20 (by decide) w937)
theorem w939 : Paths bank 77 22 523 592 :=
  forget (insert (lift r122 21 (by decide) w685)
    (insert (lift r120 21 (by decide) w665)
    (insert (lift r121 21 (by decide) w683)
    (single (lift r164 21 (by decide) w936)) (by decide)) (by decide)) (by decide))
theorem w940 : Paths bank 76 23 539 592 :=
  onePath (lift r119 21 (by decide) w939)
theorem w941 : Paths bank 386 23 556 1472 :=
  forget (insert (lift r154 22 (by decide) w940)
    (insert (lift r152 22 (by decide) w920)
    (single (lift r153 22 (by decide) w938)) (by decide)) (by decide))
theorem w942 : Paths bank 385 23 570 1472 :=
  onePath (lift r151 21 (by decide) w941)
theorem w943 : Paths bank 18 25 580 1856 :=
  forget (insert (lift r52 22 (by decide) w906)
    (single (lift r53 21 (by decide) w942)) (by decide))
theorem w944 : Paths bank 17 25 594 1856 :=
  onePath (lift r51 23 (by decide) w943)
theorem w945 : Paths bank 4 28 575 330 :=
  forget (insert (lift r6 27 (by decide) w825)
    (insert (lift r4 27 (by decide) w765)
    (insert (lift r10 27 (by decide) w898)
    (single (lift r11 27 (by decide) w900)) (by decide)) (by decide)) (by decide))
theorem w946 : Paths bank 21 25 591 330 :=
  onePath (lift r56 24 (by decide) w945)
theorem w947 : Paths bank 69 19 461 44 :=
  forget (insert (lift r110 17 (by decide) w516)
    (single (lift r111 16 (by decide) w524)) (by decide))
theorem w948 : Paths bank 9 22 477 44 :=
  onePath (lift r31 18 (by decide) w947)
theorem w949 : Paths bank 33 22 493 44 :=
  onePath (lift r70 21 (by decide) w948)
theorem w950 : Paths bank 32 24 509 44 :=
  onePath (lift r69 21 (by decide) w949)
theorem w951 : Paths bank 31 21 459 32 :=
  forget (insert (lift r67 19 (by decide) w500)
    (single (lift r68 18 (by decide) w502)) (by decide))
theorem w952 : Paths bank 30 23 475 32 :=
  onePath (lift r66 20 (by decide) w951)
theorem w953 : Paths bank 30 11 211 2 :=
  onePath (lift r66 8 (by decide) w357)
theorem w954 : Paths bank 61 9 195 1 :=
  onePath (lift r107 8 (by decide) w776)
theorem w955 : Paths bank 60 11 211 1 :=
  onePath (lift r106 8 (by decide) w954)
theorem w956 : Paths bank 77 10 195 1 :=
  onePath (lift r120 9 (by decide) w776)
theorem w957 : Paths bank 76 11 211 1 :=
  onePath (lift r119 9 (by decide) w956)
theorem w958 : Paths bank 143 11 229 4 :=
  forget (insert (lift r144 10 (by decide) w957)
    (insert (lift r142 10 (by decide) w953)
    (single (lift r143 10 (by decide) w955)) (by decide)) (by decide))
theorem w959 : Paths bank 142 11 245 4 :=
  onePath (lift r141 10 (by decide) w958)
theorem w960 : Paths bank 31 13 259 4 :=
  onePath (lift r68 10 (by decide) w959)
theorem w961 : Paths bank 909 16 273 4 :=
  onePath (lift r189 12 (by decide) w960)
theorem w962 : Paths bank 908 16 287 4 :=
  onePath (lift r188 15 (by decide) w961)
theorem w963 : Paths bank 907 15 306 4 :=
  onePath (lift r187 14 (by decide) w962)
theorem w964 : Paths bank 523 16 328 4 :=
  onePath (lift r186 14 (by decide) w963)
theorem w965 : Paths bank 522 18 348 4 :=
  onePath (lift r173 15 (by decide) w964)
theorem w966 : Paths bank 521 18 372 4 :=
  onePath (lift r172 17 (by decide) w965)
theorem w967 : Paths bank 520 19 398 4 :=
  onePath (lift r171 17 (by decide) w966)
theorem w968 : Paths bank 519 20 420 4 :=
  onePath (lift r170 18 (by decide) w967)
theorem w969 : Paths bank 518 22 441 4 :=
  onePath (lift r169 19 (by decide) w968)
theorem w970 : Paths bank 61 21 459 22 :=
  forget (insert (lift r109 20 (by decide) w792)
    (insert (lift r107 20 (by decide) w775)
    (insert (lift r108 20 (by decide) w790)
    (single (lift r162 20 (by decide) w969)) (by decide)) (by decide)) (by decide))
theorem w971 : Paths bank 60 23 475 22 :=
  onePath (lift r106 20 (by decide) w970)
theorem w972 : Paths bank 77 22 459 22 :=
  forget (insert (lift r122 21 (by decide) w792)
    (insert (lift r120 21 (by decide) w775)
    (insert (lift r121 21 (by decide) w790)
    (single (lift r164 21 (by decide) w969)) (by decide)) (by decide)) (by decide))
theorem w973 : Paths bank 76 23 475 22 :=
  onePath (lift r119 21 (by decide) w972)
theorem w974 : Paths bank 143 23 493 76 :=
  forget (insert (lift r144 22 (by decide) w973)
    (insert (lift r142 22 (by decide) w952)
    (single (lift r143 22 (by decide) w971)) (by decide)) (by decide))
theorem w975 : Paths bank 142 23 509 76 :=
  onePath (lift r141 22 (by decide) w974)
theorem w976 : Paths bank 31 25 523 120 :=
  forget (insert (lift r67 23 (by decide) w950)
    (single (lift r68 22 (by decide) w975)) (by decide))
theorem w977 : Paths bank 30 27 539 120 :=
  onePath (lift r66 24 (by decide) w976)
theorem w978 : Paths bank 69 11 261 8 :=
  onePath (lift r111 8 (by decide) w532)
theorem w979 : Paths bank 9 14 277 8 :=
  onePath (lift r31 10 (by decide) w978)
theorem w980 : Paths bank 33 14 293 8 :=
  onePath (lift r70 13 (by decide) w979)
theorem w981 : Paths bank 32 16 309 8 :=
  onePath (lift r69 13 (by decide) w980)
theorem w982 : Paths bank 30 15 275 4 :=
  onePath (lift r66 12 (by decide) w960)
theorem w983 : Paths bank 61 13 259 5 :=
  forget (insert (lift r109 12 (by decide) w805)
    (insert (lift r107 12 (by decide) w801)
    (single (lift r108 12 (by decide) w803)) (by decide)) (by decide))
theorem w984 : Paths bank 60 15 275 5 :=
  onePath (lift r106 12 (by decide) w983)
theorem w985 : Paths bank 77 14 259 5 :=
  forget (insert (lift r122 13 (by decide) w805)
    (insert (lift r120 13 (by decide) w801)
    (single (lift r121 13 (by decide) w803)) (by decide)) (by decide))
theorem w986 : Paths bank 76 15 275 5 :=
  onePath (lift r119 13 (by decide) w985)
theorem w987 : Paths bank 143 15 293 14 :=
  forget (insert (lift r144 14 (by decide) w986)
    (insert (lift r142 14 (by decide) w982)
    (single (lift r143 14 (by decide) w984)) (by decide)) (by decide))
theorem w988 : Paths bank 142 15 309 14 :=
  onePath (lift r141 14 (by decide) w987)
theorem w989 : Paths bank 31 17 323 22 :=
  forget (insert (lift r67 15 (by decide) w981)
    (single (lift r68 14 (by decide) w988)) (by decide))
theorem w990 : Paths bank 909 20 337 22 :=
  onePath (lift r189 16 (by decide) w989)
theorem w991 : Paths bank 908 20 351 22 :=
  onePath (lift r188 19 (by decide) w990)
theorem w992 : Paths bank 907 19 370 22 :=
  onePath (lift r187 18 (by decide) w991)
theorem w993 : Paths bank 523 20 392 22 :=
  onePath (lift r186 18 (by decide) w992)
theorem w994 : Paths bank 522 22 412 22 :=
  onePath (lift r173 19 (by decide) w993)
theorem w995 : Paths bank 521 22 436 22 :=
  onePath (lift r172 21 (by decide) w994)
theorem w996 : Paths bank 520 23 462 22 :=
  onePath (lift r171 21 (by decide) w995)
theorem w997 : Paths bank 519 24 484 22 :=
  onePath (lift r170 22 (by decide) w996)
theorem w998 : Paths bank 518 26 505 22 :=
  onePath (lift r169 23 (by decide) w997)
theorem w999 : Paths bank 61 25 523 156 :=
  forget (insert (lift r109 24 (by decide) w821)
    (insert (lift r107 24 (by decide) w796)
    (insert (lift r108 24 (by decide) w819)
    (single (lift r162 24 (by decide) w998)) (by decide)) (by decide)) (by decide))
theorem w1000 : Paths bank 60 27 539 156 :=
  onePath (lift r106 24 (by decide) w999)
theorem w1001 : Paths bank 77 26 523 156 :=
  forget (insert (lift r122 25 (by decide) w821)
    (insert (lift r120 25 (by decide) w796)
    (insert (lift r121 25 (by decide) w819)
    (single (lift r164 25 (by decide) w998)) (by decide)) (by decide)) (by decide))
theorem w1002 : Paths bank 76 27 539 156 :=
  onePath (lift r119 25 (by decide) w1001)
theorem w1003 : Paths bank 69 12 293 16 :=
  onePath (lift r111 9 (by decide) w671)
theorem w1004 : Paths bank 9 15 309 16 :=
  onePath (lift r31 11 (by decide) w1003)
theorem w1005 : Paths bank 33 15 325 16 :=
  onePath (lift r70 14 (by decide) w1004)
theorem w1006 : Paths bank 32 17 341 16 :=
  onePath (lift r69 14 (by decide) w1005)
theorem w1007 : Paths bank 30 12 243 4 :=
  onePath (lift r66 9 (by decide) w447)
theorem w1008 : Paths bank 61 10 227 4 :=
  forget (insert (lift r109 9 (by decide) w957)
    (insert (lift r107 9 (by decide) w953)
    (single (lift r108 9 (by decide) w955)) (by decide)) (by decide))
theorem w1009 : Paths bank 60 12 243 4 :=
  onePath (lift r106 9 (by decide) w1008)
theorem w1010 : Paths bank 77 11 227 4 :=
  forget (insert (lift r122 10 (by decide) w957)
    (insert (lift r120 10 (by decide) w953)
    (single (lift r121 10 (by decide) w955)) (by decide)) (by decide))
theorem w1011 : Paths bank 76 12 243 4 :=
  onePath (lift r119 10 (by decide) w1010)
theorem w1012 : Paths bank 143 12 261 12 :=
  forget (insert (lift r144 11 (by decide) w1011)
    (insert (lift r142 11 (by decide) w1007)
    (single (lift r143 11 (by decide) w1009)) (by decide)) (by decide))
theorem w1013 : Paths bank 142 12 277 12 :=
  onePath (lift r141 11 (by decide) w1012)
theorem w1014 : Paths bank 31 14 291 12 :=
  onePath (lift r68 11 (by decide) w1013)
theorem w1015 : Paths bank 30 16 307 12 :=
  onePath (lift r66 13 (by decide) w1014)
theorem w1016 : Paths bank 61 14 291 14 :=
  forget (insert (lift r109 13 (by decide) w986)
    (insert (lift r107 13 (by decide) w982)
    (single (lift r108 13 (by decide) w984)) (by decide)) (by decide))
theorem w1017 : Paths bank 60 16 307 14 :=
  onePath (lift r106 13 (by decide) w1016)
theorem w1018 : Paths bank 77 15 291 14 :=
  forget (insert (lift r122 14 (by decide) w986)
    (insert (lift r120 14 (by decide) w982)
    (single (lift r121 14 (by decide) w984)) (by decide)) (by decide))
theorem w1019 : Paths bank 76 16 307 14 :=
  onePath (lift r119 14 (by decide) w1018)
theorem w1020 : Paths bank 143 16 325 40 :=
  forget (insert (lift r144 15 (by decide) w1019)
    (insert (lift r142 15 (by decide) w1015)
    (single (lift r143 15 (by decide) w1017)) (by decide)) (by decide))
theorem w1021 : Paths bank 142 16 341 40 :=
  onePath (lift r141 15 (by decide) w1020)
theorem w1022 : Paths bank 31 18 355 56 :=
  forget (insert (lift r67 16 (by decide) w1006)
    (single (lift r68 15 (by decide) w1021)) (by decide))
theorem w1023 : Paths bank 909 21 369 56 :=
  onePath (lift r189 17 (by decide) w1022)
theorem w1024 : Paths bank 908 21 383 56 :=
  onePath (lift r188 20 (by decide) w1023)
theorem w1025 : Paths bank 907 20 402 56 :=
  onePath (lift r187 19 (by decide) w1024)
theorem w1026 : Paths bank 523 21 424 56 :=
  onePath (lift r186 19 (by decide) w1025)
theorem w1027 : Paths bank 522 23 444 56 :=
  onePath (lift r173 20 (by decide) w1026)
theorem w1028 : Paths bank 521 23 468 56 :=
  onePath (lift r172 22 (by decide) w1027)
theorem w1029 : Paths bank 520 24 494 56 :=
  onePath (lift r171 22 (by decide) w1028)
theorem w1030 : Paths bank 519 25 516 56 :=
  onePath (lift r170 23 (by decide) w1029)
theorem w1031 : Paths bank 518 27 537 56 :=
  onePath (lift r169 24 (by decide) w1030)
theorem w1032 : Paths bank 45 27 554 488 :=
  forget (insert (lift r91 26 (by decide) w1002)
    (insert (lift r89 26 (by decide) w977)
    (insert (lift r90 26 (by decide) w1000)
    (single (lift r159 26 (by decide) w1031)) (by decide)) (by decide)) (by decide))
theorem w1033 : Paths bank 44 28 568 488 :=
  onePath (lift r88 26 (by decide) w1032)
theorem w1034 : Paths bank 47 26 554 488 :=
  forget (insert (lift r95 25 (by decide) w1002)
    (insert (lift r93 25 (by decide) w977)
    (insert (lift r94 25 (by decide) w1000)
    (single (lift r160 25 (by decide) w1031)) (by decide)) (by decide)) (by decide))
theorem w1035 : Paths bank 46 28 568 488 :=
  onePath (lift r92 25 (by decide) w1034)
theorem w1036 : Paths bank 43 28 578 976 :=
  forget (insert (lift r86 28 (by decide) w1033)
    (single (lift r87 28 (by decide) w1035)) (by decide))
theorem w1037 : Paths bank 42 25 592 976 :=
  onePath (lift r85 24 (by decide) w1036)
theorem w1038 : Paths bank 49 27 578 976 :=
  forget (insert (lift r97 27 (by decide) w1033)
    (single (lift r98 27 (by decide) w1035)) (by decide))
theorem w1039 : Paths bank 48 25 592 976 :=
  onePath (lift r96 24 (by decide) w1038)
theorem w1040 : Paths bank 16 24 607 4812 :=
  forget (insert (lift r40 23 (by decide) w944)
    (insert (lift r38 23 (by decide) w755)
    (insert (lift r44 23 (by decide) w1037)
    (insert (lift r45 23 (by decide) w1039)
    (insert (lift r41 23 (by decide) w946)
    (single (lift r39 23 (by decide) w902)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1041 : Paths bank 15 22 623 4812 :=
  onePath (lift r37 21 (by decide) w1040)
theorem w1042 : Paths bank 61 14 491 256 :=
  forget (insert (lift r109 13 (by decide) w564)
    (single (lift r108 13 (by decide) w562)) (by decide))
theorem w1043 : Paths bank 60 16 507 256 :=
  onePath (lift r106 13 (by decide) w1042)
theorem w1044 : Paths bank 77 15 491 256 :=
  forget (insert (lift r122 14 (by decide) w564)
    (single (lift r121 14 (by decide) w562)) (by decide))
theorem w1045 : Paths bank 76 16 507 256 :=
  onePath (lift r119 14 (by decide) w1044)
theorem w1046 : Paths bank 143 16 525 512 :=
  forget (insert (lift r144 15 (by decide) w1045)
    (single (lift r143 15 (by decide) w1043)) (by decide))
theorem w1047 : Paths bank 142 16 541 512 :=
  onePath (lift r141 15 (by decide) w1046)
theorem w1048 : Paths bank 31 18 555 512 :=
  onePath (lift r68 15 (by decide) w1047)
theorem w1049 : Paths bank 30 20 571 512 :=
  onePath (lift r66 17 (by decide) w1048)
theorem w1050 : Paths bank 61 18 555 2048 :=
  forget (insert (lift r109 17 (by decide) w572)
    (insert (lift r107 17 (by decide) w568)
    (single (lift r108 17 (by decide) w570)) (by decide)) (by decide))
theorem w1051 : Paths bank 60 20 571 2048 :=
  onePath (lift r106 17 (by decide) w1050)
theorem w1052 : Paths bank 77 19 555 2048 :=
  forget (insert (lift r122 18 (by decide) w572)
    (insert (lift r120 18 (by decide) w568)
    (single (lift r121 18 (by decide) w570)) (by decide)) (by decide))
theorem w1053 : Paths bank 76 20 571 2048 :=
  onePath (lift r119 18 (by decide) w1052)
theorem w1054 : Paths bank 386 20 588 4608 :=
  forget (insert (lift r154 19 (by decide) w1053)
    (insert (lift r152 19 (by decide) w1049)
    (single (lift r153 19 (by decide) w1051)) (by decide)) (by decide))
theorem w1055 : Paths bank 385 20 602 4608 :=
  onePath (lift r151 18 (by decide) w1054)
theorem w1056 : Paths bank 18 22 612 4608 :=
  onePath (lift r53 18 (by decide) w1055)
theorem w1057 : Paths bank 17 22 626 4608 :=
  onePath (lift r51 20 (by decide) w1056)
theorem w1058 : Paths bank 4 25 607 4812 :=
  forget (insert (lift r6 24 (by decide) w944)
    (insert (lift r4 24 (by decide) w755)
    (insert (lift r10 24 (by decide) w1037)
    (insert (lift r11 24 (by decide) w1039)
    (insert (lift r7 24 (by decide) w946)
    (single (lift r5 24 (by decide) w902)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1059 : Paths bank 21 22 623 4812 :=
  onePath (lift r56 21 (by decide) w1058)
theorem w1060 : Paths bank 69 16 493 128 :=
  onePath (lift r111 13 (by decide) w480)
theorem w1061 : Paths bank 9 19 509 128 :=
  onePath (lift r31 15 (by decide) w1060)
theorem w1062 : Paths bank 33 19 525 128 :=
  onePath (lift r70 18 (by decide) w1061)
theorem w1063 : Paths bank 32 21 541 128 :=
  onePath (lift r69 18 (by decide) w1062)
theorem w1064 : Paths bank 31 18 491 160 :=
  onePath (lift r68 15 (by decide) w468)
theorem w1065 : Paths bank 30 20 507 160 :=
  onePath (lift r66 17 (by decide) w1064)
theorem w1066 : Paths bank 61 18 491 224 :=
  forget (insert (lift r109 17 (by decide) w916)
    (insert (lift r107 17 (by decide) w912)
    (single (lift r108 17 (by decide) w914)) (by decide)) (by decide))
theorem w1067 : Paths bank 60 20 507 224 :=
  onePath (lift r106 17 (by decide) w1066)
theorem w1068 : Paths bank 77 19 491 224 :=
  forget (insert (lift r122 18 (by decide) w916)
    (insert (lift r120 18 (by decide) w912)
    (single (lift r121 18 (by decide) w914)) (by decide)) (by decide))
theorem w1069 : Paths bank 76 20 507 224 :=
  onePath (lift r119 18 (by decide) w1068)
theorem w1070 : Paths bank 143 20 525 608 :=
  forget (insert (lift r144 19 (by decide) w1069)
    (insert (lift r142 19 (by decide) w1065)
    (single (lift r143 19 (by decide) w1067)) (by decide)) (by decide))
theorem w1071 : Paths bank 142 20 541 608 :=
  onePath (lift r141 19 (by decide) w1070)
theorem w1072 : Paths bank 31 22 555 736 :=
  forget (insert (lift r67 20 (by decide) w1063)
    (single (lift r68 19 (by decide) w1071)) (by decide))
theorem w1073 : Paths bank 30 24 571 736 :=
  onePath (lift r66 21 (by decide) w1072)
theorem w1074 : Paths bank 525 3 144 1 :=
  onePath (lift r176 2 (by decide) w10)
theorem w1075 : Paths bank 524 4 164 1 :=
  onePath (lift r175 2 (by decide) w1074)
theorem w1076 : Paths bank 523 5 184 1 :=
  onePath (lift r174 3 (by decide) w1075)
theorem w1077 : Paths bank 522 7 204 1 :=
  onePath (lift r173 4 (by decide) w1076)
theorem w1078 : Paths bank 525 7 224 1 :=
  onePath (lift r176 6 (by decide) w1077)
theorem w1079 : Paths bank 524 8 244 1 :=
  onePath (lift r175 6 (by decide) w1078)
theorem w1080 : Paths bank 523 9 264 1 :=
  onePath (lift r174 7 (by decide) w1079)
theorem w1081 : Paths bank 522 11 284 1 :=
  onePath (lift r173 8 (by decide) w1080)
theorem w1082 : Paths bank 525 11 304 1 :=
  onePath (lift r176 10 (by decide) w1081)
theorem w1083 : Paths bank 524 12 324 1 :=
  onePath (lift r175 10 (by decide) w1082)
theorem w1084 : Paths bank 523 13 344 1 :=
  onePath (lift r174 11 (by decide) w1083)
theorem w1085 : Paths bank 522 15 364 1 :=
  onePath (lift r173 12 (by decide) w1084)
theorem w1086 : Paths bank 525 15 384 1 :=
  onePath (lift r176 14 (by decide) w1085)
theorem w1087 : Paths bank 524 16 404 1 :=
  onePath (lift r175 14 (by decide) w1086)
theorem w1088 : Paths bank 61 10 291 32 :=
  forget (insert (lift r109 9 (by decide) w924)
    (single (lift r108 9 (by decide) w922)) (by decide))
theorem w1089 : Paths bank 60 12 307 32 :=
  onePath (lift r106 9 (by decide) w1088)
theorem w1090 : Paths bank 77 11 291 32 :=
  forget (insert (lift r122 10 (by decide) w924)
    (single (lift r121 10 (by decide) w922)) (by decide))
theorem w1091 : Paths bank 76 12 307 32 :=
  onePath (lift r119 10 (by decide) w1090)
theorem w1092 : Paths bank 143 12 325 64 :=
  forget (insert (lift r144 11 (by decide) w1091)
    (single (lift r143 11 (by decide) w1089)) (by decide))
theorem w1093 : Paths bank 142 12 341 64 :=
  onePath (lift r141 11 (by decide) w1092)
theorem w1094 : Paths bank 31 14 355 64 :=
  onePath (lift r68 11 (by decide) w1093)
theorem w1095 : Paths bank 909 17 369 64 :=
  onePath (lift r189 13 (by decide) w1094)
theorem w1096 : Paths bank 908 17 383 64 :=
  onePath (lift r188 16 (by decide) w1095)
theorem w1097 : Paths bank 907 16 402 64 :=
  onePath (lift r187 15 (by decide) w1096)
theorem w1098 : Paths bank 523 17 424 65 :=
  forget (insert (lift r174 15 (by decide) w1087)
    (single (lift r186 15 (by decide) w1097)) (by decide))
theorem w1099 : Paths bank 522 19 444 65 :=
  onePath (lift r173 16 (by decide) w1098)
theorem w1100 : Paths bank 521 19 468 65 :=
  onePath (lift r172 18 (by decide) w1099)
theorem w1101 : Paths bank 520 20 494 65 :=
  onePath (lift r171 18 (by decide) w1100)
theorem w1102 : Paths bank 519 21 516 65 :=
  onePath (lift r170 19 (by decide) w1101)
theorem w1103 : Paths bank 518 23 537 65 :=
  onePath (lift r169 20 (by decide) w1102)
theorem w1104 : Paths bank 61 22 555 1537 :=
  forget (insert (lift r109 21 (by decide) w940)
    (insert (lift r107 21 (by decide) w920)
    (insert (lift r108 21 (by decide) w938)
    (single (lift r162 21 (by decide) w1103)) (by decide)) (by decide)) (by decide))
theorem w1105 : Paths bank 60 24 571 1537 :=
  onePath (lift r106 21 (by decide) w1104)
theorem w1106 : Paths bank 77 23 555 1537 :=
  forget (insert (lift r122 22 (by decide) w940)
    (insert (lift r120 22 (by decide) w920)
    (insert (lift r121 22 (by decide) w938)
    (single (lift r164 22 (by decide) w1103)) (by decide)) (by decide)) (by decide))
theorem w1107 : Paths bank 76 24 571 1537 :=
  onePath (lift r119 22 (by decide) w1106)
theorem w1108 : Paths bank 61 11 323 64 :=
  forget (insert (lift r109 10 (by decide) w1091)
    (single (lift r108 10 (by decide) w1089)) (by decide))
theorem w1109 : Paths bank 60 13 339 64 :=
  onePath (lift r106 10 (by decide) w1108)
theorem w1110 : Paths bank 77 12 323 64 :=
  forget (insert (lift r122 11 (by decide) w1091)
    (single (lift r121 11 (by decide) w1089)) (by decide))
theorem w1111 : Paths bank 76 13 339 64 :=
  onePath (lift r119 11 (by decide) w1110)
theorem w1112 : Paths bank 143 13 357 128 :=
  forget (insert (lift r144 12 (by decide) w1111)
    (single (lift r143 12 (by decide) w1109)) (by decide))
theorem w1113 : Paths bank 142 13 373 128 :=
  onePath (lift r141 12 (by decide) w1112)
theorem w1114 : Paths bank 31 15 387 128 :=
  onePath (lift r68 12 (by decide) w1113)
theorem w1115 : Paths bank 909 18 401 128 :=
  onePath (lift r189 14 (by decide) w1114)
theorem w1116 : Paths bank 908 18 415 128 :=
  onePath (lift r188 17 (by decide) w1115)
theorem w1117 : Paths bank 907 17 434 128 :=
  onePath (lift r187 16 (by decide) w1116)
theorem w1118 : Paths bank 523 18 456 128 :=
  onePath (lift r186 16 (by decide) w1117)
theorem w1119 : Paths bank 522 20 476 128 :=
  onePath (lift r173 17 (by decide) w1118)
theorem w1120 : Paths bank 521 20 500 128 :=
  onePath (lift r172 19 (by decide) w1119)
theorem w1121 : Paths bank 520 21 526 128 :=
  onePath (lift r171 19 (by decide) w1120)
theorem w1122 : Paths bank 519 22 548 128 :=
  onePath (lift r170 20 (by decide) w1121)
theorem w1123 : Paths bank 518 24 569 128 :=
  onePath (lift r169 21 (by decide) w1122)
theorem w1124 : Paths bank 45 24 586 3938 :=
  forget (insert (lift r91 23 (by decide) w1107)
    (insert (lift r89 23 (by decide) w1073)
    (insert (lift r90 23 (by decide) w1105)
    (single (lift r159 23 (by decide) w1123)) (by decide)) (by decide)) (by decide))
theorem w1125 : Paths bank 44 25 600 3938 :=
  onePath (lift r88 23 (by decide) w1124)
theorem w1126 : Paths bank 47 23 586 3938 :=
  forget (insert (lift r95 22 (by decide) w1107)
    (insert (lift r93 22 (by decide) w1073)
    (insert (lift r94 22 (by decide) w1105)
    (single (lift r160 22 (by decide) w1123)) (by decide)) (by decide)) (by decide))
theorem w1127 : Paths bank 46 25 600 3938 :=
  onePath (lift r92 22 (by decide) w1126)
theorem w1128 : Paths bank 43 25 610 7876 :=
  forget (insert (lift r86 25 (by decide) w1125)
    (single (lift r87 25 (by decide) w1127)) (by decide))
theorem w1129 : Paths bank 42 22 624 7876 :=
  onePath (lift r85 21 (by decide) w1128)
theorem w1130 : Paths bank 49 24 610 7876 :=
  forget (insert (lift r97 24 (by decide) w1125)
    (single (lift r98 24 (by decide) w1127)) (by decide))
theorem w1131 : Paths bank 48 22 624 7876 :=
  onePath (lift r96 21 (by decide) w1130)
theorem w1132 : Paths bank 16 21 639 31716 :=
  forget (insert (lift r40 20 (by decide) w1057)
    (insert (lift r38 20 (by decide) w699)
    (insert (lift r44 20 (by decide) w1129)
    (insert (lift r45 20 (by decide) w1131)
    (insert (lift r41 20 (by decide) w1059)
    (single (lift r39 20 (by decide) w1041)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1133 : Paths bank 15 19 655 31716 :=
  onePath (lift r37 18 (by decide) w1132)
theorem w1134 : Paths bank 4 22 639 31716 :=
  forget (insert (lift r6 21 (by decide) w1057)
    (insert (lift r4 21 (by decide) w699)
    (insert (lift r10 21 (by decide) w1129)
    (insert (lift r11 21 (by decide) w1131)
    (insert (lift r7 21 (by decide) w1059)
    (single (lift r5 21 (by decide) w1041)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1135 : Paths bank 21 19 655 31716 :=
  onePath (lift r56 18 (by decide) w1134)
theorem w1136 : Paths bank 61 15 523 512 :=
  forget (insert (lift r109 14 (by decide) w1045)
    (single (lift r108 14 (by decide) w1043)) (by decide))
theorem w1137 : Paths bank 60 17 539 512 :=
  onePath (lift r106 14 (by decide) w1136)
theorem w1138 : Paths bank 77 16 523 512 :=
  forget (insert (lift r122 15 (by decide) w1045)
    (single (lift r121 15 (by decide) w1043)) (by decide))
theorem w1139 : Paths bank 76 17 539 512 :=
  onePath (lift r119 15 (by decide) w1138)
theorem w1140 : Paths bank 143 17 557 1024 :=
  forget (insert (lift r144 16 (by decide) w1139)
    (single (lift r143 16 (by decide) w1137)) (by decide))
theorem w1141 : Paths bank 142 17 573 1024 :=
  onePath (lift r141 16 (by decide) w1140)
theorem w1142 : Paths bank 31 19 587 1024 :=
  onePath (lift r68 16 (by decide) w1141)
theorem w1143 : Paths bank 30 21 603 1024 :=
  onePath (lift r66 18 (by decide) w1142)
theorem w1144 : Paths bank 61 19 587 4608 :=
  forget (insert (lift r109 18 (by decide) w1053)
    (insert (lift r107 18 (by decide) w1049)
    (single (lift r108 18 (by decide) w1051)) (by decide)) (by decide))
theorem w1145 : Paths bank 60 21 603 4608 :=
  onePath (lift r106 18 (by decide) w1144)
theorem w1146 : Paths bank 77 20 587 4608 :=
  forget (insert (lift r122 19 (by decide) w1053)
    (insert (lift r120 19 (by decide) w1049)
    (single (lift r121 19 (by decide) w1051)) (by decide)) (by decide))
theorem w1147 : Paths bank 76 21 603 4608 :=
  onePath (lift r119 19 (by decide) w1146)
theorem w1148 : Paths bank 45 21 618 10240 :=
  forget (insert (lift r91 20 (by decide) w1147)
    (insert (lift r89 20 (by decide) w1143)
    (single (lift r90 20 (by decide) w1145)) (by decide)) (by decide))
theorem w1149 : Paths bank 44 22 632 10240 :=
  onePath (lift r88 20 (by decide) w1148)
theorem w1150 : Paths bank 47 20 618 10240 :=
  forget (insert (lift r95 19 (by decide) w1147)
    (insert (lift r93 19 (by decide) w1143)
    (single (lift r94 19 (by decide) w1145)) (by decide)) (by decide))
theorem w1151 : Paths bank 46 22 632 10240 :=
  onePath (lift r92 19 (by decide) w1150)
theorem w1152 : Paths bank 43 22 642 20480 :=
  forget (insert (lift r86 22 (by decide) w1149)
    (single (lift r87 22 (by decide) w1151)) (by decide))
theorem w1153 : Paths bank 42 19 656 20480 :=
  onePath (lift r85 18 (by decide) w1152)
theorem w1154 : Paths bank 49 21 642 20480 :=
  forget (insert (lift r97 21 (by decide) w1149)
    (single (lift r98 21 (by decide) w1151)) (by decide))
theorem w1155 : Paths bank 48 19 656 20480 :=
  onePath (lift r96 18 (by decide) w1154)
theorem w1156 : Paths bank 16 18 671 107128 :=
  forget (insert (lift r38 17 (by decide) w580)
    (insert (lift r44 17 (by decide) w1153)
    (insert (lift r45 17 (by decide) w1155)
    (insert (lift r41 17 (by decide) w1135)
    (single (lift r39 17 (by decide) w1133)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1157 : Paths bank 15 16 687 107128 :=
  onePath (lift r37 15 (by decide) w1156)
theorem w1158 : Paths bank 4 19 671 107128 :=
  forget (insert (lift r4 18 (by decide) w580)
    (insert (lift r10 18 (by decide) w1153)
    (insert (lift r11 18 (by decide) w1155)
    (insert (lift r7 18 (by decide) w1135)
    (single (lift r5 18 (by decide) w1133)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1159 : Paths bank 21 16 687 107128 :=
  onePath (lift r56 15 (by decide) w1158)
theorem w1160 : Paths bank 16 15 703 215418 :=
  forget (insert (lift r38 14 (by decide) w498)
    (insert (lift r41 14 (by decide) w1159)
    (single (lift r39 14 (by decide) w1157)) (by decide)) (by decide))
theorem w1161 : Paths bank 15 13 719 215418 :=
  onePath (lift r37 12 (by decide) w1160)
theorem w1162 : Paths bank 4 16 703 215418 :=
  forget (insert (lift r4 15 (by decide) w498)
    (insert (lift r7 15 (by decide) w1159)
    (single (lift r5 15 (by decide) w1157)) (by decide)) (by decide))
theorem w1163 : Paths bank 21 13 719 215418 :=
  onePath (lift r56 12 (by decide) w1162)
theorem w1164 : Paths bank 16 12 735 431316 :=
  forget (insert (lift r38 11 (by decide) w412)
    (insert (lift r41 11 (by decide) w1163)
    (single (lift r39 11 (by decide) w1161)) (by decide)) (by decide))
theorem w1165 : Paths bank 15 10 751 431316 :=
  onePath (lift r37 9 (by decide) w1164)
theorem w1166 : Paths bank 4 13 735 431316 :=
  forget (insert (lift r4 12 (by decide) w412)
    (insert (lift r7 12 (by decide) w1163)
    (single (lift r5 12 (by decide) w1161)) (by decide)) (by decide))
theorem w1167 : Paths bank 21 10 751 431316 :=
  onePath (lift r56 9 (by decide) w1166)
theorem w1168 : Paths bank 16 9 767 862824 :=
  forget (insert (lift r38 8 (by decide) w334)
    (insert (lift r41 8 (by decide) w1167)
    (single (lift r39 8 (by decide) w1165)) (by decide)) (by decide))
theorem w1169 : Paths bank 15 7 783 862824 :=
  onePath (lift r37 6 (by decide) w1168)
theorem w1170 : Paths bank 4 10 767 862824 :=
  forget (insert (lift r4 9 (by decide) w334)
    (insert (lift r7 9 (by decide) w1167)
    (single (lift r5 9 (by decide) w1165)) (by decide)) (by decide))
theorem w1171 : Paths bank 21 7 783 862824 :=
  onePath (lift r56 6 (by decide) w1170)
theorem w1172 : Paths bank 16 6 799 1725720 :=
  forget (insert (lift r38 5 (by decide) w237)
    (insert (lift r41 5 (by decide) w1171)
    (single (lift r39 5 (by decide) w1169)) (by decide)) (by decide))
theorem w1173 : Paths bank 15 4 815 1725720 :=
  onePath (lift r37 3 (by decide) w1172)
theorem w1174 : Paths bank 4 7 799 1725720 :=
  forget (insert (lift r4 6 (by decide) w237)
    (insert (lift r7 6 (by decide) w1171)
    (single (lift r5 6 (by decide) w1169)) (by decide)) (by decide))
theorem w1175 : Paths bank 21 4 815 1725720 :=
  onePath (lift r56 3 (by decide) w1174)
theorem w1176 : Paths bank 16 3 831 3451466 :=
  forget (insert (lift r38 2 (by decide) w193)
    (insert (lift r41 2 (by decide) w1175)
    (single (lift r39 2 (by decide) w1173)) (by decide)) (by decide))
theorem w1177 : Paths bank 15 1 847 3451466 :=
  onePath (lift r37 0 (by decide) w1176)
theorem w1178 : Paths bank 4 4 831 3451466 :=
  forget (insert (lift r4 3 (by decide) w193)
    (insert (lift r7 3 (by decide) w1175)
    (single (lift r5 3 (by decide) w1173)) (by decide)) (by decide))
theorem w1179 : Paths bank 21 1 847 3451466 :=
  onePath (lift r56 0 (by decide) w1178)
theorem w1180 : Paths bank 4 1 863 6902940 :=
  forget (insert (lift r4 0 (by decide) w152)
    (insert (lift r7 0 (by decide) w1179)
    (single (lift r5 0 (by decide) w1177)) (by decide)) (by decide))
theorem w1181 : Paths bank 3 0 879 6902940 :=
  onePath (lift r3 0 (by decide) w1180)
theorem w1182 : Paths bank 521 7 228 1 :=
  onePath (lift r172 6 (by decide) w1077)
theorem w1183 : Paths bank 520 8 254 1 :=
  onePath (lift r171 6 (by decide) w1182)
theorem w1184 : Paths bank 519 9 276 1 :=
  onePath (lift r170 7 (by decide) w1183)
theorem w1185 : Paths bank 518 11 297 1 :=
  onePath (lift r169 8 (by decide) w1184)
theorem w1186 : Paths bank 61 10 315 1 :=
  onePath (lift r162 9 (by decide) w1185)
theorem w1187 : Paths bank 60 12 331 1 :=
  onePath (lift r106 9 (by decide) w1186)
theorem w1188 : Paths bank 77 11 315 1 :=
  onePath (lift r164 10 (by decide) w1185)
theorem w1189 : Paths bank 76 12 331 1 :=
  onePath (lift r119 10 (by decide) w1188)
theorem w1190 : Paths bank 143 12 349 2 :=
  forget (insert (lift r144 11 (by decide) w1189)
    (single (lift r143 11 (by decide) w1187)) (by decide))
theorem w1191 : Paths bank 142 12 365 2 :=
  onePath (lift r141 11 (by decide) w1190)
theorem w1192 : Paths bank 31 14 379 2 :=
  onePath (lift r68 11 (by decide) w1191)
theorem w1193 : Paths bank 30 16 395 2 :=
  onePath (lift r66 13 (by decide) w1192)
theorem w1194 : Paths bank 386 16 412 2 :=
  onePath (lift r152 15 (by decide) w1193)
theorem w1195 : Paths bank 385 16 426 2 :=
  onePath (lift r151 14 (by decide) w1194)
theorem w1196 : Paths bank 18 18 436 2 :=
  onePath (lift r53 14 (by decide) w1195)
theorem w1197 : Paths bank 239 17 450 2 :=
  onePath (lift r145 16 (by decide) w1196)
theorem w1198 : Paths bank 37 17 465 2 :=
  onePath (lift r81 16 (by decide) w1197)
theorem w1199 : Paths bank 36 15 481 2 :=
  onePath (lift r76 14 (by decide) w1198)
theorem w1200 : Paths bank 6 16 497 2 :=
  onePath (lift r21 14 (by decide) w1199)
theorem w1201 : Paths bank 38 15 513 2 :=
  onePath (lift r82 14 (by decide) w1200)
theorem w1202 : Paths bank 37 15 529 2 :=
  onePath (lift r77 14 (by decide) w1201)
theorem w1203 : Paths bank 36 13 545 2 :=
  onePath (lift r76 12 (by decide) w1202)
theorem w1204 : Paths bank 6 14 561 2 :=
  onePath (lift r21 12 (by decide) w1203)
theorem w1205 : Paths bank 38 13 577 2 :=
  onePath (lift r82 12 (by decide) w1204)
theorem w1206 : Paths bank 37 13 593 2 :=
  onePath (lift r77 12 (by decide) w1205)
theorem w1207 : Paths bank 36 11 609 2 :=
  onePath (lift r76 10 (by decide) w1206)
theorem w1208 : Paths bank 6 12 625 2 :=
  onePath (lift r21 10 (by decide) w1207)
theorem w1209 : Paths bank 38 11 641 2 :=
  onePath (lift r82 10 (by decide) w1208)
theorem w1210 : Paths bank 37 11 657 2 :=
  onePath (lift r77 10 (by decide) w1209)
theorem w1211 : Paths bank 36 9 673 2 :=
  onePath (lift r76 8 (by decide) w1210)
theorem w1212 : Paths bank 6 10 689 2 :=
  onePath (lift r21 8 (by decide) w1211)
theorem w1213 : Paths bank 5 10 705 2 :=
  onePath (lift r17 9 (by decide) w1212)
theorem w1214 : Paths bank 61 11 347 2 :=
  forget (insert (lift r109 10 (by decide) w1189)
    (single (lift r108 10 (by decide) w1187)) (by decide))
theorem w1215 : Paths bank 60 13 363 2 :=
  onePath (lift r106 10 (by decide) w1214)
theorem w1216 : Paths bank 77 12 347 2 :=
  forget (insert (lift r122 11 (by decide) w1189)
    (single (lift r121 11 (by decide) w1187)) (by decide))
theorem w1217 : Paths bank 76 13 363 2 :=
  onePath (lift r119 11 (by decide) w1216)
theorem w1218 : Paths bank 143 13 381 4 :=
  forget (insert (lift r144 12 (by decide) w1217)
    (single (lift r143 12 (by decide) w1215)) (by decide))
theorem w1219 : Paths bank 142 13 397 4 :=
  onePath (lift r141 12 (by decide) w1218)
theorem w1220 : Paths bank 31 15 411 4 :=
  onePath (lift r68 12 (by decide) w1219)
theorem w1221 : Paths bank 30 17 427 4 :=
  onePath (lift r66 14 (by decide) w1220)
theorem w1222 : Paths bank 61 15 411 2 :=
  onePath (lift r107 14 (by decide) w1193)
theorem w1223 : Paths bank 60 17 427 2 :=
  onePath (lift r106 14 (by decide) w1222)
theorem w1224 : Paths bank 77 16 411 2 :=
  onePath (lift r120 15 (by decide) w1193)
theorem w1225 : Paths bank 76 17 427 2 :=
  onePath (lift r119 15 (by decide) w1224)
theorem w1226 : Paths bank 386 17 444 8 :=
  forget (insert (lift r154 16 (by decide) w1225)
    (insert (lift r152 16 (by decide) w1221)
    (single (lift r153 16 (by decide) w1223)) (by decide)) (by decide))
theorem w1227 : Paths bank 385 17 458 8 :=
  onePath (lift r151 15 (by decide) w1226)
theorem w1228 : Paths bank 18 19 468 8 :=
  onePath (lift r53 15 (by decide) w1227)
theorem w1229 : Paths bank 239 18 482 8 :=
  onePath (lift r145 17 (by decide) w1228)
theorem w1230 : Paths bank 37 18 497 8 :=
  onePath (lift r81 17 (by decide) w1229)
theorem w1231 : Paths bank 36 16 513 8 :=
  onePath (lift r76 15 (by decide) w1230)
theorem w1232 : Paths bank 6 17 529 8 :=
  onePath (lift r21 15 (by decide) w1231)
theorem w1233 : Paths bank 38 16 545 8 :=
  onePath (lift r82 15 (by decide) w1232)
theorem w1234 : Paths bank 37 16 561 8 :=
  onePath (lift r77 15 (by decide) w1233)
theorem w1235 : Paths bank 36 14 577 8 :=
  onePath (lift r76 13 (by decide) w1234)
theorem w1236 : Paths bank 6 15 593 8 :=
  onePath (lift r21 13 (by decide) w1235)
theorem w1237 : Paths bank 38 14 609 8 :=
  onePath (lift r82 13 (by decide) w1236)
theorem w1238 : Paths bank 37 14 625 8 :=
  onePath (lift r77 13 (by decide) w1237)
theorem w1239 : Paths bank 36 12 641 8 :=
  onePath (lift r76 11 (by decide) w1238)
theorem w1240 : Paths bank 6 13 657 8 :=
  onePath (lift r21 11 (by decide) w1239)
theorem w1241 : Paths bank 5 13 673 8 :=
  onePath (lift r17 12 (by decide) w1240)
theorem w1242 : Paths bank 143 16 413 2 :=
  onePath (lift r142 15 (by decide) w1193)
theorem w1243 : Paths bank 142 16 429 2 :=
  onePath (lift r141 15 (by decide) w1242)
theorem w1244 : Paths bank 83 18 444 2 :=
  onePath (lift r127 15 (by decide) w1243)
theorem w1245 : Paths bank 82 21 458 2 :=
  onePath (lift r125 17 (by decide) w1244)
theorem w1246 : Paths bank 81 21 468 2 :=
  onePath (lift r124 19 (by decide) w1245)
theorem w1247 : Paths bank 80 19 482 2 :=
  onePath (lift r123 18 (by decide) w1246)
theorem w1248 : Paths bank 6 20 497 2 :=
  onePath (lift r23 18 (by decide) w1247)
theorem w1249 : Paths bank 38 19 513 2 :=
  onePath (lift r82 18 (by decide) w1248)
theorem w1250 : Paths bank 61 12 379 4 :=
  forget (insert (lift r109 11 (by decide) w1217)
    (single (lift r108 11 (by decide) w1215)) (by decide))
theorem w1251 : Paths bank 60 14 395 4 :=
  onePath (lift r106 11 (by decide) w1250)
theorem w1252 : Paths bank 77 13 379 4 :=
  forget (insert (lift r122 12 (by decide) w1217)
    (single (lift r121 12 (by decide) w1215)) (by decide))
theorem w1253 : Paths bank 76 14 395 4 :=
  onePath (lift r119 12 (by decide) w1252)
theorem w1254 : Paths bank 143 14 413 8 :=
  forget (insert (lift r144 13 (by decide) w1253)
    (single (lift r143 13 (by decide) w1251)) (by decide))
theorem w1255 : Paths bank 142 14 429 8 :=
  onePath (lift r141 13 (by decide) w1254)
theorem w1256 : Paths bank 31 16 443 8 :=
  onePath (lift r68 13 (by decide) w1255)
theorem w1257 : Paths bank 30 18 459 8 :=
  onePath (lift r66 15 (by decide) w1256)
theorem w1258 : Paths bank 61 16 443 8 :=
  forget (insert (lift r109 15 (by decide) w1225)
    (insert (lift r107 15 (by decide) w1221)
    (single (lift r108 15 (by decide) w1223)) (by decide)) (by decide))
theorem w1259 : Paths bank 60 18 459 8 :=
  onePath (lift r106 15 (by decide) w1258)
theorem w1260 : Paths bank 77 17 443 8 :=
  forget (insert (lift r122 16 (by decide) w1225)
    (insert (lift r120 16 (by decide) w1221)
    (single (lift r121 16 (by decide) w1223)) (by decide)) (by decide))
theorem w1261 : Paths bank 76 18 459 8 :=
  onePath (lift r119 16 (by decide) w1260)
theorem w1262 : Paths bank 386 18 476 24 :=
  forget (insert (lift r154 17 (by decide) w1261)
    (insert (lift r152 17 (by decide) w1257)
    (single (lift r153 17 (by decide) w1259)) (by decide)) (by decide))
theorem w1263 : Paths bank 385 18 490 24 :=
  onePath (lift r151 16 (by decide) w1262)
theorem w1264 : Paths bank 18 20 500 24 :=
  onePath (lift r53 16 (by decide) w1263)
theorem w1265 : Paths bank 239 19 514 24 :=
  onePath (lift r145 18 (by decide) w1264)
theorem w1266 : Paths bank 37 19 529 26 :=
  forget (insert (lift r81 18 (by decide) w1265)
    (single (lift r77 18 (by decide) w1249)) (by decide))
theorem w1267 : Paths bank 36 17 545 26 :=
  onePath (lift r76 16 (by decide) w1266)
theorem w1268 : Paths bank 6 18 561 26 :=
  onePath (lift r21 16 (by decide) w1267)
theorem w1269 : Paths bank 38 17 577 26 :=
  onePath (lift r82 16 (by decide) w1268)
theorem w1270 : Paths bank 37 17 593 26 :=
  onePath (lift r77 16 (by decide) w1269)
theorem w1271 : Paths bank 36 15 609 26 :=
  onePath (lift r76 14 (by decide) w1270)
theorem w1272 : Paths bank 6 16 625 26 :=
  onePath (lift r21 14 (by decide) w1271)
theorem w1273 : Paths bank 5 16 641 26 :=
  onePath (lift r17 15 (by decide) w1272)
theorem w1274 : Paths bank 143 17 445 8 :=
  forget (insert (lift r144 16 (by decide) w1225)
    (insert (lift r142 16 (by decide) w1221)
    (single (lift r143 16 (by decide) w1223)) (by decide)) (by decide))
theorem w1275 : Paths bank 142 17 461 8 :=
  onePath (lift r141 16 (by decide) w1274)
theorem w1276 : Paths bank 83 19 476 8 :=
  onePath (lift r127 16 (by decide) w1275)
theorem w1277 : Paths bank 82 22 490 8 :=
  onePath (lift r125 18 (by decide) w1276)
theorem w1278 : Paths bank 81 22 500 8 :=
  onePath (lift r124 20 (by decide) w1277)
theorem w1279 : Paths bank 80 20 514 8 :=
  onePath (lift r123 19 (by decide) w1278)
theorem w1280 : Paths bank 6 21 529 8 :=
  onePath (lift r23 19 (by decide) w1279)
theorem w1281 : Paths bank 38 20 545 8 :=
  onePath (lift r82 19 (by decide) w1280)
theorem w1282 : Paths bank 61 13 411 8 :=
  forget (insert (lift r109 12 (by decide) w1253)
    (single (lift r108 12 (by decide) w1251)) (by decide))
theorem w1283 : Paths bank 60 15 427 8 :=
  onePath (lift r106 12 (by decide) w1282)
theorem w1284 : Paths bank 77 14 411 8 :=
  forget (insert (lift r122 13 (by decide) w1253)
    (single (lift r121 13 (by decide) w1251)) (by decide))
theorem w1285 : Paths bank 76 15 427 8 :=
  onePath (lift r119 13 (by decide) w1284)
theorem w1286 : Paths bank 143 15 445 16 :=
  forget (insert (lift r144 14 (by decide) w1285)
    (single (lift r143 14 (by decide) w1283)) (by decide))
theorem w1287 : Paths bank 142 15 461 16 :=
  onePath (lift r141 14 (by decide) w1286)
theorem w1288 : Paths bank 31 17 475 16 :=
  onePath (lift r68 14 (by decide) w1287)
theorem w1289 : Paths bank 30 19 491 16 :=
  onePath (lift r66 16 (by decide) w1288)
theorem w1290 : Paths bank 61 17 475 24 :=
  forget (insert (lift r109 16 (by decide) w1261)
    (insert (lift r107 16 (by decide) w1257)
    (single (lift r108 16 (by decide) w1259)) (by decide)) (by decide))
theorem w1291 : Paths bank 60 19 491 24 :=
  onePath (lift r106 16 (by decide) w1290)
theorem w1292 : Paths bank 77 18 475 24 :=
  forget (insert (lift r122 17 (by decide) w1261)
    (insert (lift r120 17 (by decide) w1257)
    (single (lift r121 17 (by decide) w1259)) (by decide)) (by decide))
theorem w1293 : Paths bank 76 19 491 24 :=
  onePath (lift r119 17 (by decide) w1292)
theorem w1294 : Paths bank 386 19 508 64 :=
  forget (insert (lift r154 18 (by decide) w1293)
    (insert (lift r152 18 (by decide) w1289)
    (single (lift r153 18 (by decide) w1291)) (by decide)) (by decide))
theorem w1295 : Paths bank 385 19 522 64 :=
  onePath (lift r151 17 (by decide) w1294)
theorem w1296 : Paths bank 18 21 532 64 :=
  onePath (lift r53 17 (by decide) w1295)
theorem w1297 : Paths bank 239 20 546 64 :=
  onePath (lift r145 19 (by decide) w1296)
theorem w1298 : Paths bank 37 20 561 72 :=
  forget (insert (lift r81 19 (by decide) w1297)
    (single (lift r77 19 (by decide) w1281)) (by decide))
theorem w1299 : Paths bank 36 18 577 72 :=
  onePath (lift r76 17 (by decide) w1298)
theorem w1300 : Paths bank 6 19 593 72 :=
  onePath (lift r21 17 (by decide) w1299)
theorem w1301 : Paths bank 5 19 609 72 :=
  onePath (lift r17 18 (by decide) w1300)
theorem w1302 : Paths bank 69 18 445 2 :=
  onePath (lift r111 15 (by decide) w1243)
theorem w1303 : Paths bank 9 21 461 2 :=
  onePath (lift r31 17 (by decide) w1302)
theorem w1304 : Paths bank 20 21 476 2 :=
  onePath (lift r55 20 (by decide) w1303)
theorem w1305 : Paths bank 19 23 490 2 :=
  onePath (lift r54 20 (by decide) w1304)
theorem w1306 : Paths bank 69 14 381 2 :=
  onePath (lift r111 11 (by decide) w1191)
theorem w1307 : Paths bank 9 17 397 2 :=
  onePath (lift r31 13 (by decide) w1306)
theorem w1308 : Paths bank 33 17 413 2 :=
  onePath (lift r70 16 (by decide) w1307)
theorem w1309 : Paths bank 32 19 429 2 :=
  onePath (lift r69 16 (by decide) w1308)
theorem w1310 : Paths bank 525 9 208 1 :=
  onePath (lift r176 8 (by decide) w259)
theorem w1311 : Paths bank 524 10 228 1 :=
  onePath (lift r175 8 (by decide) w1310)
theorem w1312 : Paths bank 523 11 248 1 :=
  onePath (lift r174 9 (by decide) w1311)
theorem w1313 : Paths bank 522 13 268 1 :=
  onePath (lift r173 10 (by decide) w1312)
theorem w1314 : Paths bank 521 13 292 1 :=
  onePath (lift r172 12 (by decide) w1313)
theorem w1315 : Paths bank 520 14 318 1 :=
  onePath (lift r171 12 (by decide) w1314)
theorem w1316 : Paths bank 519 15 340 1 :=
  onePath (lift r170 13 (by decide) w1315)
theorem w1317 : Paths bank 518 17 361 1 :=
  onePath (lift r169 14 (by decide) w1316)
theorem w1318 : Paths bank 61 16 379 1 :=
  onePath (lift r162 15 (by decide) w1317)
theorem w1319 : Paths bank 60 18 395 1 :=
  onePath (lift r106 15 (by decide) w1318)
theorem w1320 : Paths bank 77 17 379 1 :=
  onePath (lift r164 16 (by decide) w1317)
theorem w1321 : Paths bank 76 18 395 1 :=
  onePath (lift r119 16 (by decide) w1320)
theorem w1322 : Paths bank 143 18 413 2 :=
  forget (insert (lift r144 17 (by decide) w1321)
    (single (lift r143 17 (by decide) w1319)) (by decide))
theorem w1323 : Paths bank 142 18 429 2 :=
  onePath (lift r141 17 (by decide) w1322)
theorem w1324 : Paths bank 31 20 443 4 :=
  forget (insert (lift r67 18 (by decide) w1309)
    (single (lift r68 17 (by decide) w1323)) (by decide))
theorem w1325 : Paths bank 30 22 459 4 :=
  onePath (lift r66 19 (by decide) w1324)
theorem w1326 : Paths bank 525 13 272 1 :=
  onePath (lift r176 12 (by decide) w280)
theorem w1327 : Paths bank 524 14 292 1 :=
  onePath (lift r175 12 (by decide) w1326)
theorem w1328 : Paths bank 523 15 312 1 :=
  onePath (lift r174 13 (by decide) w1327)
theorem w1329 : Paths bank 522 17 332 1 :=
  onePath (lift r173 14 (by decide) w1328)
theorem w1330 : Paths bank 521 17 356 1 :=
  onePath (lift r172 16 (by decide) w1329)
theorem w1331 : Paths bank 520 18 382 1 :=
  onePath (lift r171 16 (by decide) w1330)
theorem w1332 : Paths bank 519 19 404 1 :=
  onePath (lift r170 17 (by decide) w1331)
theorem w1333 : Paths bank 518 21 425 1 :=
  onePath (lift r169 18 (by decide) w1332)
theorem w1334 : Paths bank 61 20 443 1 :=
  onePath (lift r162 19 (by decide) w1333)
theorem w1335 : Paths bank 60 22 459 1 :=
  onePath (lift r106 19 (by decide) w1334)
theorem w1336 : Paths bank 77 21 443 1 :=
  onePath (lift r164 20 (by decide) w1333)
theorem w1337 : Paths bank 76 22 459 1 :=
  onePath (lift r119 20 (by decide) w1336)
theorem w1338 : Paths bank 386 22 476 6 :=
  forget (insert (lift r154 21 (by decide) w1337)
    (insert (lift r152 21 (by decide) w1325)
    (single (lift r153 21 (by decide) w1335)) (by decide)) (by decide))
theorem w1339 : Paths bank 385 22 490 6 :=
  onePath (lift r151 20 (by decide) w1338)
theorem w1340 : Paths bank 18 24 500 8 :=
  forget (insert (lift r52 21 (by decide) w1305)
    (single (lift r53 20 (by decide) w1339)) (by decide))
theorem w1341 : Paths bank 239 23 514 8 :=
  onePath (lift r145 22 (by decide) w1340)
theorem w1342 : Paths bank 37 23 529 8 :=
  onePath (lift r81 22 (by decide) w1341)
theorem w1343 : Paths bank 36 21 545 8 :=
  onePath (lift r76 20 (by decide) w1342)
theorem w1344 : Paths bank 143 18 477 24 :=
  forget (insert (lift r144 17 (by decide) w1261)
    (insert (lift r142 17 (by decide) w1257)
    (single (lift r143 17 (by decide) w1259)) (by decide)) (by decide))
theorem w1345 : Paths bank 142 18 493 24 :=
  onePath (lift r141 17 (by decide) w1344)
theorem w1346 : Paths bank 83 20 508 24 :=
  onePath (lift r127 17 (by decide) w1345)
theorem w1347 : Paths bank 82 23 522 24 :=
  onePath (lift r125 19 (by decide) w1346)
theorem w1348 : Paths bank 81 23 532 24 :=
  onePath (lift r124 21 (by decide) w1347)
theorem w1349 : Paths bank 80 21 546 24 :=
  onePath (lift r123 20 (by decide) w1348)
theorem w1350 : Paths bank 6 22 561 32 :=
  forget (insert (lift r23 20 (by decide) w1349)
    (single (lift r21 20 (by decide) w1343)) (by decide))
theorem w1351 : Paths bank 5 22 577 32 :=
  onePath (lift r17 21 (by decide) w1350)
theorem w1352 : Paths bank 69 19 477 8 :=
  onePath (lift r111 16 (by decide) w1275)
theorem w1353 : Paths bank 9 22 493 8 :=
  onePath (lift r31 18 (by decide) w1352)
theorem w1354 : Paths bank 20 22 508 8 :=
  onePath (lift r55 21 (by decide) w1353)
theorem w1355 : Paths bank 19 24 522 8 :=
  onePath (lift r54 21 (by decide) w1354)
theorem w1356 : Paths bank 69 15 413 4 :=
  onePath (lift r111 12 (by decide) w1219)
theorem w1357 : Paths bank 9 18 429 4 :=
  onePath (lift r31 14 (by decide) w1356)
theorem w1358 : Paths bank 33 18 445 4 :=
  onePath (lift r70 17 (by decide) w1357)
theorem w1359 : Paths bank 32 20 461 4 :=
  onePath (lift r69 17 (by decide) w1358)
theorem w1360 : Paths bank 61 17 411 2 :=
  forget (insert (lift r109 16 (by decide) w1321)
    (single (lift r108 16 (by decide) w1319)) (by decide))
theorem w1361 : Paths bank 60 19 427 2 :=
  onePath (lift r106 16 (by decide) w1360)
theorem w1362 : Paths bank 77 18 411 2 :=
  forget (insert (lift r122 17 (by decide) w1321)
    (single (lift r121 17 (by decide) w1319)) (by decide))
theorem w1363 : Paths bank 76 19 427 2 :=
  onePath (lift r119 17 (by decide) w1362)
theorem w1364 : Paths bank 143 19 445 4 :=
  forget (insert (lift r144 18 (by decide) w1363)
    (single (lift r143 18 (by decide) w1361)) (by decide))
theorem w1365 : Paths bank 142 19 461 4 :=
  onePath (lift r141 18 (by decide) w1364)
theorem w1366 : Paths bank 31 21 475 8 :=
  forget (insert (lift r67 19 (by decide) w1359)
    (single (lift r68 18 (by decide) w1365)) (by decide))
theorem w1367 : Paths bank 30 23 491 8 :=
  onePath (lift r66 20 (by decide) w1366)
theorem w1368 : Paths bank 525 14 304 2 :=
  onePath (lift r176 13 (by decide) w362)
theorem w1369 : Paths bank 524 15 324 2 :=
  onePath (lift r175 13 (by decide) w1368)
theorem w1370 : Paths bank 523 16 344 2 :=
  onePath (lift r174 14 (by decide) w1369)
theorem w1371 : Paths bank 522 18 364 2 :=
  onePath (lift r173 15 (by decide) w1370)
theorem w1372 : Paths bank 521 18 388 2 :=
  onePath (lift r172 17 (by decide) w1371)
theorem w1373 : Paths bank 520 19 414 2 :=
  onePath (lift r171 17 (by decide) w1372)
theorem w1374 : Paths bank 519 20 436 2 :=
  onePath (lift r170 18 (by decide) w1373)
theorem w1375 : Paths bank 518 22 457 2 :=
  onePath (lift r169 19 (by decide) w1374)
theorem w1376 : Paths bank 61 21 475 8 :=
  forget (insert (lift r109 20 (by decide) w1337)
    (insert (lift r107 20 (by decide) w1325)
    (insert (lift r108 20 (by decide) w1335)
    (single (lift r162 20 (by decide) w1375)) (by decide)) (by decide)) (by decide))
theorem w1377 : Paths bank 60 23 491 8 :=
  onePath (lift r106 20 (by decide) w1376)
theorem w1378 : Paths bank 77 22 475 8 :=
  forget (insert (lift r122 21 (by decide) w1337)
    (insert (lift r120 21 (by decide) w1325)
    (insert (lift r121 21 (by decide) w1335)
    (single (lift r164 21 (by decide) w1375)) (by decide)) (by decide)) (by decide))
theorem w1379 : Paths bank 76 23 491 8 :=
  onePath (lift r119 21 (by decide) w1378)
theorem w1380 : Paths bank 386 23 508 24 :=
  forget (insert (lift r154 22 (by decide) w1379)
    (insert (lift r152 22 (by decide) w1367)
    (single (lift r153 22 (by decide) w1377)) (by decide)) (by decide))
theorem w1381 : Paths bank 385 23 522 24 :=
  onePath (lift r151 21 (by decide) w1380)
theorem w1382 : Paths bank 18 25 532 32 :=
  forget (insert (lift r52 22 (by decide) w1355)
    (single (lift r53 21 (by decide) w1381)) (by decide))
theorem w1383 : Paths bank 17 25 546 32 :=
  onePath (lift r51 23 (by decide) w1382)
theorem w1384 : Paths bank 525 19 336 2 :=
  onePath (lift r176 18 (by decide) w623)
theorem w1385 : Paths bank 524 20 356 2 :=
  onePath (lift r175 18 (by decide) w1384)
theorem w1386 : Paths bank 523 21 376 2 :=
  onePath (lift r174 19 (by decide) w1385)
theorem w1387 : Paths bank 522 23 396 2 :=
  onePath (lift r173 20 (by decide) w1386)
theorem w1388 : Paths bank 521 23 420 2 :=
  onePath (lift r172 22 (by decide) w1387)
theorem w1389 : Paths bank 520 24 446 2 :=
  onePath (lift r171 22 (by decide) w1388)
theorem w1390 : Paths bank 519 25 468 2 :=
  onePath (lift r170 23 (by decide) w1389)
theorem w1391 : Paths bank 518 27 489 2 :=
  onePath (lift r169 24 (by decide) w1390)
theorem w1392 : Paths bank 45 27 506 2 :=
  onePath (lift r159 26 (by decide) w1391)
theorem w1393 : Paths bank 44 28 520 2 :=
  onePath (lift r88 26 (by decide) w1392)
theorem w1394 : Paths bank 47 26 506 2 :=
  onePath (lift r160 25 (by decide) w1391)
theorem w1395 : Paths bank 46 28 520 2 :=
  onePath (lift r92 25 (by decide) w1394)
theorem w1396 : Paths bank 43 28 530 4 :=
  forget (insert (lift r86 28 (by decide) w1393)
    (single (lift r87 28 (by decide) w1395)) (by decide))
theorem w1397 : Paths bank 42 25 544 4 :=
  onePath (lift r85 24 (by decide) w1396)
theorem w1398 : Paths bank 49 27 530 4 :=
  forget (insert (lift r97 27 (by decide) w1393)
    (single (lift r98 27 (by decide) w1395)) (by decide))
theorem w1399 : Paths bank 48 25 544 4 :=
  onePath (lift r96 24 (by decide) w1398)
theorem w1400 : Paths bank 16 24 559 40 :=
  forget (insert (lift r40 23 (by decide) w1383)
    (insert (lift r44 23 (by decide) w1397)
    (single (lift r45 23 (by decide) w1399)) (by decide)) (by decide))
theorem w1401 : Paths bank 15 22 575 40 :=
  onePath (lift r37 21 (by decide) w1400)
theorem w1402 : Paths bank 61 14 443 16 :=
  forget (insert (lift r109 13 (by decide) w1285)
    (single (lift r108 13 (by decide) w1283)) (by decide))
theorem w1403 : Paths bank 60 16 459 16 :=
  onePath (lift r106 13 (by decide) w1402)
theorem w1404 : Paths bank 77 15 443 16 :=
  forget (insert (lift r122 14 (by decide) w1285)
    (single (lift r121 14 (by decide) w1283)) (by decide))
theorem w1405 : Paths bank 76 16 459 16 :=
  onePath (lift r119 14 (by decide) w1404)
theorem w1406 : Paths bank 143 16 477 32 :=
  forget (insert (lift r144 15 (by decide) w1405)
    (single (lift r143 15 (by decide) w1403)) (by decide))
theorem w1407 : Paths bank 142 16 493 32 :=
  onePath (lift r141 15 (by decide) w1406)
theorem w1408 : Paths bank 31 18 507 32 :=
  onePath (lift r68 15 (by decide) w1407)
theorem w1409 : Paths bank 30 20 523 32 :=
  onePath (lift r66 17 (by decide) w1408)
theorem w1410 : Paths bank 61 18 507 64 :=
  forget (insert (lift r109 17 (by decide) w1293)
    (insert (lift r107 17 (by decide) w1289)
    (single (lift r108 17 (by decide) w1291)) (by decide)) (by decide))
theorem w1411 : Paths bank 60 20 523 64 :=
  onePath (lift r106 17 (by decide) w1410)
theorem w1412 : Paths bank 77 19 507 64 :=
  forget (insert (lift r122 18 (by decide) w1293)
    (insert (lift r120 18 (by decide) w1289)
    (single (lift r121 18 (by decide) w1291)) (by decide)) (by decide))
theorem w1413 : Paths bank 76 20 523 64 :=
  onePath (lift r119 18 (by decide) w1412)
theorem w1414 : Paths bank 386 20 540 160 :=
  forget (insert (lift r154 19 (by decide) w1413)
    (insert (lift r152 19 (by decide) w1409)
    (single (lift r153 19 (by decide) w1411)) (by decide)) (by decide))
theorem w1415 : Paths bank 385 20 554 160 :=
  onePath (lift r151 18 (by decide) w1414)
theorem w1416 : Paths bank 18 22 564 160 :=
  onePath (lift r53 18 (by decide) w1415)
theorem w1417 : Paths bank 17 22 578 160 :=
  onePath (lift r51 20 (by decide) w1416)
theorem w1418 : Paths bank 4 25 559 40 :=
  forget (insert (lift r6 24 (by decide) w1383)
    (insert (lift r10 24 (by decide) w1397)
    (single (lift r11 24 (by decide) w1399)) (by decide)) (by decide))
theorem w1419 : Paths bank 21 22 575 40 :=
  onePath (lift r56 21 (by decide) w1418)
theorem w1420 : Paths bank 69 16 445 8 :=
  onePath (lift r111 13 (by decide) w1255)
theorem w1421 : Paths bank 9 19 461 8 :=
  onePath (lift r31 15 (by decide) w1420)
theorem w1422 : Paths bank 33 19 477 8 :=
  onePath (lift r70 18 (by decide) w1421)
theorem w1423 : Paths bank 32 21 493 8 :=
  onePath (lift r69 18 (by decide) w1422)
theorem w1424 : Paths bank 31 18 443 2 :=
  onePath (lift r68 15 (by decide) w1243)
theorem w1425 : Paths bank 30 20 459 2 :=
  onePath (lift r66 17 (by decide) w1424)
theorem w1426 : Paths bank 61 18 443 4 :=
  forget (insert (lift r109 17 (by decide) w1363)
    (single (lift r108 17 (by decide) w1361)) (by decide))
theorem w1427 : Paths bank 60 20 459 4 :=
  onePath (lift r106 17 (by decide) w1426)
theorem w1428 : Paths bank 77 19 443 4 :=
  forget (insert (lift r122 18 (by decide) w1363)
    (single (lift r121 18 (by decide) w1361)) (by decide))
theorem w1429 : Paths bank 76 20 459 4 :=
  onePath (lift r119 18 (by decide) w1428)
theorem w1430 : Paths bank 143 20 477 10 :=
  forget (insert (lift r144 19 (by decide) w1429)
    (insert (lift r142 19 (by decide) w1425)
    (single (lift r143 19 (by decide) w1427)) (by decide)) (by decide))
theorem w1431 : Paths bank 142 20 493 10 :=
  onePath (lift r141 19 (by decide) w1430)
theorem w1432 : Paths bank 31 22 507 18 :=
  forget (insert (lift r67 20 (by decide) w1423)
    (single (lift r68 19 (by decide) w1431)) (by decide))
theorem w1433 : Paths bank 30 24 523 18 :=
  onePath (lift r66 21 (by decide) w1432)
theorem w1434 : Paths bank 525 15 336 4 :=
  onePath (lift r176 14 (by decide) w452)
theorem w1435 : Paths bank 524 16 356 4 :=
  onePath (lift r175 14 (by decide) w1434)
theorem w1436 : Paths bank 523 17 376 4 :=
  onePath (lift r174 15 (by decide) w1435)
theorem w1437 : Paths bank 522 19 396 4 :=
  onePath (lift r173 16 (by decide) w1436)
theorem w1438 : Paths bank 521 19 420 4 :=
  onePath (lift r172 18 (by decide) w1437)
theorem w1439 : Paths bank 520 20 446 4 :=
  onePath (lift r171 18 (by decide) w1438)
theorem w1440 : Paths bank 519 21 468 4 :=
  onePath (lift r170 19 (by decide) w1439)
theorem w1441 : Paths bank 518 23 489 4 :=
  onePath (lift r169 20 (by decide) w1440)
theorem w1442 : Paths bank 61 22 507 28 :=
  forget (insert (lift r109 21 (by decide) w1379)
    (insert (lift r107 21 (by decide) w1367)
    (insert (lift r108 21 (by decide) w1377)
    (single (lift r162 21 (by decide) w1441)) (by decide)) (by decide)) (by decide))
theorem w1443 : Paths bank 60 24 523 28 :=
  onePath (lift r106 21 (by decide) w1442)
theorem w1444 : Paths bank 77 23 507 28 :=
  forget (insert (lift r122 22 (by decide) w1379)
    (insert (lift r120 22 (by decide) w1367)
    (insert (lift r121 22 (by decide) w1377)
    (single (lift r164 22 (by decide) w1441)) (by decide)) (by decide)) (by decide))
theorem w1445 : Paths bank 76 24 523 28 :=
  onePath (lift r119 22 (by decide) w1444)
theorem w1446 : Paths bank 525 16 368 8 :=
  onePath (lift r176 15 (by decide) w538)
theorem w1447 : Paths bank 524 17 388 8 :=
  onePath (lift r175 15 (by decide) w1446)
theorem w1448 : Paths bank 523 18 408 8 :=
  onePath (lift r174 16 (by decide) w1447)
theorem w1449 : Paths bank 522 20 428 8 :=
  onePath (lift r173 17 (by decide) w1448)
theorem w1450 : Paths bank 521 20 452 8 :=
  onePath (lift r172 19 (by decide) w1449)
theorem w1451 : Paths bank 520 21 478 8 :=
  onePath (lift r171 19 (by decide) w1450)
theorem w1452 : Paths bank 519 22 500 8 :=
  onePath (lift r170 20 (by decide) w1451)
theorem w1453 : Paths bank 518 24 521 8 :=
  onePath (lift r169 21 (by decide) w1452)
theorem w1454 : Paths bank 45 24 538 82 :=
  forget (insert (lift r91 23 (by decide) w1445)
    (insert (lift r89 23 (by decide) w1433)
    (insert (lift r90 23 (by decide) w1443)
    (single (lift r159 23 (by decide) w1453)) (by decide)) (by decide)) (by decide))
theorem w1455 : Paths bank 44 25 552 82 :=
  onePath (lift r88 23 (by decide) w1454)
theorem w1456 : Paths bank 47 23 538 82 :=
  forget (insert (lift r95 22 (by decide) w1445)
    (insert (lift r93 22 (by decide) w1433)
    (insert (lift r94 22 (by decide) w1443)
    (single (lift r160 22 (by decide) w1453)) (by decide)) (by decide)) (by decide))
theorem w1457 : Paths bank 46 25 552 82 :=
  onePath (lift r92 22 (by decide) w1456)
theorem w1458 : Paths bank 43 25 562 164 :=
  forget (insert (lift r86 25 (by decide) w1455)
    (single (lift r87 25 (by decide) w1457)) (by decide))
theorem w1459 : Paths bank 42 22 576 164 :=
  onePath (lift r85 21 (by decide) w1458)
theorem w1460 : Paths bank 49 24 562 164 :=
  forget (insert (lift r97 24 (by decide) w1455)
    (single (lift r98 24 (by decide) w1457)) (by decide))
theorem w1461 : Paths bank 48 22 576 164 :=
  onePath (lift r96 21 (by decide) w1460)
theorem w1462 : Paths bank 16 21 591 600 :=
  forget (insert (lift r40 20 (by decide) w1417)
    (insert (lift r38 20 (by decide) w1351)
    (insert (lift r44 20 (by decide) w1459)
    (insert (lift r45 20 (by decide) w1461)
    (insert (lift r41 20 (by decide) w1419)
    (single (lift r39 20 (by decide) w1401)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1463 : Paths bank 15 19 607 600 :=
  onePath (lift r37 18 (by decide) w1462)
theorem w1464 : Paths bank 4 22 591 600 :=
  forget (insert (lift r6 21 (by decide) w1417)
    (insert (lift r4 21 (by decide) w1351)
    (insert (lift r10 21 (by decide) w1459)
    (insert (lift r11 21 (by decide) w1461)
    (insert (lift r7 21 (by decide) w1419)
    (single (lift r5 21 (by decide) w1401)) (by decide)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1465 : Paths bank 21 19 607 600 :=
  onePath (lift r56 18 (by decide) w1464)
theorem w1466 : Paths bank 61 15 475 32 :=
  forget (insert (lift r109 14 (by decide) w1405)
    (single (lift r108 14 (by decide) w1403)) (by decide))
theorem w1467 : Paths bank 60 17 491 32 :=
  onePath (lift r106 14 (by decide) w1466)
theorem w1468 : Paths bank 77 16 475 32 :=
  forget (insert (lift r122 15 (by decide) w1405)
    (single (lift r121 15 (by decide) w1403)) (by decide))
theorem w1469 : Paths bank 76 17 491 32 :=
  onePath (lift r119 15 (by decide) w1468)
theorem w1470 : Paths bank 143 17 509 64 :=
  forget (insert (lift r144 16 (by decide) w1469)
    (single (lift r143 16 (by decide) w1467)) (by decide))
theorem w1471 : Paths bank 142 17 525 64 :=
  onePath (lift r141 16 (by decide) w1470)
theorem w1472 : Paths bank 31 19 539 64 :=
  onePath (lift r68 16 (by decide) w1471)
theorem w1473 : Paths bank 30 21 555 64 :=
  onePath (lift r66 18 (by decide) w1472)
theorem w1474 : Paths bank 61 19 539 160 :=
  forget (insert (lift r109 18 (by decide) w1413)
    (insert (lift r107 18 (by decide) w1409)
    (single (lift r108 18 (by decide) w1411)) (by decide)) (by decide))
theorem w1475 : Paths bank 60 21 555 160 :=
  onePath (lift r106 18 (by decide) w1474)
theorem w1476 : Paths bank 77 20 539 160 :=
  forget (insert (lift r122 19 (by decide) w1413)
    (insert (lift r120 19 (by decide) w1409)
    (single (lift r121 19 (by decide) w1411)) (by decide)) (by decide))
theorem w1477 : Paths bank 76 21 555 160 :=
  onePath (lift r119 19 (by decide) w1476)
theorem w1478 : Paths bank 45 21 570 384 :=
  forget (insert (lift r91 20 (by decide) w1477)
    (insert (lift r89 20 (by decide) w1473)
    (single (lift r90 20 (by decide) w1475)) (by decide)) (by decide))
theorem w1479 : Paths bank 44 22 584 384 :=
  onePath (lift r88 20 (by decide) w1478)
theorem w1480 : Paths bank 47 20 570 384 :=
  forget (insert (lift r95 19 (by decide) w1477)
    (insert (lift r93 19 (by decide) w1473)
    (single (lift r94 19 (by decide) w1475)) (by decide)) (by decide))
theorem w1481 : Paths bank 46 22 584 384 :=
  onePath (lift r92 19 (by decide) w1480)
theorem w1482 : Paths bank 43 22 594 768 :=
  forget (insert (lift r86 22 (by decide) w1479)
    (single (lift r87 22 (by decide) w1481)) (by decide))
theorem w1483 : Paths bank 42 19 608 768 :=
  onePath (lift r85 18 (by decide) w1482)
theorem w1484 : Paths bank 49 21 594 768 :=
  forget (insert (lift r97 21 (by decide) w1479)
    (single (lift r98 21 (by decide) w1481)) (by decide))
theorem w1485 : Paths bank 48 19 608 768 :=
  onePath (lift r96 18 (by decide) w1484)
theorem w1486 : Paths bank 16 18 623 2808 :=
  forget (insert (lift r38 17 (by decide) w1301)
    (insert (lift r44 17 (by decide) w1483)
    (insert (lift r45 17 (by decide) w1485)
    (insert (lift r41 17 (by decide) w1465)
    (single (lift r39 17 (by decide) w1463)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1487 : Paths bank 15 16 639 2808 :=
  onePath (lift r37 15 (by decide) w1486)
theorem w1488 : Paths bank 4 19 623 2808 :=
  forget (insert (lift r4 18 (by decide) w1301)
    (insert (lift r10 18 (by decide) w1483)
    (insert (lift r11 18 (by decide) w1485)
    (insert (lift r7 18 (by decide) w1465)
    (single (lift r5 18 (by decide) w1463)) (by decide)) (by decide)) (by decide)) (by decide))
theorem w1489 : Paths bank 21 16 639 2808 :=
  onePath (lift r56 15 (by decide) w1488)
theorem w1490 : Paths bank 16 15 655 5642 :=
  forget (insert (lift r38 14 (by decide) w1273)
    (insert (lift r41 14 (by decide) w1489)
    (single (lift r39 14 (by decide) w1487)) (by decide)) (by decide))
theorem w1491 : Paths bank 15 13 671 5642 :=
  onePath (lift r37 12 (by decide) w1490)
theorem w1492 : Paths bank 4 16 655 5642 :=
  forget (insert (lift r4 15 (by decide) w1273)
    (insert (lift r7 15 (by decide) w1489)
    (single (lift r5 15 (by decide) w1487)) (by decide)) (by decide))
theorem w1493 : Paths bank 21 13 671 5642 :=
  onePath (lift r56 12 (by decide) w1492)
theorem w1494 : Paths bank 16 12 687 11292 :=
  forget (insert (lift r38 11 (by decide) w1241)
    (insert (lift r41 11 (by decide) w1493)
    (single (lift r39 11 (by decide) w1491)) (by decide)) (by decide))
theorem w1495 : Paths bank 15 10 703 11292 :=
  onePath (lift r37 9 (by decide) w1494)
theorem w1496 : Paths bank 4 13 687 11292 :=
  forget (insert (lift r4 12 (by decide) w1241)
    (insert (lift r7 12 (by decide) w1493)
    (single (lift r5 12 (by decide) w1491)) (by decide)) (by decide))
theorem w1497 : Paths bank 21 10 703 11292 :=
  onePath (lift r56 9 (by decide) w1496)
theorem w1498 : Paths bank 16 9 719 22586 :=
  forget (insert (lift r38 8 (by decide) w1213)
    (insert (lift r41 8 (by decide) w1497)
    (single (lift r39 8 (by decide) w1495)) (by decide)) (by decide))
theorem w1499 : Paths bank 15 7 735 22586 :=
  onePath (lift r37 6 (by decide) w1498)
theorem w1500 : Paths bank 4 10 719 22586 :=
  forget (insert (lift r4 9 (by decide) w1213)
    (insert (lift r7 9 (by decide) w1497)
    (single (lift r5 9 (by decide) w1495)) (by decide)) (by decide))
theorem w1501 : Paths bank 21 7 735 22586 :=
  onePath (lift r56 6 (by decide) w1500)
theorem w1502 : Paths bank 16 6 751 45172 :=
  forget (insert (lift r41 5 (by decide) w1501)
    (single (lift r39 5 (by decide) w1499)) (by decide))
theorem w1503 : Paths bank 15 4 767 45172 :=
  onePath (lift r37 3 (by decide) w1502)
theorem w1504 : Paths bank 4 7 751 45172 :=
  forget (insert (lift r7 6 (by decide) w1501)
    (single (lift r5 6 (by decide) w1499)) (by decide))
theorem w1505 : Paths bank 21 4 767 45172 :=
  onePath (lift r56 3 (by decide) w1504)
theorem w1506 : Paths bank 16 3 783 90344 :=
  forget (insert (lift r41 2 (by decide) w1505)
    (single (lift r39 2 (by decide) w1503)) (by decide))
theorem w1507 : Paths bank 15 1 799 90344 :=
  onePath (lift r37 0 (by decide) w1506)
theorem w1508 : Paths bank 4 4 783 90344 :=
  forget (insert (lift r7 3 (by decide) w1505)
    (single (lift r5 3 (by decide) w1503)) (by decide))
theorem w1509 : Paths bank 21 1 799 90344 :=
  onePath (lift r56 0 (by decide) w1508)
theorem w1510 : Paths bank 4 1 815 180688 :=
  forget (insert (lift r7 0 (by decide) w1509)
    (single (lift r5 0 (by decide) w1507)) (by decide))
theorem w1511 : Paths bank 27 0 831 180688 :=
  onePath (lift r61 0 (by decide) w1510)
theorem w1512 : Paths bank 26 0 845 180688 :=
  onePath (lift r60 0 (by decide) w1511)
theorem w1513 : Paths bank 25 0 851 180688 :=
  onePath (lift r59 0 (by decide) w1512)
theorem w1514 : Paths bank 24 0 863 180688 :=
  onePath (lift r58 0 (by decide) w1513)
theorem w1515 : Paths bank 23 0 881 180688 :=
  onePath (lift r57 0 (by decide) w1514)
theorem w1516 : Paths bank 2 0 896 7083628 :=
  forget (insert (lift r2 0 (by decide) w1515)
    (single (lift r1 0 (by decide) w1181)) (by decide))
theorem w1517 : Paths bank 1 0 905 7083628 :=
  onePath (lift r0 0 (by decide) w1516)

theorem count908 {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 908 7083628 :=
  every_path hm ext periodic w1517

theorem w1518 : Paths bank 525 15 408 2 :=
  onePath (lift r176 14 (by decide) w26)
theorem w1519 : Paths bank 524 16 428 2 :=
  onePath (lift r175 14 (by decide) w1518)
theorem w1520 : Paths bank 909 17 393 2 :=
  onePath (lift r189 13 (by decide) w1192)
theorem w1521 : Paths bank 908 17 407 2 :=
  onePath (lift r188 16 (by decide) w1520)
theorem w1522 : Paths bank 907 16 426 2 :=
  onePath (lift r187 15 (by decide) w1521)
theorem w1523 : Paths bank 523 17 448 4 :=
  forget (insert (lift r174 15 (by decide) w1519)
    (single (lift r186 15 (by decide) w1522)) (by decide))
theorem w1524 : Paths bank 522 19 468 4 :=
  onePath (lift r173 16 (by decide) w1523)
theorem w1525 : Paths bank 521 19 492 4 :=
  onePath (lift r172 18 (by decide) w1524)
theorem w1526 : Paths bank 520 20 518 4 :=
  onePath (lift r171 18 (by decide) w1525)
theorem w1527 : Paths bank 519 21 540 4 :=
  onePath (lift r170 19 (by decide) w1526)
theorem w1528 : Paths bank 518 23 561 4 :=
  onePath (lift r169 20 (by decide) w1527)
theorem w1529 : Paths bank 61 22 579 4 :=
  onePath (lift r162 21 (by decide) w1528)
theorem w1530 : Paths bank 60 24 595 4 :=
  onePath (lift r106 21 (by decide) w1529)
theorem w1531 : Paths bank 77 23 579 4 :=
  onePath (lift r164 22 (by decide) w1528)
theorem w1532 : Paths bank 76 24 595 4 :=
  onePath (lift r119 22 (by decide) w1531)
theorem w1533 : Paths bank 525 16 440 4 :=
  onePath (lift r176 15 (by decide) w54)
theorem w1534 : Paths bank 524 17 460 4 :=
  onePath (lift r175 15 (by decide) w1533)
theorem w1535 : Paths bank 909 18 425 4 :=
  onePath (lift r189 14 (by decide) w1220)
theorem w1536 : Paths bank 908 18 439 4 :=
  onePath (lift r188 17 (by decide) w1535)
theorem w1537 : Paths bank 907 17 458 4 :=
  onePath (lift r187 16 (by decide) w1536)
theorem w1538 : Paths bank 523 18 480 8 :=
  forget (insert (lift r174 16 (by decide) w1534)
    (single (lift r186 16 (by decide) w1537)) (by decide))
theorem w1539 : Paths bank 522 20 500 8 :=
  onePath (lift r173 17 (by decide) w1538)
theorem w1540 : Paths bank 521 20 524 8 :=
  onePath (lift r172 19 (by decide) w1539)
theorem w1541 : Paths bank 520 21 550 8 :=
  onePath (lift r171 19 (by decide) w1540)
theorem w1542 : Paths bank 519 22 572 8 :=
  onePath (lift r170 20 (by decide) w1541)
theorem w1543 : Paths bank 518 24 593 8 :=
  onePath (lift r169 21 (by decide) w1542)
theorem w1544 : Paths bank 45 24 610 16 :=
  forget (insert (lift r91 23 (by decide) w1532)
    (insert (lift r90 23 (by decide) w1530)
    (single (lift r159 23 (by decide) w1543)) (by decide)) (by decide))
theorem w1545 : Paths bank 44 25 624 16 :=
  onePath (lift r88 23 (by decide) w1544)
theorem w1546 : Paths bank 47 23 610 16 :=
  forget (insert (lift r95 22 (by decide) w1532)
    (insert (lift r94 22 (by decide) w1530)
    (single (lift r160 22 (by decide) w1543)) (by decide)) (by decide))
theorem w1547 : Paths bank 46 25 624 16 :=
  onePath (lift r92 22 (by decide) w1546)
theorem w1548 : Paths bank 43 25 634 32 :=
  forget (insert (lift r86 25 (by decide) w1545)
    (single (lift r87 25 (by decide) w1547)) (by decide))
theorem w1549 : Paths bank 42 22 648 32 :=
  onePath (lift r85 21 (by decide) w1548)
theorem w1550 : Paths bank 49 24 634 32 :=
  forget (insert (lift r97 24 (by decide) w1545)
    (single (lift r98 24 (by decide) w1547)) (by decide))
theorem w1551 : Paths bank 48 22 648 32 :=
  onePath (lift r96 21 (by decide) w1550)
theorem w1552 : Paths bank 16 21 663 64 :=
  forget (insert (lift r44 20 (by decide) w1549)
    (single (lift r45 20 (by decide) w1551)) (by decide))
theorem w1553 : Paths bank 15 19 679 64 :=
  onePath (lift r37 18 (by decide) w1552)
theorem w1554 : Paths bank 4 22 663 64 :=
  forget (insert (lift r10 21 (by decide) w1549)
    (single (lift r11 21 (by decide) w1551)) (by decide))
theorem w1555 : Paths bank 21 19 679 64 :=
  onePath (lift r56 18 (by decide) w1554)
theorem w1556 : Paths bank 16 18 695 128 :=
  forget (insert (lift r41 17 (by decide) w1555)
    (single (lift r39 17 (by decide) w1553)) (by decide))
theorem w1557 : Paths bank 15 16 711 128 :=
  onePath (lift r37 15 (by decide) w1556)
theorem w1558 : Paths bank 4 19 695 128 :=
  forget (insert (lift r7 18 (by decide) w1555)
    (single (lift r5 18 (by decide) w1553)) (by decide))
theorem w1559 : Paths bank 21 16 711 128 :=
  onePath (lift r56 15 (by decide) w1558)
theorem w1560 : Paths bank 16 15 727 256 :=
  forget (insert (lift r41 14 (by decide) w1559)
    (single (lift r39 14 (by decide) w1557)) (by decide))
theorem w1561 : Paths bank 15 13 743 256 :=
  onePath (lift r37 12 (by decide) w1560)
theorem w1562 : Paths bank 4 16 727 256 :=
  forget (insert (lift r7 15 (by decide) w1559)
    (single (lift r5 15 (by decide) w1557)) (by decide))
theorem w1563 : Paths bank 21 13 743 256 :=
  onePath (lift r56 12 (by decide) w1562)
theorem w1564 : Paths bank 16 12 759 512 :=
  forget (insert (lift r41 11 (by decide) w1563)
    (single (lift r39 11 (by decide) w1561)) (by decide))
theorem w1565 : Paths bank 15 10 775 512 :=
  onePath (lift r37 9 (by decide) w1564)
theorem w1566 : Paths bank 4 13 759 512 :=
  forget (insert (lift r7 12 (by decide) w1563)
    (single (lift r5 12 (by decide) w1561)) (by decide))
theorem w1567 : Paths bank 21 10 775 512 :=
  onePath (lift r56 9 (by decide) w1566)
theorem w1568 : Paths bank 16 9 791 1024 :=
  forget (insert (lift r41 8 (by decide) w1567)
    (single (lift r39 8 (by decide) w1565)) (by decide))
theorem w1569 : Paths bank 15 7 807 1024 :=
  onePath (lift r37 6 (by decide) w1568)
theorem w1570 : Paths bank 4 10 791 1024 :=
  forget (insert (lift r7 9 (by decide) w1567)
    (single (lift r5 9 (by decide) w1565)) (by decide))
theorem w1571 : Paths bank 21 7 807 1024 :=
  onePath (lift r56 6 (by decide) w1570)
theorem w1572 : Paths bank 16 6 823 2048 :=
  forget (insert (lift r41 5 (by decide) w1571)
    (single (lift r39 5 (by decide) w1569)) (by decide))
theorem w1573 : Paths bank 15 4 839 2048 :=
  onePath (lift r37 3 (by decide) w1572)
theorem w1574 : Paths bank 4 7 823 2048 :=
  forget (insert (lift r7 6 (by decide) w1571)
    (single (lift r5 6 (by decide) w1569)) (by decide))
theorem w1575 : Paths bank 21 4 839 2048 :=
  onePath (lift r56 3 (by decide) w1574)
theorem w1576 : Paths bank 16 3 855 4096 :=
  forget (insert (lift r41 2 (by decide) w1575)
    (single (lift r39 2 (by decide) w1573)) (by decide))
theorem w1577 : Paths bank 15 1 871 4096 :=
  onePath (lift r37 0 (by decide) w1576)
theorem w1578 : Paths bank 4 4 855 4096 :=
  forget (insert (lift r7 3 (by decide) w1575)
    (single (lift r5 3 (by decide) w1573)) (by decide))
theorem w1579 : Paths bank 21 1 871 4096 :=
  onePath (lift r56 0 (by decide) w1578)
theorem w1580 : Paths bank 4 1 887 8192 :=
  forget (insert (lift r7 0 (by decide) w1579)
    (single (lift r5 0 (by decide) w1577)) (by decide))
theorem w1581 : Paths bank 3 0 903 8192 :=
  onePath (lift r3 0 (by decide) w1580)
theorem w1582 : Paths bank 2 0 920 8192 :=
  onePath (lift r1 0 (by decide) w1581)
theorem w1583 : Paths bank 1 0 929 8192 :=
  onePath (lift r0 0 (by decide) w1582)

theorem count932 {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m 932 8192 :=
  every_path hm ext periodic w1583

end Diagonal.Choice.Detour.Network.Joined
#print axioms Diagonal.Choice.Detour.Network.Joined.count852
#print axioms Diagonal.Choice.Detour.Network.Joined.count908
#print axioms Diagonal.Choice.Detour.Network.Joined.count932
