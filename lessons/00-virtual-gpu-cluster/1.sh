# @route
kubectl get localqueues.kueue.x-k8s.io -A -o wide
# @budget
kubectl describe clusterqueue.kueue.x-k8s.io tenant-a-cq
# @native
kubectl get nodes \
  -o custom-columns='NODE:.metadata.name,GPU:.status.allocatable.nvidia\.com/gpu,MODEL:.metadata.labels.nvidia\.com/gpu\.product'
kubectl get pods -A -l batch.kubernetes.io/job-name -o wide
# @compare
lab gpu
lab quota
lab queues
# @verify
lab check 1
