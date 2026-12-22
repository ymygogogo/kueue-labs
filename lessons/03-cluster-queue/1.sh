# @action
kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
# @native
kubectl get clusterqueues.kueue.x-k8s.io tenant-a-cq -o json | jq .spec.resourceGroups
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
# @compare
lab quota
# @verify
lab check 1
