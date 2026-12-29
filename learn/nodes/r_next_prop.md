---
id: r_next_prop
title: 'r_next for predicates: how a sieve tracks R step by step'
summary: The RakeSieve never computes the residue R (what survives sieving) directly. It carries a predicate, adds
  '∧ not a multiple of j' each time it removes a prime j, and this lemma certifies that the predicate still means
  exactly R.
review: draft
authors:
- grok-bot
quiz:
- q: What is h₁ when the RakeSieve removes a prime?
  type: choice
  choices:
  - the predicate of the rake after removing multiples of the new prime
  - the list of primes
  - the candidate
  answer: 0
  explain: '`(h₁ := rm''.pred)`, with `rm'' = s.rm.rem j.p …` (RakeSieve.lean line 99).'
- q: What does the lemma conclude?
  type: choice
  choices:
  - h₁ describes R of the new prime
  - h₁ is decidable
  - h₀ = h₁
  answer: 0
  explain: '`h₁ n ↔ n ∈ R m.p`.'
- q: Which lemma does it rest on?
  type: choice
  choices:
  - '`r_next`'
  - '`c_prime`'
  - '`r_gt_p`'
  answer: 0
  explain: The proof is `simp[hh₁, hh₀]; exact r_next p₀ m`.
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

**Theorem (`r_next_prop`, PrimeSieve.lean lines 136–140).** Suppose h₀ n ↔ n ∈ [R](#/node/R) p₀, and h₁ n ↔ h₀ n ∧ ¬ (m.p ∣ n), where m.p is the least prime above p₀. Then h₁ n ↔ n ∈ R m.p.

It is [r_next](#/node/r_next) with names for the two predicates. The comment above it (PrimeSieve.lean lines 124–135) explains the design: a sieve models R p by a bijection with its data structure, and whatever it does to sift out the next prime corresponds to adding `∧ ¬(p₁∣n)` to the predicate. The RakeSieve uses it each time it removes a prime ([sift](#/node/SiftedRake.sift), RakeSieve.lean line 101).
