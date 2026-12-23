## Lab complete · 01

Webhooks handle writes and controllers reconcile state. Test discovery, endpoints and a real submission separately.

- ✓ Both controllers run on the real worker and core APIs are discoverable.
- ✓ The dry run returns suspend=true without saving the Job. Only A has default.
- ✓ B runs without a Workload. A’s defaulted job waits.
- ✓ A’s original defaulted job uses four cards while B continues running.

Inspect discovery, webhook endpoints and certificates, controller logs, configuration and permissions, then Workload status.

## Check your understanding

- Why does the dry run leave no Workload?
- Why do the unlabeled jobs differ?

**[Next lab → 02 ResourceFlavor](https://killercoda.com/kueue/scenario/02-resource-flavor)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
