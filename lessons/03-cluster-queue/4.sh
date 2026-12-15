kubectl apply -f /opt/kueue-labs/resources/expand.yaml
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
