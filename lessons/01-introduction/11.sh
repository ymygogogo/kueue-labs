lab job complete four -n tenant-a
kubectl wait -n tenant-a job/four --for=condition=Complete --timeout=90s
kubectl get jobs,workloads -n tenant-a
kubectl describe clusterqueue tenant-a-cq
lab gpu
