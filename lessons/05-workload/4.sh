# @before
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
# @release
lab job complete train-a-02 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-02 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get pods -n tenant-a -o wide
kubectl get pods -n tenant-a -o custom-columns=NAME:.metadata.name,PHASE:.status.phase
# @after
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
kubectl get pods -n tenant-a --field-selector='status.phase!=Succeeded,status.phase!=Failed'
