kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
lab check 5
kubectl get ns tenant-b --show-labels
lab jobs
