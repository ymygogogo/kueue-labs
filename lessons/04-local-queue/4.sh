kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
kubectl get workloads.kueue.x-k8s.io -A
