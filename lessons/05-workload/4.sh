# @native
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
# @verify
lab check 4
