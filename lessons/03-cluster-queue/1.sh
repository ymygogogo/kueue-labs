kubectl apply -f /opt/kueue-labs/resources/team-a-clusterqueue.yaml
lab check 1
lab quota
kubectl get clusterqueue tenant-a-cq -o json | jq .spec.resourceGroups
