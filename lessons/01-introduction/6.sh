kubectl apply -f /opt/kueue-labs/resources/train.yaml
kubectl get job train -n tenant-a
kubectl get workloads -n tenant-a
