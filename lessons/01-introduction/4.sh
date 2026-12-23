# @before
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
# @release
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-default --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
# @result
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
