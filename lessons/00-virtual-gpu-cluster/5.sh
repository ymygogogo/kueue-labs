# @before
kubectl get stages.kwok.x-k8s.io pod-complete -o jsonpath='{.spec.selector.matchLabels}{"\n"}'
kubectl get pods -n tenant-a -l batch.kubernetes.io/job-name=train-a-01 \
  -L labs.kueue.dev/simulation,labs.kueue.dev/action -o wide
# @action
lab job complete train-a-01 -n tenant-a
# @native
kubectl get jobs.batch -A --show-labels
kubectl get workloads.kueue.x-k8s.io -A
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
# @verify
lab check 5
