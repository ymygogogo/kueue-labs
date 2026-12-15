## Lab complete · 01

You let four start automatically without increasing capacity or resubmitting the Job.

- ✓ tenant-a-cq → Active=True · nominalQuota 8
- ✓ four → suspend=true · WaitingForQuota · no Pod. Team usage stays at 8/8.
- ✓ Same UID · suspend=false · four Running · 4/8 GPUs in use
- ✓ Both Jobs Complete · GPU reservation 0 · FREE 64

## Check your understanding

- Why did four have no Pod despite 56 free GPUs?
- Who decides whether a Job may start, and who picks the node?
- Would adding another A100 node change the eight-GPU quota?

**[Next lab → 02 ResourceFlavor](https://killercoda.com/ymygogogo/scenario/02-resource-flavor)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/ymygogogo)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
