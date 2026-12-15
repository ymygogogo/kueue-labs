kubectl apply -f /opt/kueue-labs/resources/training.yaml
kubectl -n tenant-a get job training -o jsonpath="{.metadata.uid}"
kubectl -n tenant-a get workloads.kueue.x-k8s.io -o yaml
