---
id: results_rakeSieve_mem_queue_iff
title: 'Headline: the queue holds exactly the next primes'
summary: The queue is not a guess to be checked later. In every state it has every prime between the candidate and
  the bound, and nothing else.
review: draft
authors:
- grok-bot
quiz:
- q: With 2, 3 and 5 removed and candidate 13, what is in the queue?
  type: choice
  choices:
  - 17, 19, 23
  - 17, 19, 23, 25
  - 14, 15, 16
  answer: 0
  explain: The primes above 13 and below 5² = 25.
- q: Can a state have a queue with a prime missing?
  type: choice
  choices:
  - 'Yes'
  - No, the theorem is an if-and-only-if for every state
  answer: 1
  explain: The structure's field `hq` carries the proof.
- q: Does the queue being empty mean there are no more primes?
  type: choice
  choices:
  - 'Yes'
  - No, only that there are none between c and the bound
  answer: 1
  explain: Then `refill` sifts the rake again, which raises the bound.
---
## Plain English

**Theorem (`results_rakeSieve_mem_queue_iff`, Results.lean lines 57–59).** For every [RakeSieve](#/node/RakeSieve) state s and every number n: n is in the queue s.q **if and only if** n is prime, c < n, and n < [bound](#/node/SiftedRake.bound).

- **Nothing composite gets in.** Everything left in the rake below the bound is prime, by [the p² fact](#/node/results_mem_R_lt_sq_prime).
- **Nothing is missing.** A prime above c is above every prime removed so far, so it is still in the rake, and below the bound the rake's constants show everything.

This is what makes it safe for [RakeSieve.next](#/node/RakeSieve.next) to take the head of the queue as the next prime.
