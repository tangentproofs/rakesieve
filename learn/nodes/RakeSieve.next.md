---
id: RakeSieve.next
title: 'RakeSieve.next: take the next prime from the queue'
summary: Most steps do no sieving at all. The next prime is already in the queue, so the step moves it to the front
  and leaves the rake alone. Only an empty queue makes the sieve touch the rake.
review: draft
authors:
- grok-bot
caveats:
- 'When the queue is empty, the whole rake is partitioned. Issue #2 also notes that most sequences could be left
  unpartitioned for longer; that is not done.'
quiz:
- q: What does a step do to the rake when the queue has a prime in it?
  type: choice
  choices:
  - nothing
  - removes the multiples of c
  - sorts it
  answer: 0
  explain: '`pop s.toSiftedRake …` reuses the same rake.'
- q: What happens when the queue is empty?
  type: choice
  choices:
  - the sieve stops
  - '`refill` sifts the rake until it finds a new candidate'
  answer: 1
  explain: RakeSieve.lean line 300.
- q: What is the new prime of the returned state?
  type: choice
  choices:
  - the old candidate c
  - the old prime + 2
  answer: 0
  explain: '`next_p` proves it (RakeSieve.lean lines 302–307).'
- q: At p = 11, which primes have been removed from the rake?
  type: choice
  choices:
  - 2, 3 and 5
  - 2, 3, 5, 7 and 11
  answer: 0
  explain: RakeSieve.lean line 349.
---
## Plain English

**R stands for *residue*.** R p is the set of numbers ≥ 2 that no prime ≤ p divides: what is left after crossing out the multiples of every prime up to p ([R](#/node/R)). For example, R 2 is the odd numbers from 3 up.

`RakeSieve.next s hC _` (RakeSieve.lean lines 293–300) takes a state and a proof that its candidate c is prime. (It also takes the proof that no prime was skipped, which every sieve step is offered, but it does not need it.) It returns a state whose current prime is c:

- **The queue is c' :: q'.** Then c' is the new candidate and q' is the new queue. This is `pop` (RakeSieve.lean lines 230–259). The rake does not change ([results_rakeSieve_step_keeps_rake](#/node/results_rakeSieve_step_keeps_rake)). c' is in [R](#/node/R) c because it is a prime above c. It is the least member of R c because anything smaller would also be in the queue, ahead of it.
- **The queue is empty.** Then [refill](#/node/RakeSieve.refill) removes the multiples of one or more primes from the rake until it finds a candidate, and fills the queue again.

From the start state, the steps go like this:

| prime p | sieved | candidate c | queue |
|---|---|---|---|
| 2 | 2 | 3 | empty |
| 3 | 3 | 5 | 7 |
| 5 | 3 | 7 | empty |
| 7 | 5 | 11 | 13, 17, 19, 23 |
| 11 | 5 | 13 | 17, 19, 23 |
