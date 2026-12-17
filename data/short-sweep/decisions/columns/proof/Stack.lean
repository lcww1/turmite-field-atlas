import Tiles

/-! Any stack of the two repeating tiles with one fixed cap. The cuts
are horizontal and the argument allows an arbitrary intervening excursion
below the stack. Marker positions need not have a dyadic spacing. -/
namespace Gate.Tiles
open StripGeometry StripMotion
abbrev Pieces := List Bool
def body (m : Bool) := if m then Tile.marker else Tile.plain
def width (m : Bool) := (rows (body m)).length
def height : Pieces → Nat
  | [] => 8
  | m::ms => width m + height ms
def count : Pieces → Nat
  | [] => 0
  | m::ms => (if m then 1 else 0) + count ms

def site (x y : Int) (a : Tile) (i : Nat) (s : State Nat) : Prop :=
  ∀ z, use a z → s.tape (add z (x,y))=(sample a i).tape z
def field (x : Int) (i : Nat) : Pieces → Int → State Nat → Prop
  | [], y, s => site x y .cap i s
  | m::ms, y, s => site x y (body m) i s ∧ field x i ms (y+width m) s

def above (s t : State Nat) (y : Int) := ∀ z : Cell, y≤z.2 → t.tape z=s.tape z
def below (s t : State Nat) (y : Int) := ∀ z : Cell, z.2<y → t.tape z=s.tape z
def down (x y : Int) : Pose := ⟨(x-6,y-1),(0,-1)⟩
def up (x y : Int) : Pose := ⟨(x-5,y),(0,1)⟩
def out (x y : Int) : Pose := ⟨(x-4,y-1),(0,-1)⟩

variable {s t : State Nat} {x y : Int} {i : Nat} {a : Tile} {ms : Pieces}

theorem site.move (h : site x y a i s) (stay : below s t (y+(rows a).length)) :
    site x y a i t := by
  intro z hz
  have b:=strip hz
  rw [stay _ (by simp only [add];omega)]
  exact h z hz

theorem field.move (h : field x i ms y s) (stay : above s t y) :
    field x i ms y t := by
  have aux (a : Tile) (p : Int) (hp : y≤p) (f : site x p a i s) : site x p a i t := by
    intro z hz
    have b:=strip hz
    rw [stay _ (by simp only [add];omega)]
    exact f z hz
  have general (r : Pieces) (p : Int) (hp : y≤p) (f : field x i r p s) :
      field x i r p t := by
    induction r generalizing p with
    | nil => exact aux _ p hp f
    | cons m r ih =>
      rw [field] at f ⊢
      exact ⟨aux _ p hp f.1,ih _ (by omega) f.2⟩
  exact general _ _ (by omega) h

def zone (y : Int) (z : Cell) := y ≤ z.2

theorem tile (h : site x y a i s) (valid : i < if a=.cap then 2 else 3)
    (entry : s.head=(input a i).shift (x,y)) :
    let u := run rule s (len a i)
    u.head=(output a i).shift (x,y) ∧
    site x y a (i+1) u ∧ below s u y ∧ above s u (y+(rows a).length) ∧
    Within rule (zone y) s (len a i) := by
  have init : (sample a i).head=input a i := by cases i <;> rfl
  obtain ⟨pose,f,other⟩ := play a i valid (s:=s) (v:=(x,y)) ⟨by rw [init,entry],h⟩
  refine ⟨pose,f,?_,?_,?_⟩
  case refine_3 =>
    have tr:= (⟨by rw [init,entry],h⟩ : Same (use a) (x,y) (sample a i) s)
    refine (Same.passage tr (scanSound _ _ _ _ (show scan a (output a i) (len a i) (sample a i) from checked a i valid )).1).weaken (B:=zone y) ?_
    rintro w ⟨z,hz,rfl⟩
    have hs:=strip hz
    simp only [zone,add]
    omega
  all_goals
    intro w hw
    apply other
    intro z hz eq
    have hs:=strip hz
    rw [eq] at hw
    simp only [add] at hw
    omega

def early (ms : Pieces) := 2*height ms+4
def late (ms : Pieces) := 4*height ms+16*count ms-14
theorem tall (q : Pieces) : 8 ≤ height q := by
  induction q with
  | nil => decide
  | cons _ _ ih => rw [height]; omega

