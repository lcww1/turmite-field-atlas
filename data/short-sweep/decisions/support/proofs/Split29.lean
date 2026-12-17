import Std
namespace Split29
set_option maxHeartbeats 1500000
set_option linter.unusedVariables false
def Allowed (n a b c : Int) : Prop := 7 ≤ n ∧ 0 ≤ a ∧ a ≤ (-5 + n) ∧ 0 ≤ b ∧ b ≤ (-4 + n) ∧ 0 ≤ c ∧ c ≤ (-2 + n)
def Envelope (n a b c u : Int) : Prop :=
    ((-72 + 52*n - 8*a - 8*b) ≤ u) ∧
    ((36*n + 8*a + 8*b) ≤ u) ∧
    ((-56 + 48*n - 8*b - 8*c) ≤ u) ∧
    (0 < (b) → (-16 + 40*n + 8*a - 8*c) ≤ u) ∧
    (0 < (-4 + n - b) → (-40 + 40*n - 8*a + 8*c) ≤ u) ∧
    ((-8 + 32*n + 8*b + 8*c) ≤ u)

theorem low (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u) : (-32 + 44*n) ≤ u := by
  unfold Envelope at e
  omega
theorem upper (n a b c : Int) (dom : Allowed n a b c) : Envelope n a b c (-72 + 52*n) := by
  unfold Envelope
  unfold Allowed at dom
  omega
theorem large (n u : Int) (hn : 7 ≤ n) : Allowed n (-5 + n) (-4 + n) (-2 + n) ∧
    (Envelope n (-5 + n) (-4 + n) (-2 + n) u ↔ (-72 + 52*n) ≤ u) := by
  unfold Envelope Allowed
  omega
theorem small (n u : Int) (hn : 7 ≤ n) : Allowed n 0 (n-5) 0 ∧
    (Envelope n 0 (n-5) 0 u ↔ (-32 + 44*n) ≤ u) := by
  unfold Envelope Allowed
  omega
theorem witness204 (n a b c : Int) (dom : Allowed n a b c) (enable : True) :
    0 < (-2 + n) ∧ 0 < (1) ∧ (0) = 0 ∧
    ((0*n < (-2 + n) ∧ (-2 + n) < 1*n) ∨ (1*n < (-2 + n) ∧ (-2 + n) < 2*n) ∨ (2*n < (-2 + n) ∧ (-2 + n) < 3*n) ∨ (3*n < (-2 + n) ∧ (-2 + n) < 4*n)) := by
  unfold Allowed at dom
  omega
theorem witness225 (n a b c : Int) (dom : Allowed n a b c) (enable : True) :
    0 < (-2 + n) ∧ 0 < (1) ∧ (0) = 0 ∧
    ((0*n < (-2 + n) ∧ (-2 + n) < 1*n) ∨ (1*n < (-2 + n) ∧ (-2 + n) < 2*n) ∨ (2*n < (-2 + n) ∧ (-2 + n) < 3*n) ∨ (3*n < (-2 + n) ∧ (-2 + n) < 4*n)) := by
  unfold Allowed at dom
  omega
theorem witness66 (n a b c : Int) (dom : Allowed n a b c) (enable : True) :
    0 < (-3 + n - a) ∧ 0 < (1 + a) ∧ (0) = 0 ∧
    ((0*n < (-4 + 3*n - a) ∧ (-4 + 3*n - a) < 1*n) ∨ (1*n < (-4 + 3*n - a) ∧ (-4 + 3*n - a) < 2*n) ∨ (2*n < (-4 + 3*n - a) ∧ (-4 + 3*n - a) < 3*n) ∨ (3*n < (-4 + 3*n - a) ∧ (-4 + 3*n - a) < 4*n)) := by
  unfold Allowed at dom
  omega
theorem witness294 (n a b c : Int) (dom : Allowed n a b c) (enable : 0 < (b)) :
    0 < (-3 + n - b) ∧ 0 < (b) ∧ (0) = 0 ∧
    ((0*n < (-3 + 3*n - b) ∧ (-3 + 3*n - b) < 1*n) ∨ (1*n < (-3 + 3*n - b) ∧ (-3 + 3*n - b) < 2*n) ∨ (2*n < (-3 + 3*n - b) ∧ (-3 + 3*n - b) < 3*n) ∨ (3*n < (-3 + 3*n - b) ∧ (-3 + 3*n - b) < 4*n)) := by
  unfold Allowed at dom
  omega
theorem witness283 (n a b c : Int) (dom : Allowed n a b c) (enable : 0 < (-4 + n - b)) :
    0 < (1 + b) ∧ 0 < (-4 + n - b) ∧ (0) = 0 ∧
    ((0*n < (1 + 2*n + b) ∧ (1 + 2*n + b) < 1*n) ∨ (1*n < (1 + 2*n + b) ∧ (1 + 2*n + b) < 2*n) ∨ (2*n < (1 + 2*n + b) ∧ (1 + 2*n + b) < 3*n) ∨ (3*n < (1 + 2*n + b) ∧ (1 + 2*n + b) < 4*n)) := by
  unfold Allowed at dom
  omega
