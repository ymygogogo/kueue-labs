## Match the owner UID

Find the row whose owner UID matches the Job UID printed first.

**Inspect with kubectl**

```
uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')
echo "$uid"
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq --arg uid "$uid" '
    .items[] | select(any(.metadata.ownerReferences[]?;
      .controller and .kind=="Job" and .uid==$uid)) |
    {name:.metadata.name,queue:.spec.queueName,
     sets:[.spec.podSets[]|{name,count,
       requests:.template.spec.containers[].resources.requests}],
     conditions:.status.conditions,admission:.status.admission}'
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$uid" -o wide
```{{exec}}

**Expected result**

> Exactly one Workload belongs to this Job.

A recreated Job may reuse a name. Its UID changes.

Both the Workload and Pod can name the Job as controller. A PodSet describes a group of identical requests. One Pod × 4 GPUs and four Pods × 1 GPU total four, but only the former requires four on one node.

**Verify**

```
lab check 4
```{{exec}}

**Troubleshooting**

Inspect metadata.ownerReferences on each Workload.
