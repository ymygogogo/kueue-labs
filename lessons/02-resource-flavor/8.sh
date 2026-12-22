# @before
kubectl get job train-invalid -n tenant-a -o custom-columns=UID:.metadata.uid
# @action
kubectl delete job train-invalid -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train-corrected.yaml
# @decision
kubectl get job train-corrected -n tenant-a -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
# @native
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-corrected -o wide
# @compare
lab trace train-corrected -n tenant-a
lab jobs
# @verify
lab check 8
