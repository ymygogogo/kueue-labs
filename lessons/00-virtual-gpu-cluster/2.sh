# @queued
kubectl apply -f /opt/kueue-labs/resources/train-a-02.yaml
lab remember train-a-02 -n tenant-a
kubectl get jobs -n tenant-a -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-02
# @cause
kubectl get workloads.kueue.x-k8s.io -n tenant-a -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl get events -n tenant-a --sort-by=.metadata.creationTimestamp | tail -12
# @other
kubectl apply -f /opt/kueue-labs/resources/train-b-01.yaml
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-01 --timeout=90s
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq ' .items[] | [.metadata.name,.status.pendingWorkloads,.status.flavorsUsage]'
