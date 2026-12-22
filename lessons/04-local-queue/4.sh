# @action
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
# @budget
kubectl get localqueues.kueue.x-k8s.io -A -o json | jq '
  .items[] | {ns:.metadata.namespace,queue:.metadata.name,
    cq:.spec.clusterQueue,usage:.status.flavorsUsage}'
# @native
kubectl get workloads.kueue.x-k8s.io -A -o json | jq '
  .items[] | {name:.metadata.name, queue:.spec.queueName,
    conditions:[.status.conditions[]? | {type,status,reason,message}],
    assignments:.status.admission.podSetAssignments}'
kubectl get jobs.batch -A --show-labels
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
# @compare
lab workloads
lab jobs
lab quota
# @verify
lab check 4
