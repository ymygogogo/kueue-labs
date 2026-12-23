# @invalid
grep product /opt/kueue-labs/resources/train-invalid.yaml
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
lab capture invalid
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
# @prove
kubectl get nodes -l nvidia.com/gpu.product=NVIDIA-V100
kubectl get resourceflavors -o json | jq '.items[].spec.nodeLabels'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-invalid
# @fix
grep product /opt/kueue-labs/resources/train-corrected.yaml
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-corrected --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
