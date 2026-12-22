# @action
kubectl apply -f /opt/kueue-labs/resources/tenant-a.yaml
kubectl apply -f /opt/kueue-labs/resources/tenant-b.yaml
# @native
kubectl get ns tenant-a tenant-b --show-labels
kubectl get clusterqueues -o json | jq '.items[].spec.namespaceSelector'
# @verify
lab check 1
