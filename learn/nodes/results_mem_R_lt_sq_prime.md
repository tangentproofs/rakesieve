---
id: results_mem_R_lt_sq_prime
title: 'Headline: below P², everything left is prime'
summary: Cross out the multiples of every prime up to P, and every number left below P² is prime. This is why Eratosthenes
  can stop at the square root, and why the sieve can queue primes.
review: draft
authors:
- grok-bot
quiz:
- q: After removing the multiples of 2, 3 and 5, is 49 left?
  type: choice
  choices:
  - Yes, but 49 ≥ 25, so the theorem does not say it is prime
  - 'No'
  answer: 0
  explain: 49 = 7². It is the first composite left.
- q: Why is the least prime factor of a composite n at most √n?
  type: choice
  choices:
  - n is that factor times something at least as big
  - by definition
  answer: 0
  explain: Mathlib's `Nat.minFac_sq_le_self`.
- q: Does P have to be prime?
  type: choice
  choices:
  - 'Yes'
  - No, any natural number works
  answer: 1
  explain: The theorem has no such hypothesis.
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

**Theorem (`results_mem_R_lt_sq_prime`, Results.lean lines 52–53).** If n ∈ [R](#/node/R) P and n < P², then n is prime.

Proof (`mem_R_lt_sq_prime`, PrimeSieve.lean lines 59–69): if n were composite, its least prime factor f would satisfy f² ≤ n < P², so f < P. But then f is a prime ≤ P that divides n, so n was crossed out.

[SiftedRake.bound](#/node/SiftedRake.bound) uses it to say how far the rake can be read.
