---
id: SiftedRake.bound
title: 'SiftedRake.bound: how far the rake can be read without sieving'
summary: 'Below this number, two things are true at once: everything left in the rake is prime, and everything left
  is a constant that can be read straight off the list.'
review: draft
authors:
- grok-bot
quiz:
- q: What is the bound when sieved = 5 (head 7, period 30)?
  type: choice
  choices:
  - '25'
  - '37'
  - '30'
  answer: 0
  explain: min(25, 37) = 25.
- q: Why is the second part, head + d, needed?
  type: choice
  choices:
  - so that no term is missed by looking only at the constants
  - to make the numbers prime
  answer: 0
  explain: With only sieved², a term one period past its constant could be missed.
- q: Why is a number below sieved² that is left in the rake prime?
  type: choice
  choices:
  - a composite one would have a prime factor below sieved, so it was removed
  - it was tested
  answer: 0
  explain: RakeSieve.lean lines 147–149.
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

`bound s = min (sieved²) (head + d)` (RakeSieve.lean line 119), where `head` is the rake's first term and d is its period.

- **Below sieved², everything left is prime.** A composite number n has a prime factor whose square is ≤ n, and that prime would be below `sieved`, so n was removed ([results_mem_R_lt_sq_prime](#/node/results_mem_R_lt_sq_prime)).
- **Below head + d, everything left is a constant of the rake.** Any other term is a constant plus at least one period, so it is ≥ head + d.

So the constants below the bound are all of the primes in that range (`mem_primesAfter`, RakeSieve.lean lines 130–144). From sieved = 5 on, d is 30 or more, and in practice sieved² is the smaller of the two. Lean does not need to know that.
