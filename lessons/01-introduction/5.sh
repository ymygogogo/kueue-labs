kubectl apply -f /opt/kueue-labs/resources/train-plain.yaml
lab check 5
lab trace train-plain -n tenant-b
kubectl get workloads -n tenant-b
