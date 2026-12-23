# @incident
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/train-b-02.yaml
lab remember train-b-02 -n tenant-b
lab capture blocked
kubectl get jobs -n tenant-b -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
# @diagnose
kubectl get workloads.kueue.x-k8s.io -n tenant-b -o json | jq '.items[] |
  {owner:.metadata.ownerReferences[0].name,queue:.spec.queueName,
   conditions:[.status.conditions[]? | {type,status,reason,message}]}'
kubectl describe clusterqueue tenant-b-cq
kubectl get ns tenant-b --show-labels
kubectl get pods -n tenant-b -o wide
# @repair
kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl wait -n tenant-b --for=jsonpath='{.status.active}'=1 job/train-b-02 --timeout=90s
kubectl get jobs -n tenant-b -o custom-columns=JOB:.metadata.name,UID:.metadata.uid,SUSPEND:.spec.suspend
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
kubectl get clusterqueues -o json | jq '.items[] | [.metadata.name,.status.flavorsUsage]'
