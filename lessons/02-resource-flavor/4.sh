# @admit
cat /opt/kueue-labs/resources/train-large.yaml
kubectl apply -f /opt/kueue-labs/resources/train-large.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-large --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
# @schedule
kubectl get pods -n tenant-a -o wide
kubectl describe pods -n tenant-a -l batch.kubernetes.io/job-name=train-large
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
# @count
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
