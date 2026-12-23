# @plain
cat /opt/kueue-labs/resources/train-plain.yaml
kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-plain --timeout=90s
kubectl get jobs -n tenant-b --show-labels
kubectl get workloads,pods -n tenant-b
# @full
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-01 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
# @default
cat /opt/kueue-labs/resources/train-default.yaml
kubectl apply -f /opt/kueue-labs/resources/train-default.yaml
lab remember train-default -n tenant-a
kubectl get job train-default -n tenant-a --show-labels
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
