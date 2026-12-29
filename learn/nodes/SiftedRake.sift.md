---
id: SiftedRake.sift
title: 'SiftedRake.sift: remove the multiples of the rake''s first term'
summary: This is the classic sieve step, and the only operation that makes the rake bigger. The rest of the design
  exists to call it as rarely as possible.
review: draft
authors:
- grok-bot
quiz:
- q: Which prime does `sift` remove?
  type: choice
  choices:
  - the rake's first term
  - the sieve's candidate c
  answer: 0
  explain: '`p := s.head` (RakeSieve.lean line 93). The candidate can be much bigger.'
- q: What happens to the number of sequences?
  type: choice
  choices:
  - it is multiplied by about j − 1
  - it stays the same
  - it halves
  answer: 0
  explain: Each sequence splits into j, and about one in j is dropped.
- q: What is `sieved` after `sift`?
  type: choice
  choices:
  - j
  - p
  answer: 0
  explain: '`sift_sieved` (RakeSieve.lean line 114).'
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

`SiftedRake.sift s` (RakeSieve.lean lines 90–112) removes the multiples of j, the rake's first term:

1. j is the least prime above `sieved` (a [MinPrimeGt](#/node/MinPrimeGt)): a smaller one would still be in the rake.
2. Removing j's multiples leaves at least one term, j + d (RakeSieve.lean line 99). [RakeMap.rem](#/node/RakeMap.rem) requires this proof.
3. The new predicate means [R](#/node/R) j, by [r_next_prop](#/node/r_next_prop) (RakeSieve.lean line 101).
4. The new period is d · j ([RakeMap.rem_d](#/node/RakeMap.rem_d)), so its prime factors are those of d, all ≤ sieved < j, together with j itself. That keeps `hdfac`.
