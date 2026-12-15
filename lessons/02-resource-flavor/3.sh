kubectl apply -f /opt/kueue-labs/resources/cq-gpu.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/training.yaml
kubectl -n tenant-a get workloads.kueue.x-k8s.io,pods -o wide
