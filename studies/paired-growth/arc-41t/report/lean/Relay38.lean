import Incidence38
import Splice
/- At the last four-step return two exchanges preserve the length
   of the large circuit and replace three poses. The old long arc
   is a hypothesis. Its enumeration is checked in chain38.py. -/
namespace Relay38
open West Paint Survival
def E : Pose := (1,0,1)
def D : Pose := (1,-1,2)
def L : Pose := (0,-1,3)
def Q : Pose := (1,-1,0)
def X : Pose := (2,-1,1)
def Y : Pose := (2,0,0)
def Z : Pose := (1,0,3)
def S : Pose := (1,1,0)

variable {a b : Board} {arc : List Pose}

theorem small (one : F a H=E) (two : F a E=D) (three : F a D=L) (four : F a L=H) :
    Path (F a) H [H,E,D,L] H := by
  apply Path.step;rw [one];apply Path.step;rw [two]
  apply Path.step;rw [three];apply Path.step;rw [four];exact .nil _

theorem old (p : Path (F a) S arc Q)
    (o : F a Q=X) (i : F a X=Y) (j : F a Y=Z) (k : F a Z=S) :
    Path (F a) S (arc ++ [Q,X,Y,Z]) S := by
  apply concat p
  apply Path.step;rw [o];apply Path.step;rw [i]
  apply Path.step;rw [j];apply Path.step;rw [k];exact .nil _

theorem transfer (r : Reach b H) (p : Path (F a) S arc Q)
    (s : SameOn (F a) (F b) arc) (clear : H ∉ arc)
    (one : F b H=E) (two : F b E=S) (three : F b Q=L) (four : F b L=H) :
    Bridge.Exact b (H :: E :: (arc ++ [Q,L])) := by
  apply Bridge.first r
  · rw [one];apply Path.step;rw [two]
    apply concat (Survival.keep p s)
    apply Path.step;rw [three];apply Path.step;rw [four];exact .nil _
  · simp only [List.mem_cons,List.mem_append,List.not_mem_nil,clear]
    decide

theorem localTurns (c : a 1 0=0) (d : a 1 (-1)=0)
    (e : b 1 0=1) (f : b 1 (-1)=1) :
    F a E=D ∧ F a D=L ∧ F a Q=X ∧ F a Z=S ∧
    F b E=S ∧ F b Q=L ∧ F b Z=D ∧ F b D=X := by
  simp [F,val,nextPose,E,D,L,Q,X,Z,S,c,d,e,f]

theorem length (arc : List Pose) :
    (arc ++ [Q,X,Y,Z]).length=(H :: E :: (arc ++ [Q,L])).length ∧
    (arc ++ [Q,X,Y,Z]).length = arc.length+4 := by simp <;> omega

#print axioms transfer
#print axioms localTurns
end Relay38
