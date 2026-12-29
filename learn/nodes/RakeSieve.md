---
id: RakeSieve
title: 'RakeSieve: a sieve state with a queue of known primes'
summary: 'Each state has a rake, the current prime, the next prime and a queue of primes after that. The rake can
  lag far behind the primes: it is only sifted again when the queue is empty.'
review: draft
authors:
- grok-bot
quiz:
- q: What does `hprop`, inherited from `SiftedRake`, say?
  type: choice
  choices:
  - the rake's predicate holds exactly on R sieved
  - p is prime
  - the queue is sorted
  answer: 0
  explain: '`hprop : ∀ n:Nat, prop n ↔ n ∈ R sieved` (RakeSieve.lean line 27).'
- q: Can you build a `RakeSieve` whose candidate is not the least element of R p?
  type: choice
  choices:
  - 'Yes'
  - No, `hRmin` must be proved
  answer: 1
  explain: Every value of the structure includes the proof `hRmin`.
- q: Can `sieved` be smaller than `p`?
  type: choice
  choices:
  - Yes, that is the point of the queue
  - No, they are always equal
  answer: 0
  explain: '`hsieved : (sieved : Nat) ≤ p` (RakeSieve.lean line 157).'
- q: Could the queue miss a prime between c and the bound?
  type: choice
  choices:
  - 'Yes'
  - No, `hq` is an if-and-only-if
  answer: 1
  explain: See [results_rakeSieve_mem_queue_iff](#/node/results_rakeSieve_mem_queue_iff).
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

A `RakeSieve` (RakeSieve.lean lines 153–162) extends a [SiftedRake](#/node/SiftedRake), a rake that lists exactly [R](#/node/R) sieved, where `sieved` is the last prime whose multiples were removed. It adds:

- `p : NPrime`, the current prime, and `c : Nat`, the candidate for the next one;
- `q : List Nat`, the queue: known primes after c;
- `hsieved`: sieved ≤ p. The rake may be behind the current prime, but never ahead of it;
- `hCinR`: c ∈ R p; `hRmin`: c ≤ r for every r ∈ R p;
- `hqsort`: the queue is in increasing order;
- `hq`: the queue has **exactly** the numbers left in the rake that are above c and below the [bound](#/node/SiftedRake.bound).

So c is the least member of R p, and by the generic lemmas it is the next prime. Everything in the queue is prime too, because of the p² fact: after the multiples of every prime up to P are removed, everything left below P² is prime ([results_mem_R_lt_sq_prime](#/node/results_mem_R_lt_sq_prime)).

**Why keep a queue?** Removing the multiples of a prime j multiplies the number of sequences in the rake by about j − 1. With the queue, the rake at p = 109 has only 2, 3, 5, 7 and 11 removed, which is 480 sequences (RakeSieve.lean line 352).
