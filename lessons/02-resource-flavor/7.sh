kubectl apply -f /opt/kueue-labs/resources/train-invalid.yaml
lab check 7
lab trace train-invalid -n tenant-a
kubectl get workloads -n tenant-a
