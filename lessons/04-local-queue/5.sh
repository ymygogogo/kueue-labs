# @action
kubectl label ns tenant-b labs.kueue.dev/tenant=blocked --overwrite
# @native
kubectl get ns tenant-b --show-labels
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
# @compare
lab jobs
# @verify
lab check 5