theorem witness76 (n a b c : Int) (dom : Allowed n a b c) (enable : True) :
    0 < (2 + a) ∧ 0 < (-4 + n - a) ∧ (0) = 0 ∧
    ((0*n < (1 + 2*n + a) ∧ (1 + 2*n + a) < 1*n) ∨ (1*n < (1 + 2*n + a) ∧ (1 + 2*n + a) < 2*n) ∨ (2*n < (1 + 2*n + a) ∧ (1 + 2*n + a) < 3*n) ∨ (3*n < (1 + 2*n + a) ∧ (1 + 2*n + a) < 4*n)) := by
  unfold Allowed at dom
  omega
theorem candidate0 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (20 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate1 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-68 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate2 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (20 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate3 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate4 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate5 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-68 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate6 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-80 + 52*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate7 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-68 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate8 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate9 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate10 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (20 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate11 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (8 + 28*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate12 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (16) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate13 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate14 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate15 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate16 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (-68 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate17 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (-80 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate18 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate19 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (-60 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate20 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-72 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate21 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate22 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-20 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate23 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (16) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate24 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate25 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate26 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate27 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (20 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate28 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (8 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate29 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate30 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (28 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate31 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (16 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate32 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate33 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-20 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate34 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (8 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate35 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-68 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate36 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-76 + 52*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate37 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate38 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate39 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate40 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate41 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-16 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate42 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-8 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate43 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (20 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate44 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate45 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (2) = 0) : (12 + 28*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate46 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (8 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate47 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (20 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate48 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (12 + 28*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate49 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate50 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate51 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate52 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate53 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-16 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate54 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-8 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate55 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (-68 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate56 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate57 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (2) = 0) : (-76 + 52*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate58 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-72 + 52*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate59 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (8 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate60 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (24 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate61 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (16 + 28*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate62 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate63 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (16 + 28*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate64 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (8 + 36*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate65 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - a)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate66 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (1 + a)) (skip : (0) = 0) : (-56 + 48*n - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate67 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1 + a)) (skip : (-3 + n - a) = 0) : (-68 + 52*n - 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate68 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (16 + 28*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate69 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (8 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate70 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (-64 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate71 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (-72 + 52*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate72 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate73 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (-72 + 52*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate74 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-80 + 60*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate75 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2 + a)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate76 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (-4 + n - a)) (skip : (0) = 0) : (-8 + 32*n + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate77 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-4 + n - a)) (skip : (2 + a) = 0) : (32*n + 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate78 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-68 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate79 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate80 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate81 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n) = 0) : (-4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate82 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (12 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate83 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - a)) (skip : (0) = 0) : (12*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate84 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (2 + a)) (skip : (0) = 0) : (-64 + 48*n - 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate85 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2 + a)) (skip : (-3 + n - a) = 0) : (-80 + 64*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate86 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate87 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (1)) (skip : (2 + a) = 0) : (-56 + 48*n - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate88 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-72 + 64*n - 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate89 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (a)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate90 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (a)) (right : 0 < (-4 + n - a)) (skip : (0) = 0) : (-8 + 32*n - 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate91 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-4 + n - a)) (skip : (a) = 0) : (-8 + 32*n + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate92 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (20 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate93 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate94 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate95 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n) = 0) : (-4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate96 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-76 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate97 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2 + a)) (skip : (0) = 0) : (12*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate98 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (-3 + n - a)) (skip : (0) = 0) : (4 + 28*n + 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate99 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - a)) (skip : (2 + a) = 0) : (8 + 40*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate100 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate101 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (1)) (skip : (-3 + n - a) = 0) : (-8 + 32*n + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate102 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-4 + 44*n + 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate103 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-5 + n - a)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate104 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-5 + n - a)) (right : 0 < (1 + a)) (skip : (0) = 0) : (-36 + 44*n + 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate105 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1 + a)) (skip : (-5 + n - a) = 0) : (-56 + 48*n - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate106 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate107 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n)) (skip : (0) = 0) : (36 + 16*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate108 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-8 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate109 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n) = 0) : (16 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate110 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate111 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (-48 + 28*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate112 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-20 + 16*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate113 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (-64 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate114 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate115 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-32 + 20*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate116 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-76 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate117 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2 + a)) (skip : (0) = 0) : (12*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate118 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (2)) (skip : (0) = 0) : (12 + 4*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate119 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (2 + a) = 0) : (16 + 12*n + 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate120 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-5 + n - a)) (skip : (0) = 0) : (-20 + 32*n - 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate121 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (-5 + n - a)) (skip : (2) = 0) : (-4 + 32*n + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate122 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-5 + n - a)) (skip : (4 + a) = 0) : (44*n + 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate123 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-5 + n - a)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate124 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-5 + n - a) = 0) : (-40 + 36*n - 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate125 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2 + a)) (right : 0 < (1)) (skip : (-3 + n - a) = 0) : (-24 + 36*n - 4*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate126 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-20 + 48*n + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate127 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-12 + 8*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate128 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate129 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n)) (skip : (0) = 0) : (-52 + 40*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate130 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-8 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate131 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n) = 0) : (-72 + 48*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate132 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-4 + 4*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate133 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (24 + 12*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate134 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-4 + 8*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate135 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (24 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate136 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate137 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-16 + 12*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate138 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (12 + 24*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate139 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - a)) (skip : (0) = 0) : (12*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate140 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (2)) (skip : (0) = 0) : (-8 + 4*n - 4*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate141 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n - a) = 0) : (-24 + 20*n - 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate142 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (a)) (skip : (0) = 0) : (-48 + 44*n + 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate143 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (a)) (skip : (2) = 0) : (-52 + 48*n - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate144 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (a)) (skip : (-1 + n - a) = 0) : (-68 + 64*n - 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate145 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (a)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate146 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (a) = 0) : (-48 + 44*n + 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate147 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - a)) (right : 0 < (1)) (skip : (2 + a) = 0) : (-52 + 48*n + 4*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate148 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-68 + 64*n - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate149 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (20 + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate150 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate151 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (-48 + 28*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate152 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-8 + 12*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate153 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (-52 + 40*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate154 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate155 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-20 + 16*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate156 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-64 + 44*n - 8*a - 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate157 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate158 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (16 + 12*n + 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate159 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (4 + 16*n + 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate160 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4*n + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate161 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (20 + 16*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate162 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (8 + 20*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate163 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate164 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-4 + 8*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate165 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (4 + 8*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate166 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-24 + 20*n - 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate167 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-44 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate168 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate169 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate170 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-24 + 8*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate171 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (-16 + 8*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate172 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate173 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-36 + 12*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate174 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-28 + 12*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate175 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate176 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (20 + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate177 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate178 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (24 + 12*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate179 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (8 + 4*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate180 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (36 + 16*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate181 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate182 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-4 + 8*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate183 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (24 + 20*n + 8*a + 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate184 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate185 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (-24 + 20*n - 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate186 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (-36 + 24*n - 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate187 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (-32 + 12*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate188 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (-52 + 32*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate189 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-64 + 36*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate190 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate191 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-20 + 16*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate192 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (-12 + 16*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate193 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (16 + 12*n + 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate194 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-20 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate195 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate196 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate197 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (8 + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate198 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (2) = 0) : (16 + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate199 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate200 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (-3 + n) = 0) : (-4 + 4*n + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate201 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (4 + 4*n + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate202 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate203 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-12 + 8*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate204 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-72 + 52*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate205 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate206 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (12 + 20*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate207 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (24*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate208 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate209 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (20 + 20*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate210 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (8 + 24*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate211 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-4 + 8*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate212 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (-24 + 20*n - 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate213 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (-44 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate214 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate215 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (-16 + 20*n - 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate216 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate217 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - b)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate218 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - b)) (right : 0 < (1)) (skip : (0) = 0) : (-24 + 8*n - 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate219 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n - b) = 0) : (-36 + 12*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate220 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate221 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (b)) (skip : (0) = 0) : (16 + 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate222 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (b)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate223 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (b) = 0) : (16 + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate224 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate225 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (36*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate226 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate227 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (-60 + 36*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate228 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (-72 + 40*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate229 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate230 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (-52 + 36*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate231 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-64 + 40*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate232 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (-20 + 16*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate233 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (2)) (skip : (0) = 0) : (16 + 12*n + 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate234 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (2)) (skip : (-3 + n) = 0) : (-20 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate235 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (2)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate236 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n)) (right : 0 < (1)) (skip : (2) = 0) : (24 + 12*n + 8*a) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate237 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-1 + n) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate238 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1 + b)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate239 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1 + b)) (right : 0 < (1)) (skip : (0) = 0) : (-8 + 4*n + 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate240 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (1 + b) = 0) : (-4 + 4*n + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate241 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate242 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-4 + n - b)) (skip : (0) = 0) : (4*n - 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate243 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-4 + n - b)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate244 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-4 + n - b) = 0) : (-16 + 8*n - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate245 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate246 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-52 + 40*n - 8*a - 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate247 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate248 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate249 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n) = 0) : (-20 + 12*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate250 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (12 + 24*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate251 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - b)) (skip : (0) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate252 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - b)) (right : 0 < (1)) (skip : (0) = 0) : (-12 + 8*n - 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate253 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n - b) = 0) : (-64 + 44*n - 8*a - 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate254 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1 + b)) (skip : (0) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate255 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1 + b)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate256 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (1 + b) = 0) : (-8 + 32*n + 8*a + 4*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate257 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (b)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate258 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (b)) (right : 0 < (-4 + n - b)) (skip : (0) = 0) : (-44 + 40*n - 8*a - 4*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate259 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-4 + n - b)) (skip : (b) = 0) : (-44 + 40*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate260 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4 + 32*n + 8*a + 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate261 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate262 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4 + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate263 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n) = 0) : (-4 + 4*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate264 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-60 + 40*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate265 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1 + b)) (skip : (0) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate266 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1 + b)) (right : 0 < (1)) (skip : (0) = 0) : (4 + 4*n + 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate267 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (1 + b) = 0) : (-8 + 36*n + 8*a + 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate268 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - b)) (skip : (0) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate269 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - b)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate270 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-3 + n - b) = 0) : (-48 + 36*n - 8*a - 4*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate271 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-4 + n - b)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate272 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-4 + n - b)) (right : 0 < (b)) (skip : (0) = 0) : (-4 + 36*n + 8*a + 4*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate273 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (b)) (skip : (-4 + n - b) = 0) : (-20 + 40*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate274 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate275 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n - c)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate276 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (1)) (skip : (0) = 0) : (8 + 28*n + 8*a + 8*b - 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate277 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n - c) = 0) : (32*n + 8*a + 8*b - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate278 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (c)) (skip : (0) = 0) : (-4 + 4*n + 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate279 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate280 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (c) = 0) : (-4 + 4*n + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate281 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (-60 + 40*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate282 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1 + b)) (skip : (0) = 0) : (-12 + 32*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate283 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1 + b)) (right : 0 < (-4 + n - b)) (skip : (0) = 0) : (-40 + 40*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate284 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-4 + n - b)) (skip : (1 + b) = 0) : (-52 + 72*n + 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate285 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate286 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (c)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate287 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (1)) (skip : (0) = 0) : (-56 + 40*n - 8*a - 8*b + 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate288 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (c) = 0) : (-56 + 40*n - 8*a - 8*b + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate289 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n - c)) (skip : (0) = 0) : (-12 + 8*n - 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate290 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate291 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (-2 + n - c) = 0) : (-20 + 12*n - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate292 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (1)) (skip : (0) = 0) : (12 + 24*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate293 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-3 + n - b)) (skip : (0) = 0) : (-36 + 32*n - 8*a + 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate294 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-3 + n - b)) (right : 0 < (b)) (skip : (0) = 0) : (-16 + 40*n + 8*a - 8*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate295 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (b)) (skip : (-3 + n - b) = 0) : (-68 + 76*n - 4*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate296 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (c)) (skip : (0) = 0) : (4 + 32*n + 8*a + 8*b - 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate297 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate298 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (1)) (skip : (c) = 0) : (4 + 32*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate299 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (c)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate300 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (-2 + n - c)) (skip : (0) = 0) : (-68 + 48*n - 8*a - 8*b - 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate301 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n - c)) (skip : (c) = 0) : (-68 + 48*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate302 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (-2 + n - c)) (skip : (0) = 0) : (-60 + 44*n - 8*a - 8*b + 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate303 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (1)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate304 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (1)) (skip : (-2 + n - c) = 0) : (-68 + 48*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate305 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (-2 + n - c)) (skip : (0) = 0) : (4) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate306 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (c)) (skip : (0) = 0) : (12 + 28*n + 8*a + 8*b + 4*c) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate307 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (1)) (right : 0 < (c)) (skip : (-2 + n - c) = 0) : (4 + 32*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate308 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (c)) (right : 0 < (-2 + n - c)) (skip : (0) = 0) : (-64 + 48*n - 8*a - 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
theorem candidate309 (n a b c u : Int) (dom : Allowed n a b c) (e : Envelope n a b c u)
    (left : 0 < (-2 + n - c)) (right : 0 < (c)) (skip : (0) = 0) : (8 + 32*n + 8*a + 8*b) ≤ u := by
  unfold Allowed at dom
  unfold Envelope at e
  omega
end Split29
