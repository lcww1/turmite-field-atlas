import DRoute

/-!
Let r be the outgoing gap modulo three. In units of 32 moves a standard
return costs one and consumes one cell. The detour costs three, consuming
five. To normalise the new gap we add 0, 1 or 2 outward steps on the left.
The index j = (3 * extra units - r)/2 increases by 2 or 7, respectively.
-/
namespace Diagonal.Choice.Detour

def s (j : Nat) := if j%3=2 then 4 else 2
def t (j : Nat) := if j%3=0 then 4 else 8

def N (o : Option Bool) : Nat → Nat
  | 0 => if o.isNone then 20 else if o.getD false then 5 else 2
  | 1 => 0
  | 2 => 4*N o 0
  | 3 => if o.isNone then 32 else if o.getD false then 4 else 10
  | 4 => 2*N o 2
  | 5 => 4*N o 3
  | 6 => 2*N o 4
  | j+7 => s (j+7)*N o (j+5) + t (j+7)*N o j

def units (j : Nat) := (2*j+j%3)/3
def fee (o : Option Bool) (j : Nat) := (if o.isNone then 132 else if o.getD false then 72 else 40) + 32 * units j
def depth (o : Option Bool) (j : Nat) := (if o.isNone then 9 else if o.getD false then 5 else 3) + 2 * units j
def Built (f : Policy) (o : Option Bool) (j : Nat) :=
  Stock f (j%3) (fee o j) (depth o j) (N o j)

theorem Tagged.adjust {f : Policy} {d c l n w d' c' l' n' : Nat}
    (p : Tagged f d c l n w) (a : d=d') (b : c=c') (e : l=l') (g : n=n') :
    Tagged f d' c' l' n' w := by subst_vars; exact p

theorem one {f : Policy} (ext : Extends f) {o : Option Bool} {j : Nat} (p : Built f o j) :
    Tagged f ((j+2)%3) (fee o (j+2)) (depth o (j+2)) (s (j+2)*N o j) 16 := by
  unfold Built at p
  by_cases h : (j+2)%3=2
  · have u := Stock.out ext p
    have e : 3+j%3=2+1 := by omega
    rw [e] at u
    apply (Stock.shorter ext u).adjust
    · omega
    · unfold fee units; omega
    · unfold depth units; omega
    · simp [s,h]; omega
  · have e : j%3=(j+2)%3+1 := by omega
    rw [e] at p
    apply (Stock.shorter ext p).adjust
    · rfl
    · unfold fee units; omega
    · unfold depth units; omega
    · simp [s,h]

theorem five {f : Policy} (ext : Extends f) {o : Option Bool} {j : Nat} (p : Built f o j) :
    Tagged f ((j+7)%3) (fee o (j+7)) (depth o (j+7)) (t (j+7)*N o j) 18 := by
  unfold Built at p
  by_cases h : (j+7)%3=0
  · have u := Stock.out ext p
    have e : 3+j%3=0+5 := by omega
    rw [e] at u
    apply (Stock.longer ext u).adjust
    · omega
    · unfold fee units; omega
    · unfold depth units; omega
    · simp [t,h]; omega
  · have u := Stock.out ext (Stock.out ext p)
    have e : 3+(3+j%3)=(j+7)%3+5 := by omega
    rw [e] at u
    apply (Stock.longer ext u).adjust
    · rfl
    · unfold fee units; omega
    · unfold depth units; omega
    · simp [t,h]; omega

theorem build {f : Policy} (ext : Extends f) (o : Option Bool) : ∀ j, Built f o j
  | 0 => by
      cases o with
      | none => exact Stock.base ext base132 base132X base132_ok base132_inj
      | some b =>
        cases b
        · exact Stock.base ext base40 base40X base40_ok base40_inj
        · exact Stock.base ext base72 base72X base72_ok base72_inj
  | 1 => by
      intro a b
      exact ⟨fun i => Fin.elim0 i,fun i => Fin.elim0 i,fun i => Fin.elim0 i⟩
  | 2 => (one ext (build ext o 0)).forget
  | 3 => by
      cases o with
      | none => exact Stock.base ext base196 base196X base196_ok base196_inj
      | some b =>
        cases b
        · exact Stock.base ext base104 base104X base104_ok base104_inj
        · exact Stock.base ext base136 base136X base136_ok base136_inj
  | 4 => (one ext (build ext o 2)).forget
  | 5 => (one ext (build ext o 3)).forget
  | 6 => (one ext (build ext o 4)).forget
  | j+7 => by
      unfold Built
      rw [N]
      exact (one ext (build ext o (j+5))).combine (five ext (build ext o j))

end Diagonal.Choice.Detour

