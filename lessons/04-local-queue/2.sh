kubectl apply -f /opt/kueue-labs/resources/training.yaml
kubectl apply -f /opt/kueue-labs/resources/team-b.yaml
kubectl get workloads.kueue.x-k8s.io -A -o wide
