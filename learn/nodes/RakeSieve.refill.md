---
id: RakeSieve.refill
title: 'RakeSieve.refill: sift only until a new prime shows'
summary: When the queue runs dry, the sieve removes one more prime from the rake, then looks again. It stops at
  the first success instead of catching up with every prime already emitted.
review: draft
authors:
- grok-bot
quiz:
- q: Why does `refill` stop before it has removed every prime up to p?
  type: choice
  choices:
  - one more prime usually raises the bound past p, and then the next primes can be read off
  - it runs out of fuel
  - it skips the others by mistake
  answer: 0
  explain: With sieved = 7 the bound is 49, which is enough for every prime up to 47.
- q: Why does it terminate?
  type: choice
  choices:
  - p − sieved gets smaller with each `sift`
  - the rake gets shorter
  answer: 0
  explain: RakeSieve.lean line 278.
- q: Does Lean prove that one `sift` is always enough?
  type: choice
  choices:
  - 'Yes'
  - No, the loop handles any number
  answer: 1
  explain: That there is always a prime between p and the next bound is not proved, and not needed.
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

`RakeSieve.refill s p hsp` (RakeSieve.lean lines 264–282) makes p the current prime, given a [SiftedRake](#/node/SiftedRake) s with sieved ≤ p:

1. List the rake's constants above p and below the [bound](#/node/SiftedRake.bound) (`primesAfter`, RakeSieve.lean lines 122–123). They are all prime. If there are any, the first is the candidate and the rest are the queue.
2. If there are none and sieved = p, the rake lists exactly [R](#/node/R) p, so its first term is the candidate.
3. Otherwise, remove the multiples of one more prime with [sift](#/node/SiftedRake.sift), and start again.

It ends because each `sift` makes `sieved` bigger, and `sieved` never passes p: p itself is a prime still in the rake, so the rake's first term is ≤ p.
