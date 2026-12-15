kubectl delete pod extra --ignore-not-found
kubectl apply -f /opt/kueue-labs/resources/a.yaml
kubectl apply -f /opt/kueue-labs/resources/a100.yaml
kubectl apply -f /opt/kueue-labs/resources/pool.yaml
kubectl apply -f /opt/kueue-labs/resources/lq-a.yaml
kubectl apply -f /opt/kueue-labs/resources/train.yaml
lab jobs
lab queues
