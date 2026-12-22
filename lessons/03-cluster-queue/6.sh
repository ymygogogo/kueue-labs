# @action
kubectl apply -f /opt/kueue-labs/resources/team-a-expanded.yaml
# @request
kubectl get job train-a-02 -n tenant-a -o custom-columns=UID:.metadata.uid,SUSPEND:.spec.suspend
# @native
kubectl get clusterqueues.kueue.x-k8s.io -o json | jq -c '
  .items[] | .metadata.name as $cq |
  .status | {flavorsReservation,flavorsUsage} | to_entries[] |
  .key as $ledger | .value[]? | .name as $flavor |
  .resources[] | select(.name=="nvidia.com/gpu") |
  [$cq,$flavor,$ledger,.total]'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
# @compare
lab quota
lab jobs
lab trace train-a-02 -n tenant-a
# @verify
lab check 6
