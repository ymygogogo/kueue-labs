kubectl delete job nine -n tenant-a --ignore-not-found --cascade=foreground --timeout=90s
kubectl apply -f /opt/kueue-labs/resources/train.yaml
kubectl get pods,workloads -n tenant-a -o wide
lab gpu
