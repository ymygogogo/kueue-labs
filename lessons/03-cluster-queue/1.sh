# @inventory
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
# @model
kubectl get resourceflavor gpu-a100 -o yaml
kubectl get ns tenant-a --show-labels
# @budget
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
kubectl wait --for=condition=Active clusterqueue/tenant-a-cq --timeout=60s
kubectl describe clusterqueue tenant-a-cq
# @entry
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl describe localqueue default -n tenant-a
