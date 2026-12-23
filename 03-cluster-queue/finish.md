## Lab complete · 03

A single quota edit resumed the original job. Keep requests, reservations and the Job UID as evidence.

- ✓ Active route, eight A100s, zero reserved and used.
- ✓ Pretraining holds six, fine-tuning waits and two remain.
- ✓ The original fine-tune uses four of eight cards, leaving four.

Audit reservations by Flavor. For a Cohort also inspect sharing and borrowing limits. Total already includes borrowed quota.

## Check your understanding

- What is the minimum GPU quota for both jobs?
- Why would adding CPU alone fail?

**[Next lab → 04 LocalQueue](https://killercoda.com/kueue/scenario/04-local-queue)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
