## Lab complete · 02

Start with the Workload reason. If admitted, follow PodScheduled to the node. Next, put a ceiling on team demand.

- ✓ gpu-a100 is assigned. A100 usage rises to 4, H100 stays at 2.
- ✓ NoMatchingFlavor · no Pod · total usage stays at 6.
- ✓ The replacement runs on A100. Total usage rises to 8.
- ✓ Admitted=True · Pod Pending · Insufficient nvidia.com/gpu. 17 admitted, 8 bound.

## On a real cluster

Check `kubectl get resourceflavors.kueue.x-k8s.io -o yaml` against the original constraints. After admission, use `kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large` for scheduler evidence.

## Check your understanding

- Why does a V100 request produce no Pod?
- Would a higher quota make nine cards fit on one node?

**[Next lab → 03 ClusterQueue](https://killercoda.com/kueue/scenario/03-cluster-queue)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
