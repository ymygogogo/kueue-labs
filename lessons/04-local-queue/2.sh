# @jobs
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-01 --timeout=90s
kubectl get jobs -A -L kueue.x-k8s.io/queue-name
# @routes
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes -L nvidia.com/gpu.product
# @count
kubectl get localqueues -A -o json | jq '.items[] | [.metadata.namespace,.status.flavorsReservation,.status.flavorsUsage]'
kubectl get clusterqueues -o json | jq '.items[] | [.metadata.name,.status.flavorsReservation,.status.flavorsUsage]'
