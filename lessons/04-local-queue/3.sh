kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/test-b.yaml
kubectl describe workloads -n tenant-b
