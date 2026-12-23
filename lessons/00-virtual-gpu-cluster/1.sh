# @inventory
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
# @routes
kubectl get localqueues -A
kubectl get clusterqueues
kubectl get resourceflavors
kubectl get clusterqueues -o json | jq ' .items[] | {pool:.metadata.name,cohort:.spec.cohortName,flavors:.spec.resourceGroups[0].flavors}'
# @full
kubectl apply -f /opt/kueue-labs/resources/train-a-01.yaml
kubectl wait -n tenant-a --for=jsonpath='{.status.active}'=1 job/train-a-01 --timeout=90s
kubectl get workloads.kueue.x-k8s.io -n tenant-a
kubectl get pods -n tenant-a -o wide
kubectl get clusterqueue tenant-a-cq -o json |
  jq '.status | {pendingWorkloads,admittedWorkloads,flavorsReservation,flavorsUsage}'
