## Lab complete · 01

Check the stored Job as well as the submitted YAML. Defaulting can change whether Kueue manages it. Next, explore GPU selection.

- ✓ The API returns true. The dry run creates no Job.
- ✓ Pod Running · workload=- · queue=- · A uses zero.
- ✓ The API adds queue-name=default. WaitingForQuota · suspended=true · no Pod.
- ✓ Admitted=True · suspended=false · Pod Running · queue usage 4.

## On a real cluster

Inspect `kubectl get job -n tenant-a train-default -o yaml`, then `kubectl get cm -n kueue-system kueue-manager-config -o yaml`. Check namespace selection, integrations, queue defaulting and the unlabelled Job policy before including maintenance namespaces.

## Check your understanding

- How could an unlabeled Job consume quota?
- Which controller creates Pods after admission?

**[Next lab → 02 ResourceFlavor](https://killercoda.com/kueue/scenario/02-resource-flavor)**

The next lab opens in a fresh cluster. Install its prerequisites there.

[All labs](https://killercoda.com/kueue)

---

[Quick Start](https://kueue.sigs.k8s.io/v0.21/docs/getting-started/quick-start/) · [KWOK](https://kwok.sigs.k8s.io/) · [API](https://kueue.sigs.k8s.io/docs/reference/kueue.v1beta2/)
