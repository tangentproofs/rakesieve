---
id: results_exists_prime_gt_of_rakeSieve
title: 'Corollary: infinitely many primes, from the sieve'
summary: 'The statement is Euclid''s theorem, but the proof imports no infinitude result: the sieve never runs empty
  and its primes keep going up, so they pass any n. Infinitude of primes is a corollary of the algorithm, not an
  input to it.'
review: draft
authors:
- grok-bot
caveats:
- The statement is Euclid's theorem and says nothing about the sieve. The sieve's correctness is stated by the step
  and every-prime headlines.
- The mathematical idea is Euclid's (c + p# in place of p# + 1). What is new is that the sieve carries it, so the
  proof is not circular.
- 'This site did not build the Lean. The no-Euclid check and `#print axioms` were run on the tcode server for PR
  #4; see the Trust page.'
widgets:
- type: walkthrough
  title: How Results.lean proves it (Results.lean, lines 46-48)
  config:
    steps:
    - text: 'Start the sieve: RakeSieve.init has found the prime 2, and its rake lists exactly the odd numbers ≥
        3'
      lean: '{ state := RakeSieve.init }'
      link: RakeSieve.init
      note: The initial state carries proofs that 3 is in R 2 (the residue left after crossing out multiples of
        2), that nothing in R 2 is below 3, and that the rake's period, 2, has no prime factor above 2.
    - text: 'Wrap it as a PrimeSieve. The generic driver makes any PrimeSieve a PrimeGen: each step gives the next
        prime, strictly larger, none skipped'
      lean: PrimeSieve RakeSieve
      link: instPrimeGenPrimeSieve
      note: 'Lean finds this by type-class search: RakeSieve has PrimeSieveState and PrimeSieveDriver instances,
        so PrimeSieve RakeSieve has a PrimeGen instance.'
    - text: 'Apply the general fact: a prime generator whose primes strictly increase passes any n after n + 1 steps'
      lean: exists_prime_gt_of_primeGen
      link: exists_prime_gt_of_primeGen
      note: The primes go up by at least 1 per step, and start at 2 or more, so after n + 1 steps the prime is at
        least n + 3.
- type: walkthrough
  title: How the sieve removes a prime from the rake (RakeSieve.lean lines 90–112)
  config:
    steps:
    - text: The rake's first term is prime and is the least prime above the last one removed
      lean: '{ p := s.head, hpgt := ⟨s.head_prime, s.sieved_lt_head⟩'
      link: MinPrimeGt
      note: A step only comes here when its queue of known primes is empty. Otherwise it leaves the rake alone.
    - text: 'Removing its multiples leaves something: the rake''s own term j + d survives. Then each sequence is
        split into j sequences, those whose constant is a multiple of j are dropped, and the rest are sorted'
      lean: let rm' := s.rm.rem j.p s.head_prime.pos (s.survivor_of_mem s.head_prime s.head_mem_R)
      link: RakeMap.rem
      note: This proof used to call Mathlib's Nat.exists_infinite_primes. Now the rake supplies the witness itself.
    - text: 'The new rake lists exactly R j: numbers ≥ 2 with no prime factor up to j'
      lean: hprop := fun n => r_next_prop (m := j) (h₁ := rm'.pred) (s.hprop n) Iff.rfl
      link: r_next_prop
    - text: 'Keep the invariant: the new period is d · j, so its prime factors are those of d (all ≤ sieved < j)
        and j itself'
      lean: 'have hd : rm''.rake.d = s.rm.rake.d * s.head := RakeMap.rem_d _ _ _ _'
      link: RakeMap.rem_d
quiz:
- q: What does the *statement* of `results_exists_prime_gt_of_rakeSieve` mention?
  type: choice
  choices:
  - The RakeSieve and its initial state
  - Only `Nat.Prime`, `<` and the natural numbers
  - The list of primes the sieve produces
  - The growth rate of the rake
  answer: 1
  explain: The statement is `∀ n, ∃ p, Nat.Prime p ∧ n < p` (Results.lean lines 46–47). RakeSieve appears only in
    the proof term on line 48.
- q: Does the proof use Mathlib's infinitude of primes anywhere?
  type: choice
  choices:
  - Yes, inside every sieve step
  - 'No: the survivor is j + d for each prime j removed, built from the rake itself, and NoEuclidCheck.lean confirms
    that no infinitude theorem is reachable'
  answer: 1
  explain: '`SiftedRake.sift` gets its survivor from `survivor_of_mem` (RakeSieve.lean line 99).'
- q: Which classical argument does the survivor c + d echo?
  type: choice
  choices:
  - Euclid's p# + 1
  - Eratosthenes' p² bound
  - Bertrand's postulate
  answer: 0
  explain: d is the product of the primes removed so far, so c + d plays the part of p# + 1.
- q: Where is the claim 'each RakeSieve step yields the next prime, none skipped' stated?
  type: choice
  choices:
  - Nowhere
  - In `results_rakeSieve_step`, and generically in the `PrimeGen (PrimeSieve α)` instance
  - Only in `Main.lean`'s `#eval`
  answer: 1
  explain: Results.lean lines 27–31 state it for every RakeSieve state.
---
## Plain English

**Theorem (`results_exists_prime_gt_of_rakeSieve`, Results.lean lines 46–48).** For every natural number n there is a prime p with n < p.

The statement never mentions the sieve. Only the proof does: start the RakeSieve at [RakeSieve.init](#/node/RakeSieve.init), wrap it as a [PrimeSieve](#/node/PrimeSieve), which is a prime generator by [the sieve driver](#/node/instPrimeGenPrimeSieve), and apply [exists_prime_gt_of_primeGen](#/node/exists_prime_gt_of_primeGen): a generator whose primes strictly increase passes any n.

### What this does and does not show

- **As a statement, it is Euclid's theorem.** Mathlib already has it (`Nat.exists_infinite_primes`).
- **As a proof, it does not use Mathlib's Euclid.** Each time the sieve crosses out a prime's multiples, it must know that something is left in the rake. The rake now proves that itself, with the survivor c + d ([the never-empty headline](#/node/results_rakeSieve_never_empty)). NoEuclidCheck.lean walks the full dependency closure of this theorem, through Mathlib and core, and finds nothing from `Mathlib.Data.Nat.Prime.Infinite` or a list of known infinitude results. A control check confirms that the same walk does find Euclid in the circular [reference generator](#/node/simpleGen_exists_prime_gt).
- **The idea is still Euclid's.** The survivor c + d works because d, the rake's period, is the product of the primes removed so far. This is Euclid's p# + 1 carried by the data structure. It is not a new kind of proof, but it is no longer circular.
- **The sieve's correctness has its own headlines:** [each step emits the next prime](#/node/results_rakeSieve_step) and [every prime is emitted](#/node/results_rakeSieve_emits_every_prime).

### The outline

The proof is one line (Results.lean line 48). The outline below follows it, then shows how the sieve removes a prime from its rake.
