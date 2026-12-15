kubectl apply -f /opt/kueue-labs/resources/dual.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/on-a.yaml
kubectl apply -f /opt/kueue-labs/resources/on-h.yaml
kubectl get workloads -n tenant-a -o yaml
lab jobs
lab gpu
