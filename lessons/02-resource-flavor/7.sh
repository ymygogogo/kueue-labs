# @action
kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
# @decision
kubectl get job train-invalid -n tenant-a -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
# @native
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-invalid -o wide
# @compare
lab trace train-invalid -n tenant-a
# @verify
lab check 7
