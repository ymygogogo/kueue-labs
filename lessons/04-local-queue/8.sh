# @action
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
# @native
kubectl get localqueues.kueue.x-k8s.io -A -o json | jq '
  .items[] | {ns:.metadata.namespace,queue:.metadata.name,
    cq:.spec.clusterQueue,usage:.status.flavorsUsage}'
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
# @compare
lab trace train-b-02 -n tenant-b
lab jobs
# @verify
lab check 8