theorem first (h : field x 0 ms y s) (entry : s.head=down x (y+height ms)) :
    let u := run rule s (early ms)
    u.head=down x y ∧ field x 1 ms y u ∧ below s u y ∧ Within rule (zone y) s (early ms) := by
  induction ms generalizing s y with
  | nil =>
    rw [field] at h
    obtain ⟨p,q,l,_,w⟩:= tile h (by decide) (by rw [entry];simp [Pose.shift,input,down,height,rows,add] <;> omega)
    refine ⟨p.trans ?_,q,l,w⟩
    simp [output,Pose.shift,add,down]
    omega
  | cons m ms ih =>
    rw [field] at h
    have ab : s.head=down x (y+width m+height ms) := by
      rw [entry,height,Int.natCast_add,Int.add_assoc]
    obtain ⟨a,f,keep,w1⟩:=ih h.2 ab
    have v : (run rule s (early ms)).head=(input (body m) 0).shift (x,y) := by
      rw [a];simp [input,down,Pose.shift,add,width];omega
    obtain ⟨p,q,l,g,w2⟩:=tile (h.1.move keep) (by cases m <;> decide) v
    have clk : early (m::ms)=early ms+len (body m) 0 := by
      cases m <;> simp [early,height,len,width,body,rows] <;> omega
    rw [clk,run_add]
    refine ⟨p.trans ?_,?_,?_,?_⟩
    · cases m <;> simp [body,output,Pose.shift,add,down] <;> omega
    · rw [field]; exact ⟨q,f.move g⟩
    · intro z hz
      exact (l z hz).trans (keep z (by omega))
    · exact (w1.weaken (B:=zone y) (by unfold zone; intros;omega)).concat w2

theorem second (h : field x 1 ms y s) (entry : s.head=up x y) :
    let u := run rule s (late ms)
    u.head=out x y ∧ below s u y ∧ Within rule (zone y) s (late ms) := by
  induction ms generalizing s y with
  | nil =>
    rw [field] at h
    obtain ⟨p,_,l,_,w⟩:= tile h (by decide) (by rw [entry];simp [Pose.shift,input,up,add];omega)
    refine ⟨p.trans ?_,l,w⟩
    simp [output,Pose.shift,add,out]
    omega
  | cons m ms ih =>
    rw [field] at h
    obtain ⟨a,f,l,g,w1⟩:=tile h.1 (by cases m <;> decide) (by rw [entry];simp [Pose.shift,input,up,add];omega)
    have v : (run rule s (len (body m) 1)).head=up x (y+width m) := by
      rw [a];cases m <;> simp [body,output,up,Pose.shift,add,width] <;> omega
    obtain ⟨b,keep,w2⟩:=ih (h.2.move g) v
    obtain ⟨p,_,r,_,w3⟩:=tile (f.move keep) (by cases m <;> decide) (by
      rw [b];simp [input,out,Pose.shift,add,width];omega)
    have clk : late (m::ms)=len (body m) 1+late ms+len (body m) 2 := by
      have hs:=tall ms
      cases m <;> simp [late,height,count,len,width,body,rows] <;> omega
    rw [clk,run_add,run_add]
    refine ⟨p.trans ?_,?_,?_⟩
    · cases m <;> simp [body,output,Pose.shift,add,out] <;> omega
    · intro z hz
      exact (r z hz).trans ((keep z (by omega)).trans (l z hz))
    · apply (w1.concat (w2.weaken (B:=zone y) (by unfold zone; intros;omega))).concat
      rw [run_add]; exact w3

/-- Once the narrow input strip is supplied, only the lower excursion
and the fixed exterior need be specified. There is no assumption here about
either upper passage, their durations, or where within the strip the markers lie. -/
def linked (k : Nat) (d : Int) : Prop :=
  let x := Reset.b k
  let y := (-3 : Int)
  ∃ (ms : Pieces) (s : State Nat),
    height ms+88=x ∧ count ms+1=k ∧
    s.head=down x (y+height ms) ∧ field x 0 ms y s ∧
    (∀ a, Within rule (zone y) s a → (run rule s a).head=down x y →
      let u := run rule s a
      let t := run rule u (4*x-370)
      above u t y ∧ t.head=up x y ∧
      ∀ b, Within rule (zone y) t b → (run rule t b).head=out x y → d=(8*(x:Int)+85)+a+(4*(x:Int)-370)+b+(2*(x:Int)+469))

theorem duration {k : Nat} {d : Int} (h : linked k d) :
    d=20*(Reset.b k:Int)+16*(k:Int)-370 := by
  obtain ⟨ms,s,hgt,ct,entry,f,lower⟩:=h
  obtain ⟨a,next,_,w⟩:=first f entry
  obtain ⟨still,back,tick⟩:=lower _ w a
  obtain ⟨b,_,w2⟩:=second (next.move still) back
  have time:=tick _ w2 b
  have hi := tall ms
  unfold early late at time
  omega

theorem cannotFit (d : Nat → Int) (K : Nat)
    (stack : ∀ k, K ≤ k → linked k (d (Reset.b k)))
    (q N : Nat) (hq : 0<q) : ¬ Reset.affine d q N :=
  Reset.obstruction d K (fun k h=>duration (stack k h)) q N hq

#print axioms duration
#print axioms cannotFit
#print axioms first
#print axioms second
end Gate.Tiles
