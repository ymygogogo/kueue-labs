# @action
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
# @native
kubectl get localqueues.kueue.x-k8s.io -A -o wide
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
# @compare
lab queues
lab quota
# @verify
lab check 2
