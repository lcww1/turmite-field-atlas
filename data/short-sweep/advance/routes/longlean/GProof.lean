import GData

/-!
The 484-move initial part reaches the gate one. Every two-row
transition costs 80 moves. Choose n intermediate gates freely and
use one last transition to reach the gate zero. The 1352-move end
begins with an odd row, shared among every choice.
-/
namespace SweepLong

def At (f : Policy) (u : List Request) (c : Nat) (w : Code) :=
  ∀ h, Marked f h ((Frame.mk h 0 0).ports u) c w

theorem prepend {u v : List Request} {ls : List Layer} {c l p : Nat} {w : Code}
    {f : Policy} (ext : Extends f) (e : OK ls u v c l) (next : At f v p w) :
    At f u (c+p) (code ls ++ w) := by
  intro h
  let F : Frame := ⟨h,0,0⟩
  have top : Marked f (0+(ls.length:Int)+F.base)
      (F.ports (Frame.adjustPorts ⟨l,0,0⟩ v)) p w := by
    rw [Frame.shift_ports,e.2.2,Int.zero_add]
    simpa only [F,Frame.plus,Int.zero_add] using next ((l:Int)+h)
  have low := mark_block ext (F:=F) ⟨rfl,rfl⟩ e.1 top
  rw [Int.zero_add,e.2.1] at low
  exact low

theorem finish {f : Policy} (ext : Extends f) : At f (gate false) 1352 (code closeRows) := by
  have empty : At f [] 0 [] := fun h => marked_nil f h
  have e := prepend ext part3 empty
  rw [Nat.add_zero,List.append_nil] at e
  exact e

def choose (r : Nat) := decide (r%2=1)
def sequence : Nat → Bool → Nat → Code
  | 0,i,_ => code (stage i false)
  | n+1,i,r => code (stage i (choose r)) ++ sequence n (choose r) (r/2)

theorem size_code {u v : List Request} {ls : List Layer} {c l : Nat} (e : OK ls u v c l) :
    (code ls).length=l := by rw [code,List.length_map,e.2.2]

theorem width (n : Nat) (i : Bool) (r : Nat) : (sequence n i r).length=2+2*n := by
  induction n generalizing i r with
  | zero => exact size_code (part2 i false)
  | succ n ih =>
    rw [sequence,List.length_append,size_code (part2 _ _),ih]
    omega

theorem recover (n : Nat) (i : Bool) (r s : Nat)
    (a : r<2^n) (b : s<2^n) (same : sequence n i r = sequence n i s) : r=s := by
  induction n generalizing i r s with
  | zero => rw [Nat.pow_zero] at a b; omega
  | succ n ih =>
    rw [sequence,sequence] at same
    obtain ⟨u,v⟩ := List.append_inj same ((size_code (part2 _ _)).trans (size_code (part2 _ _)).symm)
    have digit := separate _ _ _ u
    rw [digit] at v
    rw [Nat.pow_succ] at a b
    have div := ih _ _ _ (by omega) (by omega) v
    simp [choose] at digit
    omega

theorem middle {f : Policy} (ext : Extends f) (n : Nat) (i : Bool) (r : Nat) :
    At f (gate i) (1432+80*n) (sequence n i r ++ code closeRows) := by
  induction n generalizing i r with
  | zero =>
    have tmp := prepend ext (part2 i false) (finish ext)
    exact tmp
  | succ n ih =>
    rw [sequence,List.append_assoc,show 1432+80*(n+1)=80+(1432+80*n) by omega]
    exact prepend ext (part2 i (choose r)) (ih _ _)

def full (n r : Nat) := code startRows ++ (sequence n true r ++ code closeRows)
def markerAt (n : Nat) := (16:Int)+2*n

theorem seen_tail {s : Trace} {h : Int} {a b : Code} (e : Seen s h (a++b)) :
    Seen s (h+a.length) b := by
  induction a generalizing h with
  | nil => simpa using e
  | cons q a ih =>
    have t := ih e.2
    rw [List.length_cons,show h+((a.length+1:Nat):Int)=h+1+a.length by omega]
    exact t

theorem realize {f : Policy} (ext : Extends f) (n r : Nat) :
    ∃ s, Canonical f (1916+80*n) s (markerAt n) (symbol closeRows0) ∧ Seen s 0 (full n r) := by
  have ok := prepend ext part1 (middle ext n true r)
  obtain ⟨s,⟨chains,sz,plays,nonneg⟩,read⟩ := ok 0
  have gate0 : (Frame.mk 0 0 0).ports root = [(origin,endpoint)] := by decide +kernel
  rw [gate0] at chains
  have last := seen_tail (seen_tail read)
  rw [size_code part1,width,show (0:Int)+((14:Nat):Int)+((2+2*n:Nat):Int)=markerAt n by
        unfold markerAt; omega] at last
  have marker : line (markerAt n) s = symbol closeRows0 := last.1
  refine ⟨s,⟨⟨by omega,by omega,chains.one,plays,?_⟩,?_,marker,marker_length,nonneg⟩,read⟩
  · exact ⟨markerAt n,by rw [marker,marker_length]⟩
  · have atzero : line 0 s=symbol floorRow := read.1
    exact atzero.trans atFloor

theorem four_lanes {m : Nat} {f : Policy} (hm : 0<m) (ext : Extends f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m (1916+80*n) (2^n) := by
  let s (i : Fin (2^n)) := Classical.choose (realize ext n i.val)
  have witness (i : Fin (2^n)) : Canonical f (1916+80*n) (s i) (markerAt n) (symbol closeRows0)
      ∧ Seen (s i) 0 (full n i.val) :=
    Classical.choose_spec (realize ext n i.val)
  refine ⟨fun i => turns (s i),fun i => (witness i).1.toWitness.order hm periodic,?_⟩
  intro i j eq
  have same := canonical_unique (witness i).1 (witness j).1 eq
  have a := (witness i).2
  rw [same] at a
  have h := a.equal (witness j).2 (by simp only [full,List.length_append,width])
  have b := List.append_cancel_right (List.append_cancel_left h)
  exact Fin.ext (recover n true _ _ i.isLt j.isLt b)


def word17 : Policy := fun i => opening (i%17)
theorem fits17 : Extends word17 := by
  intro i h
  simp [word17,Nat.mod_eq_of_lt h]

theorem seventeen (n : Nat) : Many word17 17 (1916+80*n) (2^n) :=
  four_lanes (by decide) fits17 (by intro i; simp [word17]) n

def word20 : Policy := fun i => opening (i%20) || i%20==17 || i%20==19
theorem fits20 : Extends word20 := by
  intro i h
  have e : ∀ k : Fin 17, word20 k.val=opening k.val := by decide +kernel
  exact e ⟨i,h⟩

theorem twenty : Many word20 20 2236 16 :=
  four_lanes (by decide) fits20 (by intro i; simp [word20]) 4

end SweepLong
#print axioms SweepLong.four_lanes
#print axioms SweepLong.seventeen
#print axioms SweepLong.twenty
