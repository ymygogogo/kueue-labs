# @action
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
# @decision
kubectl get job train-b-02 -n tenant-b -o json |
  jq '{uid:.metadata.uid,labels:.metadata.labels,suspend:.spec.suspend}'
kubectl get workloads.kueue.x-k8s.io -n tenant-b -o json |
  jq '.items[] | {job:[.metadata.ownerReferences[]? | select(.controller) | .name],
    queue:.spec.queueName,
    conditions:[.status.conditions[]? |
      select(.type=="QuotaReserved" or .type=="Admitted") |
      {type,status,reason,message}],
    flavor:[.status.admission.podSetAssignments[]?.flavors]}'
# @native
kubectl get pods -n tenant-b -l batch.kubernetes.io/job-name=train-b-02 -o wide
# @compare
lab trace train-b-02 -n tenant-b
# @verify
lab check 6
