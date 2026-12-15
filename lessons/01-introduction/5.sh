kubectl apply -f /opt/kueue-labs/resources/a.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl get ns tenant-a --show-labels
kubectl describe localqueue default -n tenant-a
