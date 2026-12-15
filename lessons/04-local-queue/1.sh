kubectl apply -f /opt/kueue-labs/resources/a.yaml
kubectl apply -f /opt/kueue-labs/resources/b.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-b.yaml
kubectl get localqueues -A
