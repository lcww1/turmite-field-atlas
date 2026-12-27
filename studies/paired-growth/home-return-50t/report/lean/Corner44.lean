import Forward

/- One corner on the home orbit, a separate orbit q :: D, and two
   successive exchanges of successors. The intermediate non-switch
   leaves the map g unchanged. Lists include departures only. -/
namespace Corner44
open Survival
variable {α : Type} {f g h : α → α} {H b x p y z q : α} {L R D : List α}

theorem parts
    (lead : Path f H L b) (exit : Path f (f z) R H) (loop : Path f (f q) D q)
    (bx : f b = x) (xp : f x = p) (py : f p = y) (yz : f y = z)
    (one : SameOn f g (L ++ R ++ D ++ [b,x,y,z]))
    (two : SameOn g h (L ++ R ++ D ++ [x,y,p,q]))
    (pg : g p = f q) (qg : g q = f p) (bh : h b = g z) (zh : h z = g b) :
    Path f H (L ++ b::x::p::y::z::R) H ∧
    Path f q (q :: D) q ∧
    Path g H (L ++ b::x::p::(D ++ q::y::z::R)) H ∧
    Path h H (L ++ b::R) H ∧
    Path h q (q::y::z::x::p::D) q := by
  have lg := keep (g := g) lead (fun a ha => one a (by simp [ha]))
  have rg := keep (g := g) exit (fun a ha => one a (by simp [ha]))
  have dg := keep (g := g) loop (fun a ha => one a (by simp [ha]))
  have lh := keep (g := h) lg (fun a ha => two a (by simp [ha]))
  have rh := keep (g := h) rg (fun a ha => two a (by simp [ha]))
  have dh := keep (g := h) dg (fun a ha => two a (by simp [ha]))
  have gb := (one b (by simp)).trans bx
  have gx := (one x (by simp)).trans xp
  have gy := (one y (by simp)).trans yz
  have gz := one z (by simp)
  refine ⟨concat lead ?_, .step loop, concat lg ?_, concat lh ?_, ?_⟩
  · apply Path.step
    rw [bx]
    apply Path.step
    rw [xp]
    apply Path.step
    rw [py]
    apply Path.step
    rw [yz]
    exact .step exit
  · apply Path.step
    rw [gb]
    apply Path.step
    rw [gx]
    apply Path.step
    rw [pg]
    apply concat dg
    apply Path.step
    rw [qg,py]
    apply Path.step
    rw [gy]
    apply Path.step
    rw [gz]
    exact rg
  · apply Path.step
    rw [bh,gz]
    exact rh
  · apply Path.step
    rw [two q (by simp),qg,py]
    apply Path.step
    rw [two y (by simp),gy]
    apply Path.step
    rw [zh,gb]
    apply Path.step
    rw [two x (by simp),gx]
    apply Path.step
    rw [two p (by simp),pg]
    exact dh

theorem allLost
    (closed : Path h H (L ++ b::R) H)
    (apart : ∀ u ∈ q :: D, u ∉ (L ++ b::x::p::y::z::R)) :
    ∀ u ∈ q :: D, ¬ Reaches h H u := by
  intro u hu
  apply misses closed (by simp)
  have no := apart u hu
  simp only [List.mem_append,List.mem_cons] at no ⊢
  intro yes
  apply no
  rcases yes with v|v|v
  · exact .inl v
  · exact .inr (.inl v)
  · exact .inr (.inr (.inr (.inr (.inr (.inr v)))))

theorem sizes (b x p y z q : α) (L R D : List α) :
    (L ++ b::x::p::(D ++ q::y::z::R)).length =
      (L ++ b::x::p::y::z::R).length + (q::D).length ∧
    (L ++ b::R).length + 4 = (L ++ b::x::p::y::z::R).length ∧
    (q::y::z::x::p::D).length = (q::D).length + 4 := by
  simp
  <;> omega

#print axioms parts
#print axioms allLost
#print axioms sizes
end Corner44
