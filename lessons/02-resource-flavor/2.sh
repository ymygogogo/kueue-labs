# @pin
grep -E 'product|tolerations|kwok.x' /opt/kueue-labs/resources/train-{a100,h100}.yaml
kubectl apply -f /opt/kueue-labs/resources/train-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/train-h100.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a100 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-h100 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
# @auto
grep -A3 nodeSelector /opt/kueue-labs/resources/train-auto.yaml
kubectl apply -f /opt/kueue-labs/resources/train-auto.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-auto --timeout=90s
kubectl get job train-auto -n tenant-a -o json | jq .spec.template.spec.nodeSelector
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
# @bind
kubectl get pods -n tenant-a -o wide
kubectl get nodes -L nvidia.com/gpu.product
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
