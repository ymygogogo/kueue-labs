# @inventory
kubectl get nodes -L nvidia.com/gpu.product
kubectl get nodes -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu'
# @flavors
kubectl get node gpu-a100-01 -o json | jq '{labels:.metadata.labels,taints:.spec.taints}'
kubectl apply -f /opt/kueue-labs/resources/gpu-a100.yaml
kubectl apply -f /opt/kueue-labs/resources/gpu-h100.yaml
kubectl get resourceflavors
# @pool
cat /opt/kueue-labs/resources/team-a-dual.yaml
kubectl apply -f /opt/kueue-labs/resources/team-a-dual.yaml
kubectl wait --for=condition=Active clusterqueue/tenant-a-cq --timeout=60s
# @entry
kubectl apply -f /opt/kueue-labs/resources/team-a-localqueue.yaml
kubectl wait -n tenant-a --for=condition=Active localqueue/default --timeout=60s
kubectl describe localqueue default -n tenant-a
