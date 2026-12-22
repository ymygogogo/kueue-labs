# @native
kubectl get clusterqueue tenant-b-cq -o json | jq .spec.namespaceSelector
kubectl get ns tenant-b -o json | jq '.metadata.labels["labs.kueue.dev/tenant"]'
# @verify
lab check 7
