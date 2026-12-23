# @job
kubectl describe job train-a-02 -n tenant-a
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
# @reason
kubectl describe workloads.kueue.x-k8s.io -n tenant-a
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
# @capacity
kubectl get localqueue default -n tenant-a -o yaml
kubectl get jobs -n tenant-a -o json | jq '.items[] |
  {name:.metadata.name,request:.spec.template.spec.containers[0].resources.requests}'
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
