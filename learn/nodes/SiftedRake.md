---
id: SiftedRake
title: 'SiftedRake: a rake with every prime up to `sieved` removed'
summary: 'The rake part of the sieve state stands on its own: a rake, the last prime removed from it, and a proof
  that it lists exactly what is left.'
review: draft
authors:
- grok-bot
quiz:
- q: What does `hdfac` say?
  type: choice
  choices:
  - every prime factor of the rake's period is ≤ sieved
  - the rake has at most `sieved` sequences
  - the head divides the period
  answer: 0
  explain: '`hdfac : ∀ q, Nat.Prime q → q ∣ rm.rake.d → q ≤ sieved.val` (RakeSieve.lean line 30).'
- q: Is `hdfac` an assumption that smuggles in infinitude of primes?
  type: choice
  choices:
  - 'No: it is a field proved at `init` and re-proved by every `sift`'
  - 'Yes'
  answer: 0
  explain: '`sift` proves it for the new rake.'
- q: Why is the head of the rake prime?
  type: choice
  choices:
  - its least prime factor is also in the rake, and nothing in the rake is smaller than the head
  - it passed a primality test
  answer: 0
  explain: RakeSieve.lean lines 54–65.
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

A `SiftedRake` (RakeSieve.lean lines 23–30) has:

- `prop : Nat → Prop` and `rm : RakeMap prop`: a [RakeMap](#/node/RakeMap), i.e. a rake (a sorted list of arithmetic sequences with a common step) whose terms are exactly the numbers satisfying `prop`;
- `sieved : NPrime`, the last prime whose multiples were removed;
- `hprop`: **prop n ↔ n ∈ [R](#/node/R) sieved**;
- `hdfac`: **every prime factor of the rake's period d is ≤ sieved**. The period is the common step of the rake's sequences. It starts at 2 and is multiplied by each prime removed, so it is in fact 2·3·5·…·sieved, though Lean only states the factor bound.

Its first term, `head` (RakeSieve.lean line 40), is the least number left and is always prime (`head_prime`, RakeSieve.lean lines 54–65): its least prime factor is also left in the rake, so it cannot be smaller.

`hdfac` lets the rake prove that it never runs empty (`survivor_of_mem`, RakeSieve.lean lines 76–86). See [RakeSieve.survivor](#/node/RakeSieve.survivor).
