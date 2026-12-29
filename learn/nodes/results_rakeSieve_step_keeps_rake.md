---
id: results_rakeSieve_step_keeps_rake
title: 'Headline: a step with a queued prime does not grow the rake'
summary: 'This is the memory saving, as a theorem: while the queue has a prime in it, the rake after a step is the
  very same rake as before.'
review: draft
authors:
- grok-bot
quiz:
- q: What stays the same?
  type: choice
  choices:
  - the rake and the last prime removed from it
  - the current prime
  answer: 0
  explain: Both are fields of `SiftedRake`.
- q: What does the hypothesis `s.q ≠ []` mean?
  type: choice
  choices:
  - the queue has at least one prime
  - the rake is not empty
  answer: 0
  explain: With an empty queue, `next` calls `refill`.
- q: Does Lean prove how big the rake gets?
  type: choice
  choices:
  - 'Yes'
  - No, it checks one case by running it
  answer: 1
  explain: RakeSieve.lean lines 352–354.
---
## Plain English

**Theorem (`results_rakeSieve_step_keeps_rake`, Results.lean lines 62–64).** For every [RakeSieve](#/node/RakeSieve) state s whose queue is not empty, the [SiftedRake](#/node/SiftedRake) of [nextState](#/node/nextState) s is equal to that of s.

Before the queue, every step removed the multiples of the new prime p, which multiplied the number of sequences by about p − 1. At p = 23 that would be 36,495,360 sequences. Now the rake at p = 23 has 48.

The theorem does not say how often the queue is empty, and Lean does not prove a bound on the size of the rake. The build checks one case by running the sieve: at p = 109 the rake has 480 sequences.
