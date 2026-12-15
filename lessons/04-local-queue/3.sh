kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
kubectl apply -f /opt/kueue-labs/resources/probe-b.yaml
kubectl -n tenant-b describe workloads.kueue.x-k8s.io
