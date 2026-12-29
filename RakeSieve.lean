-- RakeSieve uses a rake to implement a prime sieve.
import RakeMap
import PrimeSieve

/-!
# RakeSieve: a rake with a queue of primes (issue #2)

Removing the multiples of a prime `j` multiplies the number of sequences in the rake by about
`j - 1`, so the sieve removes as few primes as it can.

* `sieved` is the last prime whose multiples were removed. The rake lists exactly `R sieved`.
* `p` is the last prime emitted, and `c` is the next one. `p` can be far ahead of `sieved`.
* `q` is the queue: the primes after `c` that can be read directly from the rake's constants.

Every member of `R P` below `P^2` is prime (`mem_R_lt_sq_prime`), so `next` takes the head of
the queue while there is one, and leaves the rake alone. When the queue is empty, `refill`
removes the multiples of one more prime at a time, and stops as soon as the rake gives a new
candidate. To emit the primes up to `P^2`, only the primes up to about `P` are removed.
-/

/-- A rake that lists exactly the numbers left after removing the multiples of every
prime up to `sieved`. -/
structure SiftedRake where
  prop : Nat → Prop
  rm : RakeMap prop
  sieved : NPrime          -- the last prime whose multiples were removed
  hprop : ∀ n:Nat, prop n ↔ n ∈ R sieved
  -- every prime factor of the rake's period is one of the primes sifted so far.
  -- (the period is their product, p#.) This is what lets the rake prove it never runs empty.
  hdfac : ∀ q, Nat.Prime q → q ∣ rm.rake.d → q ≤ sieved.val

namespace SiftedRake

/-- A number is a term of the rake exactly when it is in `R sieved`. -/
theorem term_iff_mem_R (s : SiftedRake) (n : Nat) :
    (∃ m, s.rm.rake.term m = n) ↔ n ∈ R s.sieved :=
  (s.rm.hbij n).symm.trans (s.hprop n)

/-- The least number left in the rake. -/
def head (s : SiftedRake) : Nat := s.rm.rake.term 0

theorem head_mem_R (s : SiftedRake) : s.head ∈ R s.sieved :=
  (s.term_iff_mem_R _).mp ⟨0, rfl⟩

theorem head_le (s : SiftedRake) : ∀ r ∈ R s.sieved, s.head ≤ r := by
  intro r hr
  obtain ⟨k, hk⟩ := (s.term_iff_mem_R r).mpr hr
  exact hk ▸ s.rm.min_term_zero k

theorem sieved_lt_head (s : SiftedRake) : (s.sieved : Nat) < s.head :=
  r_gt_p _ _ s.head_mem_R

/-- The least number left is prime: its least prime factor is also left in the rake. -/
theorem head_prime (s : SiftedRake) : Nat.Prime s.head := by
  have hR := s.head_mem_R
  have h2 : 2 ≤ s.head := hR.left
  have hf : Nat.Prime (Nat.minFac s.head) := Nat.minFac_prime (by omega)
  have hdvd := Nat.minFac_dvd s.head
  have hgt : (s.sieved : Nat) < Nat.minFac s.head := by
    by_contra h
    exact hR.right _ (by omega) hf hdvd
  have h₁ := s.head_le _ (prime_mem_R hf hgt)
  have h₂ := Nat.le_of_dvd (by omega) hdvd
  have : Nat.minFac s.head = s.head := by omega
  exact this ▸ hf

/--
The rake never runs empty: removing the multiples of a prime `j` that is still in the rake
always leaves a term.

The witness comes from the rake itself, not from Mathlib's infinitude of primes. `j` is a term
of the rake, say at index `m₀`; one period later, at `m₀ + len`, the rake produces `j + d`.
Every prime factor of `d` is ≤ sieved < j (`hdfac`), so the prime `j` does not divide `d`, hence
does not divide `j + d`. (This is Euclid's argument, with `j + p#` playing the part of
`p# + 1`, but it is carried by the data structure: no infinitude theorem is imported.) -/
theorem survivor_of_mem (s : SiftedRake) {j : Nat} (hj : Nat.Prime j) (hjR : j ∈ R s.sieved) :
    ∃ n m, ¬ j ∣ n ∧ s.rm.term m = n := by
  obtain ⟨m₀, hm₀⟩ := (s.term_iff_mem_R j).mpr hjR
  refine ⟨j + s.rm.rake.d, m₀ + s.rm.rake.ks.length, ?_, ?_⟩
  · intro hdvd
    have hjd : j ∣ s.rm.rake.d := (Nat.dvd_add_iff_right (dvd_refl j)).mpr hdvd
    have hle : j ≤ s.sieved.val := s.hdfac j hj hjd
    have hgt : j > s.sieved.val := r_gt_p s.sieved.val j hjR
    omega
  · show s.rm.rake.term (m₀ + s.rm.rake.ks.length) = _
    rw [Rake.term_add_len, hm₀]

/-- Remove the multiples of the least number left in the rake. This is the only operation
that makes the rake bigger. -/
def sift (s : SiftedRake) : SiftedRake :=
  -- the head is the least prime above `sieved`: a smaller one would still be in the rake.
  let j : MinPrimeGt s.sieved :=
    { p := s.head, hpgt := ⟨s.head_prime, s.sieved_lt_head⟩
      hmin := by
        intro q hq hq'
        have := s.head_le q (prime_mem_R hq'.1 hq'.2)
        omega }
  -- to call `rem`, we have to prove that it won't remove everything (see `survivor_of_mem`).
  let rm' := s.rm.rem j.p s.head_prime.pos (s.survivor_of_mem s.head_prime s.head_mem_R)
  { prop := rm'.pred, rm := rm', sieved := ⟨j.p, s.head_prime⟩
    hprop := fun n => r_next_prop (m := j) (h₁ := rm'.pred) (s.hprop n) Iff.rfl
    hdfac := by
      -- the new period is d * j: its prime factors are those of d (all ≤ sieved < j) and j itself.
      intro q hq hqd
      have hd : rm'.rake.d = s.rm.rake.d * s.head := RakeMap.rem_d _ _ _ _
      rw [hd] at hqd
      show q ≤ s.head
      rcases (Nat.Prime.dvd_mul hq).mp hqd with h | h
      · have h₁ := s.hdfac q hq h
        have h₂ := s.sieved_lt_head
        omega
      · exact Nat.le_of_dvd s.head_prime.pos h }

theorem sift_sieved (s : SiftedRake) : (s.sift.sieved : Nat) = s.head := rfl

/-- Below this bound, the numbers left in the rake are all prime (because of `sieved^2`), and
they are all constants of the rake (because every other term is at least one period past the
head). -/
def bound (s : SiftedRake) : Nat := min ((s.sieved : Nat) ^ 2) (s.head + s.rm.rake.d)

/-- The rake's constants strictly between `p` and the bound, in increasing order. -/
def primesAfter (s : SiftedRake) (p : Nat) : List Nat :=
  s.rm.rake.ks.filter fun k => p < k ∧ k < s.bound

theorem primesAfter_sorted (s : SiftedRake) (p : Nat) :
    (s.primesAfter p).Pairwise (· < ·) :=
  (s.rm.rake.hsort s.rm.hord).filter _

/-- `primesAfter` misses nothing that is left in the rake. -/
theorem mem_primesAfter (s : SiftedRake) (p n : Nat) :
    n ∈ s.primesAfter p ↔ n ∈ R s.sieved ∧ p < n ∧ n < s.bound := by
  have hks : ∀ k ∈ s.rm.rake.ks, k ∈ R s.sieved := fun k hk =>
    (s.term_iff_mem_R k).mp ((s.rm.rake.term_iff k).mpr ⟨k, hk, 0, by simp⟩)
  simp only [primesAfter, List.mem_filter, decide_eq_true_eq]
  refine ⟨fun ⟨hk, h⟩ => ⟨hks n hk, h⟩, fun ⟨hR, h⟩ => ⟨?_, h⟩⟩
  obtain ⟨k, hk, x, hx⟩ := (s.rm.rake.term_iff n).mp ((s.term_iff_mem_R n).mpr hR)
  rcases Nat.eq_zero_or_pos x with h0 | hpos
  · have : k = n := by simpa [h0] using hx
    exact this ▸ hk
  · -- a term one or more periods past its constant is not below the bound.
    have h₁ := s.head_le k (hks k hk)
    have h₂ : s.rm.rake.d ≤ x * s.rm.rake.d := Nat.le_mul_of_pos_left _ hpos
    have h₃ : n < s.head + s.rm.rake.d := lt_of_lt_of_le h.2 (Nat.min_le_right _ _)
    omega

/-- Everything left in the rake below the bound is prime. -/
theorem prime_of_lt_bound (s : SiftedRake) {n : Nat} (hR : n ∈ R s.sieved) (h : n < s.bound) :
    Nat.Prime n :=
  mem_R_lt_sq_prime hR (lt_of_lt_of_le h (Nat.min_le_left _ _))

end SiftedRake

structure RakeSieve extends SiftedRake where
  p : NPrime               -- the current prime
  c : Nat                  -- the candidate for next prime
  q : List Nat             -- the queue: known primes after c
  hsieved : (sieved : Nat) ≤ p
  hCinR : c ∈ R p
  hRmin : ∀ r ∈ R p, c ≤ r
  -- the queue is in order, and has every number left in the rake between c and the bound.
  hqsort : q.Pairwise (· < ·)
  hq : ∀ n, n ∈ q ↔ n ∈ R sieved ∧ c < n ∧ n < toSiftedRake.bound

namespace RakeSieve

open RakeMap

def init : RakeSieve :=
  let rm : RakeMap (λn => n≥2 ∧ ¬2∣n) := rm_ge2 |>.rem 2 (by simp) (by
    use 3; use 1; simp[rm_ge2, Rake.ge2, Rake.term])
  let p : NPrime := ⟨2, Nat.prime_two⟩
  let s : SiftedRake := {
    prop := rm.pred, rm := rm, sieved := p
    hprop := by
      have hrm : rm.pred = λn => n ≥ 2 ∧ ¬ 2∣n := by simp[RakeMap.pred]
      show ∀ n, rm.pred n ↔ n ∈ R p
      have hbij := rm.hbij
      unfold R; simp_all; intro n
      apply Iff.intro
      case mp =>
        intro hn
        apply And.intro
        · rw[← hbij] at hn; exact hn.left
        · intro q hq hq'
          simp[←hbij] at hn
          have hp2 : (p : Nat) = 2 := rfl
          have hq2 : 2 ≤ q := Nat.Prime.two_le hq'
          have : 2 = q := by omega
          rw[this] at hn
          omega
      case mpr =>
        simp; intro hn hn2; rw[←hbij]; simp_all
        have hp2: p.val = 2 := by rfl
        have hn2' := hn2
        set p' := p.val
        specialize hn2' p';  simp[hp2] at hn2'
        exact hn2' Nat.prime_two
    hdfac := by
      -- the period of the start rake is 1 * 2 = 2, whose only prime factor is 2.
      intro q _ hqd
      have hd : rm.rake.d = 2 := (RakeMap.rem_d _ _ _ _).trans rfl
      rw [hd] at hqd
      exact Nat.le_of_dvd (by decide) hqd }
  { s with
    p := p, c := 3, q := s.primesAfter 3
    hsieved := le_rfl
    -- generic base-case facts: 3 ∈ R 2, and 3 is least in R 2
    hCinR := three_mem_R_two
    hRmin := three_le_of_mem_R_two
    hqsort := s.primesAfter_sorted 3
    hq := s.mem_primesAfter 3 }

/-- Removing the multiples of the candidate `c` always leaves a term of the rake
(see `SiftedRake.survivor_of_mem`). -/
theorem survivor (s : RakeSieve) (hC : Nat.Prime s.c) :
    ∃ n m, ¬ s.c ∣ n ∧ s.rm.term m = n :=
  s.toSiftedRake.survivor_of_mem hC (R_anti s.hsieved s.hCinR)

/-- The queue holds exactly the primes between the candidate and the bound. -/
theorem mem_q_iff (s : RakeSieve) (n : Nat) :
    n ∈ s.q ↔ Nat.Prime n ∧ s.c < n ∧ n < s.bound := by
  rw [s.hq]
  refine ⟨fun ⟨hR, h⟩ => ⟨s.prime_of_lt_bound hR h.2, h⟩, fun ⟨hn, h⟩ => ⟨?_, h⟩⟩
  have h₁ := s.hsieved
  have h₂ := r_gt_p _ _ s.hCinR
  exact prime_mem_R hn (by omega)

/-- Make `p` the current prime and take the next candidate from the head of the list of known
primes after `p`. The rake does not change. -/
def pop (s : SiftedRake) (p : NPrime) (hsp : (s.sieved : Nat) ≤ p) (c : Nat) (q : List Nat)
    (hsort : (c :: q).Pairwise (· < ·))
    (hmem : ∀ n, n ∈ c :: q ↔ n ∈ R s.sieved ∧ (p : Nat) < n ∧ n < s.bound) : RakeSieve :=
  have hc := (hmem c).mp List.mem_cons_self
  have hlt : ∀ n ∈ q, c < n := (List.pairwise_cons.mp hsort).1
  { s with
    p := p, c := c, q := q
    hsieved := hsp
    hCinR := prime_mem_R (s.prime_of_lt_bound hc.1 hc.2.2) hc.2.1
    hRmin := by
      -- anything smaller would be below the bound, so it would be in the list, after c.
      intro r hr
      by_contra h
      have hrc : r < c := by omega
      have hin := (hmem r).mpr ⟨R_anti hsp hr, r_gt_p _ _ hr, hrc.trans hc.2.2⟩
      rcases List.mem_cons.mp hin with h' | h'
      · omega
      · have := hlt r h'
        omega
    hqsort := (List.pairwise_cons.mp hsort).2
    hq := by
      intro n
      constructor
      · intro hn
        have := (hmem n).mp (List.mem_cons_of_mem c hn)
        exact ⟨this.1, hlt n hn, this.2.2⟩
      · intro ⟨hR, hcn, hb⟩
        rcases List.mem_cons.mp ((hmem n).mpr ⟨hR, hc.2.1.trans hcn, hb⟩) with h | h
        · omega
        · exact h }

/-- Make `p` the current prime when the queue is empty. Remove the multiples of one more prime
at a time, and stop as soon as the rake has a constant after `p` that is known to be prime. If
every prime up to `p` is removed first, then the head of the rake is the candidate. -/
def refill (s : SiftedRake) (p : NPrime) (hsp : (s.sieved : Nat) ≤ p) : RakeSieve :=
  match h : s.primesAfter p with
  | c :: q => pop s p hsp c q (h ▸ s.primesAfter_sorted p) (h ▸ s.mem_primesAfter p)
  | [] =>
    if heq : (s.sieved : Nat) = p then
      { s with
        p := p, c := s.head, q := s.primesAfter s.head
        hsieved := hsp
        hCinR := heq ▸ s.head_mem_R
        hRmin := heq ▸ s.head_le
        hqsort := s.primesAfter_sorted _
        hq := s.mem_primesAfter _ }
    else
      refill s.sift p (s.head_le p (prime_mem_R p.prop (by omega)))
  termination_by (p : Nat) - s.sieved
  decreasing_by
    have h₁ := s.sieved_lt_head
    have h₂ := s.sift_sieved
    omega

theorem refill_p (s : SiftedRake) (p : NPrime) (hsp : (s.sieved : Nat) ≤ p) :
    (refill s p hsp).p = p := by
  fun_induction refill s p hsp with
  | case1 => rfl
  | case2 => rfl
  | case3 _ _ _ _ ih => exact ih

/-- Emit the candidate. Take the next candidate from the queue if there is one, and only
touch the rake if there is not. -/
def next (s : RakeSieve) (hC : Nat.Prime s.c) (_hNS : nosk' s.p s.c) : RakeSieve :=
  have hsc : (s.sieved : Nat) ≤ s.c := by
    have h₁ := s.hsieved
    have h₂ := r_gt_p _ _ s.hCinR
    omega
  match h : s.q with
  | c' :: q' => pop s.toSiftedRake ⟨s.c, hC⟩ hsc c' q' (h ▸ s.hqsort) (h ▸ s.hq)
  | [] => refill s.toSiftedRake ⟨s.c, hC⟩ hsc

theorem next_p (s : RakeSieve) (hC : Nat.Prime s.c) (hNS : nosk' s.p s.c) :
    ((s.next hC hNS).p : Nat) = s.c := by
  unfold next
  split
  · rfl
  · exact congrArg Subtype.val (refill_p _ _ _)

/-- While the queue has a prime in it, a step does not change the rake. -/
theorem next_rake_of_q_ne_nil (s : RakeSieve) (hC : Nat.Prime s.c) (hNS : nosk' s.p s.c)
    (hne : s.q ≠ []) : (s.next hC hNS).toSiftedRake = s.toSiftedRake := by
  unfold next
  split
  · rfl
  · contradiction

instance : PrimeSieveState RakeSieve where
  P x := x.p
  C x := x.c
  next := .next
  hNext := by
    intro s hC hNS s' hs'
    subst hs'
    have hp := s.next_p hC hNS
    refine ⟨hp, ?_⟩
    have := r_gt_p _ _ (s.next hC hNS).hCinR
    show (s.next hC hNS).c > s.c
    omega

open PrimeSieveState

instance : PrimeSieveDriver RakeSieve where
  hCinR x := by dsimp[C]; dsimp[P]; exact x.hCinR
  hRmin x := by dsimp[C]; dsimp[P]; exact x.hRmin

section « checks »

set_option linter.hashCommand false

-- the first 30 primes, in order.
#guard (primes ({ state := init } : PrimeSieve RakeSieve) 30).map (·.val) =
  [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89,
   97, 101, 103, 107, 109, 113]

/-- The state after `n` steps from `init`. -/
def after (n : Nat) : RakeSieve := nextState^[n] init

-- with 2, 3 and 5 removed, the queue runs up to 5^2.
#guard (after 4).p.val = 11 ∧ (after 4).c = 13 ∧ (after 4).sieved.val = 5 ∧
  (after 4).q = [17, 19, 23]

-- the rake stays far behind: at p = 109 only the primes up to 11 are removed (480 sequences).
#guard (after 28).p.val = 109 ∧ (after 28).sieved.val = 11 ∧
  (after 28).rm.rake.ks.length = 480

end « checks »

end RakeSieve
