# @resume
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
lab job complete train-a-01 -n tenant-a
kubectl wait -n tenant-a --for=condition=Complete job/train-a-01 --timeout=90s
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-02 --timeout=90s
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
# @assign
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {job:.metadata.ownerReferences[0].name,cq:.status.admission.clusterQueue,
   assignment:.status.admission.podSetAssignments[]?}'
kubectl get job train-a-02 -n tenant-a -o json | jq .spec.template.spec.nodeSelector
# @node
kubectl get pods -n tenant-a -l "batch.kubernetes.io/controller-uid=$(kubectl get job train-a-02 -n tenant-a -o jsonpath='{.metadata.uid}')" -o wide
kubectl get nodes -L nvidia.com/gpu.product
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
