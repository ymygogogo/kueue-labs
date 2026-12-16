## Request a missing model

A model config still specifies NVIDIA-V100. Is the failure caused by quota?

```
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
lab check 7
lab trace train-invalid -n tenant-a
kubectl get workloads -n tenant-a
```{{exec}}

**Expected result**

> NoMatchingFlavor · no Pod · total usage stays at 6.

Neither flavor satisfies the selector. More A100 quota would leave the mismatch intact.

**Troubleshooting**

Read the QuotaReserved message on the invalid Workload.

---

View full manifests (optional)

**Job · tenant-a train-invalid**

`cat /opt/kueue-labs/resources/train-invalid.yaml`{{exec}}
