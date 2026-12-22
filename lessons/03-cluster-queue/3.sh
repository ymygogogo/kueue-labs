# @action
kubectl apply -f /opt/kueue-labs/resources/train-six.yaml
# @request
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
# @native
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
# @compare
lab quota
lab jobs
# @verify
lab check 3
