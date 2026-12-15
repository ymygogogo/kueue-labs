kubectl -n tenant-a exec job/training -- touch /tmp/done
kubectl -n tenant-a wait --for=condition=complete job/training --timeout=90s
kubectl -n tenant-a get jobs,workloads.kueue.x-k8s.io,pods
kubectl describe clusterqueue tenant-a-cq
